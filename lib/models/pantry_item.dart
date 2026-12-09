import 'package:cloud_firestore/cloud_firestore.dart';

import 'category.dart';
import 'freshness_rules.dart';
import 'storage_place.dart';

// ONE THING IN THE KITCHEN
// SAVED AT households/{householdId}/items/{itemId}
class PantryItem {
  final String id; // FIRESTORE DOCUMENT ID ('' BEFORE IT IS SAVED)
  final String name;
  final ItemCategory category;
  final StoragePlace storage;
  final int quantity; // A PLAIN COUNT: "3 left"
  final int restockAt; // GOES ON SHOPPING AT OR BELOW THIS NUMBER
  final DateTime? expiryDate; // NULL = NO EXPIRY DATE
  final bool opened;
  final String? personalOwnerUid; // NULL = SHARED FOOD
  final String addedBy; // USER ID
  final String updatedBy; // USER ID
  final DateTime? createdAt; // SET BY THE FIRESTORE SERVER
  final DateTime? updatedAt; // SET BY THE FIRESTORE SERVER

  const PantryItem({
    this.id = '',
    required this.name,
    required this.category,
    required this.storage,
    required this.quantity,
    required this.restockAt,
    this.expiryDate,
    this.opened = false,
    this.personalOwnerUid,
    this.addedBy = '',
    this.updatedBy = '',
    this.createdAt,
    this.updatedAt,
  });

  // DAYS LEFT UNTIL THE EXPIRY DATE (NULL WHEN THERE IS NO DATE)
  int? get daysLeft {
    if (expiryDate == null) {
      return null;
    }
    return FreshnessRules.daysLeft(expiryDate!, DateTime.now());
  }

  // FRESH, SOON, URGENT OR NO DATE
  Freshness get freshness {
    return FreshnessRules.freshnessOf(expiryDate, DateTime.now());
  }

  // SHOPPING LIST RULE: AN ITEM IS LOW WHEN QUANTITY <= RESTOCK AT
  bool get isLow => quantity <= restockAt;

  // NONE LEFT AT ALL
  bool get isOut => quantity == 0;

  // A COPY WITH SOME FIELDS CHANGED (USED FOR EVERY UPDATE)
  // EXPIRY DATE CAN'T BE SET TO NULL WITH ??, SO REMOVING IT HAS ITS OWN SWITCH
  PantryItem copyWith({
    String? id,
    String? name,
    ItemCategory? category,
    StoragePlace? storage,
    int? quantity,
    int? restockAt,
    DateTime? expiryDate,
    bool removeExpiryDate = false,
    bool? opened,
    String? addedBy,
    String? updatedBy,
  }) {
    return PantryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      storage: storage ?? this.storage,
      quantity: quantity ?? this.quantity,
      restockAt: restockAt ?? this.restockAt,
      expiryDate: removeExpiryDate ? null : (expiryDate ?? this.expiryDate),
      opened: opened ?? this.opened,
      personalOwnerUid: personalOwnerUid,
      addedBy: addedBy ?? this.addedBy,
      updatedBy: updatedBy ?? this.updatedBy,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  // TO FIRESTORE
  // createdAt AND updatedAt ARE ADDED BY THE DATABASE WITH SERVER TIMESTAMPS
  Map<String, dynamic> toMap() {
    Timestamp? expiryTimestamp;
    if (expiryDate != null) {
      expiryTimestamp = Timestamp.fromDate(expiryDate!);
    }

    return {
      'name': name,
      'category': category.name,
      'storage': storage.name,
      'quantity': quantity,
      'restockAt': restockAt,
      'expiryDate': expiryTimestamp,
      'opened': opened,
      'personalOwnerUid': personalOwnerUid,
      'addedBy': addedBy,
      'updatedBy': updatedBy,
    };
  }

  // Stock updates omit ownership, even when saving an old snapshot for Undo.
  Map<String, dynamic> toUpdateMap({PantryItem? beforeSharingEdit}) {
    final fields = toMap()..remove('personalOwnerUid');
    if (beforeSharingEdit == null) {
      return fields;
    }

    // A tag edit must not roll back stock changes that arrived while editing.
    final before = beforeSharingEdit.toMap();
    fields.removeWhere(
      (key, value) => key == 'updatedBy' || before[key] == value,
    );
    return {
      ...fields,
      if (fields.isNotEmpty) 'updatedBy': updatedBy,
      'personalOwnerUid': personalOwnerUid,
    };
  }

  // FROM FIRESTORE
  factory PantryItem.fromMap(String id, Map<String, dynamic> data) {
    // 1 - FIRESTORE GIVES DATES BACK AS TIMESTAMPS (OR NULL)
    final expiryTimestamp = data['expiryDate'] as Timestamp?;
    final createdTimestamp = data['createdAt'] as Timestamp?;
    final updatedTimestamp = data['updatedAt'] as Timestamp?;

    // 2 - BUILD THE ITEM, WITH SAFE DEFAULTS FOR MISSING FIELDS
    return PantryItem(
      id: id,
      name: data['name'] as String? ?? '',
      category: ItemCategory.fromName(data['category'] as String? ?? ''),
      storage: StoragePlace.fromName(data['storage'] as String? ?? ''),
      quantity: data['quantity'] as int? ?? 0,
      restockAt: data['restockAt'] as int? ?? 0,
      expiryDate: expiryTimestamp?.toDate(),
      opened: data['opened'] as bool? ?? false,
      personalOwnerUid: data['personalOwnerUid'] as String?,
      addedBy: data['addedBy'] as String? ?? '',
      updatedBy: data['updatedBy'] as String? ?? '',
      createdAt: createdTimestamp?.toDate(),
      updatedAt: updatedTimestamp?.toDate(),
    );
  }
}
