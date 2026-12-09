import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pantry_item.dart';
import 'kitchen_controller.dart';

// WHAT KIND OF NOTIFICATION IT IS (PICKS THE ICON AND COLOR)
enum NoticeKind { pastDate, today, soon, added, low }

// ONE ROW ON THE NOTIFICATIONS SHEET
class Notice {
  const Notice({
    required this.kind,
    required this.title,
    required this.detail,
    required this.itemId,
    required this.key,
  });

  final NoticeKind kind;
  final String title; // "Spinach needs using today"
  final String detail; // "Fridge · use by Sun, Dec 6"
  final String itemId; // TAP: OPEN THIS ITEM
  final String key; // THE SAME NOTICE KEEPS THE SAME KEY (FOR THE RED DOT)
}

// THE NOTIFICATIONS SHEET UNDER THE BELL
// NOTHING IS STORED: REMINDERS COME FROM EXPIRY DATES (THE USE SOON RULE),
// AND ACTIVITY COMES FROM WHO ADDED OR CHANGED AN ITEM IN THE LAST 3 DAYS
class NotificationsController extends ChangeNotifier {
  NotificationsController(this._kitchen) {
    _kitchen.addListener(notifyListeners);
    _loadSeenKeys();
  }

  final KitchenController _kitchen;

  static const int activityDays = 3;
  static const int mostActivity = 8;
  static const String _prefsKey = 'seen_notification_keys';

  // THE NOTICES ALREADY SEEN ON THIS PHONE
  final Set<String> _seenKeys = {};
  bool _isLoaded = false;

  Future<void> _loadSeenKeys() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_prefsKey) ?? [];
    _seenKeys.addAll(saved);
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _saveSeenKeys() async {
    final prefs = await SharedPreferences.getInstance();
    // Keep only keys that still exist in current notices so storage stays clean
    final activeKeys = notices.map((n) => n.key).toSet();
    _seenKeys.retainAll(activeKeys);
    await prefs.setStringList(_prefsKey, _seenKeys.toList());
  }

  // EVERY NOTICE: REMINDERS FIRST (SOONEST FIRST), THEN ACTIVITY (NEWEST FIRST)
  List<Notice> get notices {
    return [..._reminders(), ..._activity()];
  }

  // THE RED DOT ON THE BELL: HIDE UNTIL PREFS LOAD SO IT DOESN'T FLASH ON STARTUP
  bool get hasUnseen {
    if (!_isLoaded) return false;
    return notices.any((notice) => !_seenKeys.contains(notice.key));
  }

  // OPENING THE SHEET COUNTS AS SEEING EVERYTHING ON IT
  void markAllSeen() {
    _seenKeys.addAll(notices.map((notice) => notice.key));
    notifyListeners();
    _saveSeenKeys();
  }

  // REMINDERS: EVERY ITEM ON USE SOON
  List<Notice> _reminders() {
    final dayFormat = DateFormat('EEE, MMM d');
    return _kitchen.useSoonItems.map((item) {
      final days = item.daysLeft!;
      final place = item.storage.label;
      // NO-BREAK SPACES KEEP "Wed, Dec 9" TOGETHER ON ONE LINE
      final date = dayFormat.format(item.expiryDate!).replaceAll(' ', ' ');

      // 1 - THE WORDS FOR HOW CLOSE THE DATE IS
      var kind = NoticeKind.soon;
      var title = '${item.name}: $days days left';
      var detail = '$place · use by $date';
      if (days < 0) {
        kind = NoticeKind.pastDate;
        title = '${item.name} is past its date';
        detail = '$place · was due $date';
      } else if (days == 0) {
        kind = NoticeKind.today;
        title = '${item.name} needs using today';
      } else if (days == 1) {
        title = '${item.name}: 1 day left';
      }

      // 2 - THE KEY CHANGES WHEN THE DAY CHANGES, SO EACH DAY IS NEW AGAIN
      return Notice(
        kind: kind,
        title: title,
        detail: detail,
        itemId: item.id,
        key: 'remind-${item.id}-$days',
      );
    }).toList();
  }

  // ACTIVITY: "Bea added Milk" AND "Rice is low, so it's on Shopping"
  List<Notice> _activity() {
    final now = DateTime.now();
    final since = now.subtract(const Duration(days: activityDays));
    final events = <_Activity>[];

    for (final item in _kitchen.items) {
      // 1 - ADDED IN THE LAST 3 DAYS
      final createdAt = item.createdAt;
      if (createdAt != null && createdAt.isAfter(since)) {
        final who = _capitalized(_kitchen.nameOf(item.addedBy));
        events.add(
          _Activity(
            time: createdAt,
            notice: Notice(
              kind: NoticeKind.added,
              title: '$who added ${item.name}',
              detail: '${item.storage.label} · ${_timeAgo(createdAt, now)}',
              itemId: item.id,
              key: 'added-${item.id}',
            ),
          ),
        );
      }

      // 2 - ON SHOPPING, CHANGED IN THE LAST 3 DAYS
      final updatedAt = item.updatedAt;
      if (item.isLow && updatedAt != null && updatedAt.isAfter(since)) {
        final who = _capitalized(_kitchen.nameOf(item.updatedBy));
        events.add(
          _Activity(
            time: updatedAt,
            notice: Notice(
              kind: NoticeKind.low,
              title: _lowTitle(item),
              detail: '$who · ${_timeAgo(updatedAt, now)}',
              itemId: item.id,
              key: 'low-${item.id}-${updatedAt.millisecondsSinceEpoch}',
            ),
          ),
        );
      }
    }

    // 3 - NEWEST FIRST, AND NOT TOO MANY
    events.sort((first, second) => second.time.compareTo(first.time));
    return events.take(mostActivity).map((event) => event.notice).toList();
  }

  String _lowTitle(PantryItem item) {
    if (item.isOut) {
      return '${item.name} is used up, so it’s on Shopping';
    }
    return '${item.name} is low, so it’s on Shopping';
  }

  // "you" -> "You"
  String _capitalized(String name) {
    if (name.isEmpty) {
      return name;
    }
    return name[0].toUpperCase() + name.substring(1);
  }

  // "just now", "5 min ago", "2 hours ago", "yesterday", "3 days ago"
  String _timeAgo(DateTime time, DateTime now) {
    final gap = now.difference(time);
    if (gap.inMinutes < 1) {
      return 'just now';
    }
    if (gap.inMinutes < 60) {
      return '${gap.inMinutes} min ago';
    }
    if (gap.inHours < 24) {
      return gap.inHours == 1 ? '1 hour ago' : '${gap.inHours} hours ago';
    }
    if (gap.inDays == 1) {
      return 'yesterday';
    }
    return '${gap.inDays} days ago';
  }

  @override
  void dispose() {
    _kitchen.removeListener(notifyListeners);
    super.dispose();
  }
}

// AN ACTIVITY NOTICE AND WHEN IT HAPPENED (FOR SORTING NEWEST FIRST)
class _Activity {
  const _Activity({required this.time, required this.notice});

  final DateTime time;
  final Notice notice;
}
