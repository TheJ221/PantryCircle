import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/pantry_item.dart';
import 'kitchen_controller.dart';

// THE SHARED SHOPPING LIST
// NOTHING IS STORED FOR IT: IT IS EVERY ITEM AT OR BELOW ITS RESTOCK ALERT,
// SO MARKING MILK LOW PUTS IT ON EVERYONE'S LIST, AND RESTOCKING TAKES IT OFF
class ShoppingController extends ChangeNotifier {
  ShoppingController(this._kitchen) {
    // THE LIST CHANGES WHENEVER THE KITCHEN'S ITEMS CHANGE
    _kitchen.addListener(notifyListeners);
  }

  final KitchenController _kitchen;

  // TRUE FOR A FEW SECONDS AFTER A RESTOCK, SO THE BUDDY CAN CHEER
  bool _justRestocked = false;
  Timer? _cheerTimer;

  bool get justRestocked => _justRestocked;
  String get householdName => _kitchen.householdName;
  List<String> get otherBuddyNames => _kitchen.otherBuddyNames;
  String? personalLabelFor(String? ownerUid) =>
      _kitchen.personalLabelFor(ownerUid);

  // THE ITEMS TO BUY: USED UP FIRST, THEN THE FEWEST LEFT, THEN A TO Z
  List<PantryItem> get toBuy {
    final low = _kitchen.items.where((item) => item.isLow).toList();
    low.sort((first, second) {
      final byQuantity = first.quantity.compareTo(second.quantity);
      if (byQuantity != 0) {
        return byQuantity;
      }
      return first.name.toLowerCase().compareTo(second.name.toLowerCase());
    });
    return low;
  }

  // "Bea" OR "You": WHO LAST CHANGED THE ITEM
  String whoChanged(PantryItem item) {
    final name = _kitchen.nameOf(item.updatedBy);
    if (name == 'you') {
      return 'You';
    }
    return name;
  }

  // RESTOCK (UPDATE IN CRUD): THE NEW COUNT AND THE NEW DATE
  // RETURNS THE ITEM AS IT WAS, SO "Undo" CAN PUT IT BACK
  PantryItem restock(PantryItem item, int quantity, DateTime? expiryDate) {
    // 1 - NEW STOCK IS NOT OPENED, AND HAS ITS OWN DATE (OR NONE)
    final restocked = item.copyWith(
      quantity: quantity,
      expiryDate: expiryDate,
      removeExpiryDate: expiryDate == null,
      opened: false,
    );
    _kitchen.updateItem(restocked);

    // 2 - LET THE BUDDY CHEER FOR A MOMENT
    _justRestocked = true;
    _cheerTimer?.cancel();
    _cheerTimer = Timer(const Duration(seconds: 4), () {
      _justRestocked = false;
      notifyListeners();
    });
    notifyListeners();
    return item;
  }

  // UNDO A RESTOCK
  void undoRestock(PantryItem oldItem) {
    _kitchen.putBack(oldItem);
  }

  @override
  void dispose() {
    _cheerTimer?.cancel();
    _kitchen.removeListener(notifyListeners);
    super.dispose();
  }
}
