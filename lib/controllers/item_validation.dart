import '../models/category.dart';

// THE FORM RULES FOR ADD ITEM, EDIT ITEM AND RESTOCK (PROTOTYPE V2)
// EACH CHECK RETURNS THE MESSAGE TO SHOW, OR NULL WHEN THE FIELD IS FINE
class ItemValidation {
  static const int smallestNumber = 0;
  static const int biggestNumber = 999;

  // NAME: REQUIRED
  static String? checkName(String nameText) {
    if (nameText.trim().isEmpty) {
      return 'Enter a name';
    }
    return null;
  }

  // CATEGORY: REQUIRED
  static String? checkCategory(ItemCategory? category) {
    if (category == null) {
      return 'Pick a category';
    }
    return null;
  }

  // QUANTITY AND RESTOCK AT: WHOLE NUMBERS FROM 0 TO 999
  static String? checkNumber(String numberText) {
    // 1 - SOMETHING MUST BE TYPED
    final trimmedText = numberText.trim();
    if (trimmedText.isEmpty) {
      return 'Enter a number';
    }

    // 2 - IT MUST BE A WHOLE NUMBER
    final number = int.tryParse(trimmedText);
    if (number == null) {
      return 'Use a whole number from 0 to 999';
    }

    // 3 - IT MUST BE IN RANGE
    if (number < smallestNumber || number > biggestNumber) {
      return 'Use a whole number from 0 to 999';
    }
    return null;
  }

  // EXPIRY DATE: PICK ONE, UNLESS "NO EXPIRY DATE" IS SWITCHED ON
  static String? checkExpiryDate(DateTime? expiryDate, bool noExpiryDate) {
    if (!noExpiryDate && expiryDate == null) {
      return 'Pick a date';
    }
    return null;
  }

  // TRUE WHEN EVERY FIELD OF THE FORM IS FINE
  static bool canSave({
    required String nameText,
    required ItemCategory? category,
    required String quantityText,
    required String restockAtText,
    required DateTime? expiryDate,
    required bool noExpiryDate,
  }) {
    return checkName(nameText) == null &&
        checkCategory(category) == null &&
        checkNumber(quantityText) == null &&
        checkNumber(restockAtText) == null &&
        checkExpiryDate(expiryDate, noExpiryDate) == null;
  }

  // HINT UNDER RESTOCK AT: SAYS WHAT WILL HAPPEN BEFORE YOU SAVE
  // THIS IS NOT AN ERROR, THE ITEM CAN STILL BE SAVED
  static String restockHint(int quantity, int restockAt) {
    if (quantity <= restockAt) {
      return '$quantity is at or below the restock alert, '
          'so it will go on Shopping right away.';
    }
    if (restockAt == 0) {
      return 'Goes on Shopping when none are left';
    }
    if (restockAt == 1) {
      return 'Goes on Shopping when 1 is left';
    }
    return 'Goes on Shopping when $restockAt are left';
  }
}
