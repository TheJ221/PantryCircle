// THE PERSON SIGNED IN ON THIS PHONE
// SAVED AT users/{uid}
class AppUser {
  final String uid; // FROM GOOGLE SIGN-IN, SAME AS THE DOCUMENT ID
  final String name;
  final String email;
  final List<String> householdIds; // EVERY HOUSEHOLD THEY BELONG TO
  final String? currentHouseholdId; // THE KITCHEN SHOWING RIGHT NOW
  final bool hidesKitchenSetup; // TRUE AFTER "Skip" ON THE SET UP CARD
  final bool seenKitchenTips; // TRUE AFTER "Got it" ON THE TIPS CARD

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.householdIds = const [],
    this.currentHouseholdId,
    this.hidesKitchenSetup = false,
    this.seenKitchenTips = false,
  });

  // NEW USERS GO THROUGH SETUP FIRST
  bool get hasHousehold => householdIds.isNotEmpty;

  // A COPY WITH SOME FIELDS CHANGED
  AppUser copyWith({
    List<String>? householdIds,
    String? currentHouseholdId,
    bool clearCurrentHousehold = false, // AFTER LEAVING THE LAST HOUSEHOLD
    bool? hidesKitchenSetup,
    bool? seenKitchenTips,
  }) {
    return AppUser(
      uid: uid,
      name: name,
      email: email,
      householdIds: householdIds ?? this.householdIds,
      currentHouseholdId: clearCurrentHousehold
          ? null
          : (currentHouseholdId ?? this.currentHouseholdId),
      hidesKitchenSetup: hidesKitchenSetup ?? this.hidesKitchenSetup,
      seenKitchenTips: seenKitchenTips ?? this.seenKitchenTips,
    );
  }

  // TO FIRESTORE
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'householdIds': householdIds,
      'currentHouseholdId': currentHouseholdId,
      'hidesKitchenSetup': hidesKitchenSetup,
      'seenKitchenTips': seenKitchenTips,
    };
  }

  // FROM FIRESTORE
  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    // FIRESTORE GIVES LISTS BACK AS List<dynamic>
    final savedHouseholdIds = data['householdIds'] as List<dynamic>? ?? [];

    return AppUser(
      uid: uid,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      householdIds: savedHouseholdIds
          .map((householdId) => householdId as String)
          .toList(),
      currentHouseholdId: data['currentHouseholdId'] as String?,
      hidesKitchenSetup: data['hidesKitchenSetup'] as bool? ?? false,
      seenKitchenTips: data['seenKitchenTips'] as bool? ?? false,
    );
  }
}
