import 'package:cloud_firestore/cloud_firestore.dart';

import 'app_user.dart';
import 'household.dart';
import 'invite_code.dart';
import 'member.dart';

// EVERY FIRESTORE READ AND WRITE IN THE APP
//
// users/{uid}
// households/{householdId}
// households/{householdId}/members/{uid}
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

  // REMEMBER WHETHER THE "Set up your kitchen" CARD IS HIDDEN
  Future<void> setHidesKitchenSetup(String uid, bool hides) async {
    await _users.doc(uid).update({'hidesKitchenSetup': hides});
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
