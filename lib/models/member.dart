import 'package:cloud_firestore/cloud_firestore.dart';

// ONE BUDDY IN A HOUSEHOLD
// SAVED AT households/{householdId}/members/{uid}
class Member {
  // THE AVATAR COLORS A BUDDY CAN HAVE (MATCH AppColors.avatar...)
  static const List<String> avatarColors = ['peach', 'mint', 'periwinkle'];

  final String uid; // SAME AS THE DOCUMENT ID
  final String name;
  final String color; // ONE OF avatarColors
  final DateTime? joinedAt; // SET BY THE FIRESTORE SERVER

  const Member({
    required this.uid,
    required this.name,
    required this.color,
    this.joinedAt,
  });

  // FIRST LETTER FOR THE ROUND AVATAR
  String get initial {
    if (name.isEmpty) {
      return '?';
    }
    return name[0].toUpperCase();
  }

  // TO FIRESTORE
  // joinedAt IS ADDED BY THE DATABASE WITH A SERVER TIMESTAMP
  Map<String, dynamic> toMap() {
    return {'name': name, 'color': color};
  }

  // FROM FIRESTORE
  factory Member.fromMap(String uid, Map<String, dynamic> data) {
    final joinedTimestamp = data['joinedAt'] as Timestamp?;

    return Member(
      uid: uid,
      name: data['name'] as String? ?? '',
      color: data['color'] as String? ?? avatarColors.first,
      joinedAt: joinedTimestamp?.toDate(),
    );
  }
}
