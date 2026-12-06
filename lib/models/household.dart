import 'package:cloud_firestore/cloud_firestore.dart';

// ONE SHARED KITCHEN, FOR EXAMPLE "Unit 3B"
// SAVED AT households/{householdId}
class Household {
  final String id; // FIRESTORE DOCUMENT ID ('' BEFORE IT IS SAVED)
  final String name;
  final String inviteCode; // 6 CHARACTERS, FOR EXAMPLE "PC3B27"
  final String createdBy; // USER ID
  final List<String> memberIds; // USER IDS OF EVERY BUDDY
  final DateTime? createdAt; // SET BY THE FIRESTORE SERVER

  const Household({
    this.id = '',
    required this.name,
    required this.inviteCode,
    required this.createdBy,
    required this.memberIds,
    this.createdAt,
  });

  // HOW MANY BUDDIES SHARE THIS KITCHEN
  int get memberCount => memberIds.length;

  // TO FIRESTORE
  // createdAt IS ADDED BY THE DATABASE WITH A SERVER TIMESTAMP
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'inviteCode': inviteCode,
      'createdBy': createdBy,
      'memberIds': memberIds,
    };
  }

  // FROM FIRESTORE
  factory Household.fromMap(String id, Map<String, dynamic> data) {
    // 1 - FIRESTORE GIVES LISTS BACK AS List<dynamic>
    final savedMemberIds = data['memberIds'] as List<dynamic>? ?? [];
    final createdTimestamp = data['createdAt'] as Timestamp?;

    // 2 - BUILD THE HOUSEHOLD
    return Household(
      id: id,
      name: data['name'] as String? ?? '',
      inviteCode: data['inviteCode'] as String? ?? '',
      createdBy: data['createdBy'] as String? ?? '',
      memberIds: savedMemberIds.map((memberId) => memberId as String).toList(),
      createdAt: createdTimestamp?.toDate(),
    );
  }
}
