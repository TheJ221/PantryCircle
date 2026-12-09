import 'package:cloud_firestore/cloud_firestore.dart';

import 'app_user.dart';
import 'household.dart';
import 'invite_code.dart';
import 'member.dart';
import 'pantry_item.dart';

// EVERY FIRESTORE READ AND WRITE IN THE APP
//
// users/{uid}
// households/{householdId}
// households/{householdId}/members/{uid}
// households/{householdId}/items/{itemId}
// inviteCodes/{code}
class PantryDatabase {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // SHORTCUTS TO THE TOP-LEVEL COLLECTIONS
  CollectionReference<Map<String, dynamic>> get _users {
    return _firestore.collection('users');
  }

  CollectionReference<Map<String, dynamic>> get _households {
    return _firestore.collection('households');
  }

  CollectionReference<Map<String, dynamic>> get _inviteCodes {
    return _firestore.collection('inviteCodes');
  }

  // USERS

  // LOAD A USER, OR NULL IF THEY HAVE NEVER SIGNED IN BEFORE
  Future<AppUser?> loadUser(String uid) async {
    final snapshot = await _users.doc(uid).get();
    final data = snapshot.data();
    if (data == null) {
      return null;
    }
    return AppUser.fromMap(snapshot.id, data);
  }

  // SAVE A USER THE FIRST TIME THEY SIGN IN
  Future<void> saveUser(AppUser user) async {
    await _users.doc(user.uid).set(user.toMap());
  }

  // HOUSEHOLDS

  // LOAD ONE HOUSEHOLD, OR NULL IF IT NO LONGER EXISTS
  Future<Household?> loadHousehold(String householdId) async {
    final snapshot = await _households.doc(householdId).get();
    final data = snapshot.data();
    if (data == null) {
      return null;
    }
    return Household.fromMap(snapshot.id, data);
  }

  // THE LIVE HOUSEHOLD: A NEW ONE ARRIVES WHEN A BUDDY JOINS OR LEAVES
  Stream<Household?> watchHousehold(String householdId) {
    return _households.doc(householdId).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) {
        return null;
      }
      return Household.fromMap(snapshot.id, data);
    });
  }

  // LOAD THE BUDDIES OF A HOUSEHOLD, OLDEST FIRST
  Future<List<Member>> loadMembers(String householdId) async {
    final snapshot = await _households
        .doc(householdId)
        .collection('members')
        .orderBy('joinedAt')
        .get();
    return snapshot.docs
        .map((document) => Member.fromMap(document.id, document.data()))
        .toList();
  }

  // CREATE A HOUSEHOLD WITH THE USER AS ITS FIRST BUDDY
  Future<Household> createHousehold({
    required String name,
    required AppUser user,
    required String memberName,
  }) async {
    // 1 - PICK AN INVITE CODE THAT NO OTHER HOUSEHOLD USES
    final inviteCode = await _newUnusedInviteCode();

    // 2 - GET AN ID FOR THE NEW HOUSEHOLD
    final householdDocument = _households.doc();
    final household = Household(
      id: householdDocument.id,
      name: name,
      inviteCode: inviteCode,
      createdBy: user.uid,
      memberIds: [user.uid],
    );
    final member = Member(
      uid: user.uid,
      name: memberName,
      color: Member.avatarColors.first,
    );

    // 3 - WRITE EVERYTHING TOGETHER, SO IT ALL SAVES OR NOTHING DOES
    final batch = _firestore.batch();
    batch.set(householdDocument, {
      ...household.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(householdDocument.collection('members').doc(user.uid), {
      ...member.toMap(),
      'joinedAt': FieldValue.serverTimestamp(),
    });
    batch.set(_inviteCodes.doc(inviteCode), {
      'householdId': householdDocument.id,
    });
    batch.update(_users.doc(user.uid), {
      'householdIds': FieldValue.arrayUnion([householdDocument.id]),
      'currentHouseholdId': householdDocument.id,
    });
    await batch.commit();

    return household;
  }

  // JOINING

  // FIND A HOUSEHOLD BY ITS INVITE CODE, OR NULL IF NO HOUSEHOLD HAS IT
  Future<Household?> findHouseholdByCode(String code) async {
    // 1 - LOOK UP WHICH HOUSEHOLD OWNS THE CODE
    final codeSnapshot = await _inviteCodes.doc(code).get();
    final codeData = codeSnapshot.data();
    if (codeData == null) {
      return null;
    }

    // 2 - LOAD THAT HOUSEHOLD
    final householdId = codeData['householdId'] as String;
    return loadHousehold(householdId);
  }

  // ADD THE USER TO A HOUSEHOLD THEY FOUND WITH A CODE
  Future<void> joinHousehold({
    required Household household,
    required AppUser user,
    required String memberName,
  }) async {
    // 1 - GIVE THE NEW BUDDY THE NEXT AVATAR COLOR
    final colorNumber = household.memberCount % Member.avatarColors.length;
    final member = Member(
      uid: user.uid,
      name: memberName,
      color: Member.avatarColors[colorNumber],
    );

    // 2 - WRITE EVERYTHING TOGETHER
    final householdDocument = _households.doc(household.id);
    final batch = _firestore.batch();
    batch.update(householdDocument, {
      'memberIds': FieldValue.arrayUnion([user.uid]),
    });
    batch.set(householdDocument.collection('members').doc(user.uid), {
      ...member.toMap(),
      'joinedAt': FieldValue.serverTimestamp(),
    });
    batch.update(_users.doc(user.uid), {
      'householdIds': FieldValue.arrayUnion([household.id]),
      'currentHouseholdId': household.id,
    });
    await batch.commit();
  }

  // MAKE A HOUSEHOLD THE ONE THAT SHOWS WHEN THE APP OPENS
  Future<void> setCurrentHousehold(String uid, String householdId) async {
    await _users.doc(uid).update({'currentHouseholdId': householdId});
  }

  // LEAVE A HOUSEHOLD: TAKE THE USER OFF ITS BUDDY LIST, AND THE HOUSEHOLD OFF
  // THE USER'S LIST. nextHouseholdId IS THE KITCHEN TO SHOW NEXT (OR NULL)
  // (THEIR BUDDY CARD STAYS, SO "Joined Oct 27" COMES BACK IF THEY REJOIN.
  //  SCREENS ONLY SHOW CARDS OF PEOPLE STILL IN memberIds)
  Future<void> leaveHousehold({
    required String householdId,
    required String uid,
    required String? nextHouseholdId,
  }) async {
    final batch = _firestore.batch();
    batch.update(_households.doc(householdId), {
      'memberIds': FieldValue.arrayRemove([uid]),
    });
    batch.update(_users.doc(uid), {
      'householdIds': FieldValue.arrayRemove([householdId]),
      'currentHouseholdId': nextHouseholdId,
    });
    await batch.commit();
  }

  // REMEMBER WHETHER THE "Set up your kitchen" CARD IS HIDDEN
  Future<void> setHidesKitchenSetup(String uid, bool hides) async {
    await _users.doc(uid).update({'hidesKitchenSetup': hides});
  }

  // REMEMBER WHETHER THE BUDDY TIPS CARD HAS BEEN SEEN
  Future<void> setSeenKitchenTips(String uid, bool seen) async {
    await _users.doc(uid).update({'seenKitchenTips': seen});
  }

  // ITEMS
  //
  // OFFLINE NOTE: FIRESTORE SAVES EVERY WRITE ON THE PHONE FIRST AND SENDS IT
  // WHEN THERE IS A CONNECTION. THE FUTURE ONLY FINISHES WHEN THE SERVER SAYS
  // OK, SO SCREENS DON'T WAIT FOR IT. THE LIVE LIST SHOWS THE CHANGE RIGHT AWAY.

  CollectionReference<Map<String, dynamic>> _items(String householdId) {
    return _households.doc(householdId).collection('items');
  }

  // THE LIVE ITEM LIST OF ONE HOUSEHOLD. A NEW LIST ARRIVES EVERY TIME ANY
  // BUDDY CHANGES AN ITEM, OR WHEN A CHANGE ON THIS PHONE REACHES THE SERVER
  Stream<ItemsUpdate> watchItems(String householdId) {
    return _items(householdId).snapshots(includeMetadataChanges: true).map((
      snapshot,
    ) {
      final items = snapshot.docs
          .map((document) => PantryItem.fromMap(document.id, document.data()))
          .toList();
      return ItemsUpdate(
        items: items,
        waitingToSync: snapshot.metadata.hasPendingWrites,
        fromPhoneOnly: snapshot.metadata.isFromCache,
      );
    });
  }

  // EVERY ITEM OF A HOUSEHOLD ONCE (FOR THE "Your households" SHEET)
  Future<List<PantryItem>> loadItems(String householdId) async {
    final snapshot = await _items(householdId).get();
    return snapshot.docs
        .map((document) => PantryItem.fromMap(document.id, document.data()))
        .toList();
  }

  // CREATE: A NEW ITEM GETS A NEW DOCUMENT ID
  Future<void> addItem(String householdId, PantryItem item) {
    return _items(householdId).doc().set({
      ...item.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // A tag-only edit does not count as stock activity on Shopping or the bell.
  Future<void> saveItem(
    String householdId,
    PantryItem item, {
    PantryItem? beforeSharingEdit,
  }) {
    final fields = item.toUpdateMap(beforeSharingEdit: beforeSharingEdit);
    return _items(householdId).doc(item.id).update({
      ...fields,
      if (fields.containsKey('updatedBy'))
        'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // DELETE: REMOVE FROM KITCHEN
  Future<void> deleteItem(String householdId, String itemId) {
    return _items(householdId).doc(itemId).delete();
  }

  // UNDO A DELETE: PUT THE SAME ITEM BACK WITH THE SAME ID
  Future<void> restoreItem(String householdId, PantryItem item) {
    final createdAt = item.createdAt;
    return _items(householdId).doc(item.id).set({
      ...item.toMap(),
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // "Try again now": DROP THE CONNECTION AND OPEN A FRESH ONE
  Future<void> reconnect() async {
    await _firestore.disableNetwork();
    await _firestore.enableNetwork();
  }

  // KEEP MAKING CODES UNTIL ONE IS NOT TAKEN
  Future<String> _newUnusedInviteCode() async {
    while (true) {
      final code = InviteCode.generate();
      final existing = await _inviteCodes.doc(code).get();
      if (!existing.exists) {
        return code;
      }
    }
  }
}

// ONE UPDATE OF THE LIVE ITEM LIST
class ItemsUpdate {
  const ItemsUpdate({
    required this.items,
    required this.waitingToSync,
    required this.fromPhoneOnly,
  });

  final List<PantryItem> items;
  final bool waitingToSync; // TRUE WHILE A CHANGE IS ONLY SAVED ON THIS PHONE
  final bool fromPhoneOnly; // TRUE WHEN THE SERVER CAN'T BE REACHED (OFFLINE)
}
