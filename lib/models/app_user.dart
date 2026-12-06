// THE PERSON SIGNED IN ON THIS PHONE
// SAVED AT users/{uid}
class AppUser {
  final String uid; // FROM GOOGLE SIGN-IN, SAME AS THE DOCUMENT ID
  final String name;
  final String email;
  final List<String> householdIds; // EVERY HOUSEHOLD THEY BELONG TO
  final String? currentHouseholdId; // THE KITCHEN SHOWING RIGHT NOW

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.householdIds = const [],
    this.currentHouseholdId,
  });

  // NEW USERS GO THROUGH SETUP FIRST
  bool get hasHousehold => householdIds.isNotEmpty;

  // TO FIRESTORE
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'householdIds': householdIds,
      'currentHouseholdId': currentHouseholdId,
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
    );
  }
}
