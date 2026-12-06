// HOW FRESH AN ITEM IS
// NO DATE IS FOR THINGS LIKE RICE OR SALT
enum Freshness { fresh, soon, urgent, noDate }

// THE FRESHNESS RULE FROM THE PROTOTYPE
// FRESH = MORE THAN 3 DAYS LEFT, SOON = 1 TO 3 DAYS, URGENT = TODAY OR EXPIRED
class FreshnessRules {
  // USE-SOON REMINDERS START THIS MANY DAYS BEFORE THE DATE
  static const int reminderDays = 3;

  // DAYS FROM TODAY TO THE EXPIRY DATE (0 = TODAY, NEGATIVE = EXPIRED)
  static int daysLeft(DateTime expiryDate, DateTime today) {
    // 1 - KEEP ONLY THE DAY (UTC SO DAYLIGHT SAVING CAN'T SHIFT THE COUNT)
    final expiryDay = DateTime.utc(
      expiryDate.year,
      expiryDate.month,
      expiryDate.day,
    );
    final todayDay = DateTime.utc(today.year, today.month, today.day);

    // 2 - COUNT THE WHOLE DAYS BETWEEN THEM
    return expiryDay.difference(todayDay).inDays;
  }

  // FRESH, SOON, URGENT OR NO DATE
  static Freshness freshnessOf(DateTime? expiryDate, DateTime today) {
    if (expiryDate == null) {
      return Freshness.noDate;
    }

    final days = daysLeft(expiryDate, today);
    if (days <= 0) {
      return Freshness.urgent;
    }
    if (days <= reminderDays) {
      return Freshness.soon;
    }
    return Freshness.fresh;
  }

  // TRUE WHEN THE ITEM BELONGS ON USE SOON AND IN NOTIFICATIONS
  static bool needsUsingSoon(DateTime? expiryDate, DateTime today) {
    final freshness = freshnessOf(expiryDate, today);
    return freshness == Freshness.soon || freshness == Freshness.urgent;
  }

  // THE DAY THE AMBER REMINDER BAND STARTS ON THE CALENDAR
  static DateTime reminderStart(DateTime expiryDate) {
    return DateTime(
      expiryDate.year,
      expiryDate.month,
      expiryDate.day - reminderDays,
    );
  }

  // SHORT TEXT FOR THE FRESHNESS PILL ("Today", "2 days", "3 months")
  static String pillText(DateTime? expiryDate, DateTime today) {
    if (expiryDate == null) {
      return 'No date';
    }

    final days = daysLeft(expiryDate, today);
    if (days < 0) {
      return 'Expired';
    }
    if (days == 0) {
      return 'Today';
    }
    if (days == 1) {
      return 'Tomorrow';
    }
    if (days < 14) {
      return '$days days';
    }
    if (days < 60) {
      return '${days ~/ 7} weeks';
    }
    if (days < 365) {
      final months = days ~/ 30;
      // 360 TO 364 DAYS WOULD SAY "12 months", SO CALL IT A YEAR
      if (months >= 12) {
        return '1 year';
      }
      return '$months months';
    }

    final years = days ~/ 365;
    if (years == 1) {
      return '1 year';
    }
    return '$years years';
  }
}
