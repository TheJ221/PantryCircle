import 'package:flutter/foundation.dart';

import '../models/category.dart';
import '../models/pantry_database.dart';
import '../models/pantry_item.dart';
import '../models/storage_place.dart';
import 'item_validation.dart';
import 'kitchen_controller.dart';
import 'session_controller.dart';

// THE ADD ITEM AND EDIT ITEM FORM: WHAT IS FILLED IN, AND THE ERRORS TO SHOW
class ItemFormController extends ChangeNotifier {
  ItemFormController(this._database, this._session, this._kitchen) {
    _kitchen.addListener(_followSharing);
  }

  final PantryDatabase _database;
  final SessionController _session;
  final KitchenController _kitchen;

  PantryItem? _editing; // NULL WHEN ADDING A NEW ITEM
  String? _savedOwnerUid;
  String? _personalOwnerUid;

  String nameText = '';
  ItemCategory? category;
  StoragePlace storage = StoragePlace.fridge;
  String quantityText = '1';
  String restockAtText = '0';
  DateTime? expiryDate; // NULL = NO EXPIRY DATE (THE DEFAULT)

  // ERRORS ONLY SHOW AFTER THE FIRST "Save item" PRESS
  bool _showErrors = false;

  bool get isEditing => _editing != null;
  String get title => isEditing ? 'Edit item' : 'Add item';
  String get saveLabel => isEditing ? 'Save changes' : 'Save item';
  bool get isPersonal => _personalOwnerUid != null;
  bool get canChangeSharing =>
      !isPersonal || _personalOwnerUid == _session.user?.uid;
  String get sharingLabel =>
      _kitchen.personalLabelFor(_personalOwnerUid) ?? 'Just mine';

  // START A BLANK FORM
  void startAdding() {
    _editing = null;
    _savedOwnerUid = null;
    _personalOwnerUid = null;
    nameText = '';
    category = null;
    storage = StoragePlace.fridge;
    quantityText = '1';
    restockAtText = '0';
    expiryDate = null;
    _showErrors = false;
  }

  // START A FORM FILLED WITH AN ITEM
  void startEditing(PantryItem item) {
    _editing = item;
    _savedOwnerUid = item.personalOwnerUid;
    _personalOwnerUid = item.personalOwnerUid;
    nameText = item.name;
    category = item.category;
    storage = item.storage;
    quantityText = '${item.quantity}';
    restockAtText = '${item.restockAt}';
    expiryDate = item.expiryDate;
    _showErrors = false;
  }

  void _followSharing() {
    final editing = _editing;
    if (editing == null) return;
    final latest = _kitchen.itemById(editing.id);
    // A roommate can mark the food while this form has unsaved edits.
    if (latest != null && latest.personalOwnerUid != _savedOwnerUid) {
      _savedOwnerUid = latest.personalOwnerUid;
      _personalOwnerUid = latest.personalOwnerUid;
    }
    notifyListeners(); // The owner's display name may have just loaded, too.
  }

  // CHANGES FROM THE SCREEN

  void nameChanged(String text) {
    nameText = text;
    notifyListeners();
  }

  void categoryChanged(ItemCategory newCategory) {
    category = newCategory;
    notifyListeners();
  }

  void storageChanged(StoragePlace newStorage) {
    storage = newStorage;
    notifyListeners();
  }

  void justMineChanged(bool value) {
    if (!canChangeSharing) return;
    _personalOwnerUid = value ? _session.user?.uid : null;
    notifyListeners();
  }

  void quantityChanged(String text) {
    quantityText = text;
    notifyListeners();
  }

  void restockAtChanged(String text) {
    restockAtText = text;
    notifyListeners();
  }

  // FROM THE CALENDAR SHEET (NULL WHEN IT WAS SAVED WITH NO DATE)
  void expiryChanged(DateTime? date) {
    expiryDate = date;
    notifyListeners();
  }

  // ERRORS (NULL = FINE, OR NOT SHOWING YET)

  String? get nameError {
    return _showErrors ? ItemValidation.checkName(nameText) : null;
  }

  String? get categoryError {
    return _showErrors ? ItemValidation.checkCategory(category) : null;
  }

  // NUMBER ERRORS SHOW RIGHT AWAY, BECAUSE THE BOX IS BEING TYPED IN
  String? get quantityError => ItemValidation.checkNumber(quantityText);
  String? get restockAtError => ItemValidation.checkNumber(restockAtText);

  // "Goes on Shopping when 1 is left", OR NULL WHILE A NUMBER IS MISSING
  String? get restockHint {
    final quantity = int.tryParse(quantityText);
    final restockAt = int.tryParse(restockAtText);
    if (quantity == null || restockAt == null) {
      return null;
    }
    return ItemValidation.restockHint(quantity, restockAt);
  }

  // TRUE WHEN THE ITEM WILL GO ON SHOPPING AS SOON AS IT IS SAVED
  bool get goesOnShoppingNow {
    final quantity = int.tryParse(quantityText);
    final restockAt = int.tryParse(restockAtText);
    if (quantity == null || restockAt == null) {
      return false;
    }
    return quantity <= restockAt;
  }

  // SAVE (CREATE OR UPDATE IN CRUD)
  // RETURNS THE SAVED ITEM'S NAME, OR NULL WHEN THE FORM HAS ERRORS
  String? save() {
    // 1 - CHECK EVERY FIELD, AND SHOW THE ERRORS IF ANY
    _showErrors = true;
    final canSave = ItemValidation.canSave(
      nameText: nameText,
      category: category,
      quantityText: quantityText,
      restockAtText: restockAtText,
    );
    final householdId = _session.household?.id;
    final uid = _session.user?.uid;
    if (!canSave || householdId == null || uid == null) {
      notifyListeners();
      return null;
    }

    // 2 - BUILD THE ITEM FROM THE FORM
    final item = PantryItem(
      id: _editing?.id ?? '',
      name: nameText.trim(),
      category: category!,
      storage: storage,
      quantity: int.parse(quantityText.trim()),
      restockAt: int.parse(restockAtText.trim()),
      expiryDate: expiryDate,
      opened: _editing?.opened ?? false,
      personalOwnerUid: _personalOwnerUid,
      addedBy: _editing?.addedBy ?? uid,
      updatedBy: uid,
    );

    // 3 - SAVE IT (NOT AWAITED, SO IT WORKS OFFLINE TOO)
    Future<void> saving;
    if (isEditing) {
      saving = _database.saveItem(
        householdId,
        item,
        beforeSharingEdit: _personalOwnerUid != _savedOwnerUid
            ? _editing
            : null,
      );
    } else {
      saving = _database.addItem(householdId, item);
    }
    saving.catchError((Object error) {
      debugPrint('SAVING ITEM FAILED: $error');
    });
    return item.name;
  }

  @override
  void dispose() {
    _kitchen.removeListener(_followSharing);
    super.dispose();
  }
}
