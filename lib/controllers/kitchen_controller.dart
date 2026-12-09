import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/freshness_rules.dart';
import '../models/member.dart';
import '../models/pantry_database.dart';
import '../models/pantry_item.dart';
import '../models/storage_place.dart';
import 'session_controller.dart';

// THE LIVE KITCHEN LIST: FILTER, SEARCH, AND THE QUICK UPDATES FROM THE ITEM SHEET
class KitchenController extends ChangeNotifier {
  KitchenController(this._database, this._session) {
    // FOLLOW WHICHEVER HOUSEHOLD IS ON SCREEN (SIGN IN, CREATE, JOIN, SWITCH)
    _session.addListener(_followHousehold);
    _followHousehold();
  }

  final PantryDatabase _database;
  final SessionController _session;

  String? _householdId;
  String _memberIdsSeen = ''; // TO NOTICE WHEN A BUDDY JOINS OR LEAVES
  StreamSubscription<ItemsUpdate>? _itemsSubscription;

  List<PantryItem> _items = [];
  Map<String, Member> _members = {};
  bool _isLoading = true;
  bool _waitingToSync = false;

  // OFFLINE: ONLY AFTER THE SERVER HAS BEEN OUT OF REACH FOR A FEW SECONDS,
  // SO OPENING THE APP (WHICH SHOWS THE PHONE'S COPY FIRST) DOESN'T FLASH IT
  bool _isOffline = false;
  Timer? _offlineTimer;

  StoragePlace? _filter; // NULL = ALL
  String _search = '';

  List<PantryItem> get items => _items;
  bool get isLoading => _isLoading;
  bool get waitingToSync => _waitingToSync;
  bool get isOffline => _isOffline;
  bool get isEmpty => _items.isEmpty;
  String get householdName => _session.household?.name ?? '';
  StoragePlace? get filter => _filter;
  String get search => _search;

  // HOW MANY ITEMS ARE ON SHOPPING (FOR THE BADGE ON THE NAV BAR)
  int get lowCount => _items.where((item) => item.isLow).length;

  // LOADING

  // START (OR RESTART) THE LIVE LIST WHEN THE HOUSEHOLD CHANGES
  void _followHousehold() {
    final household = _session.household;
    final householdId = household?.id;
    if (householdId == _householdId) {
      // SAME KITCHEN, BUT A BUDDY JOINED OR LEFT: RELOAD THE NAMES
      final memberIds = household?.memberIds.join(',') ?? '';
      if (householdId != null && memberIds != _memberIdsSeen) {
        _memberIdsSeen = memberIds;
        _loadMembers(householdId);
      }
      return;
    }
    _memberIdsSeen = household?.memberIds.join(',') ?? '';

    // 1 - STOP LISTENING TO THE OLD HOUSEHOLD
    _itemsSubscription?.cancel();
    _householdId = householdId;
    _items = [];
    _members = {};
    _isLoading = householdId != null;
    notifyListeners();
    if (householdId == null) {
      return;
    }

    // 2 - LISTEN TO THE NEW HOUSEHOLD'S ITEMS
    _itemsSubscription = _database
        .watchItems(householdId)
        .listen(
          (update) {
            _items = update.items;
            _waitingToSync = update.waitingToSync;
            _isLoading = false;
            _noticeConnection(update.fromPhoneOnly);
            notifyListeners();
          },
          onError: (Object error) {
            debugPrint('LOADING ITEMS FAILED: $error');
            _isLoading = false;
            notifyListeners();
          },
        );

    // 3 - LOAD THE BUDDY NAMES FOR "added by Bea"
    _loadMembers(householdId);
  }

  Future<void> _loadMembers(String householdId) async {
    try {
      final members = await _database.loadMembers(householdId);
      if (householdId != _householdId) {
        return;
      }
      // ONLY PEOPLE STILL IN THE HOUSEHOLD (A BUDDY WHO LEFT KEEPS THEIR CARD)
      final memberIds = _session.household?.memberIds ?? [];
      _members = {
        for (final member in members)
          if (memberIds.contains(member.uid)) member.uid: member,
      };
      notifyListeners();
    } catch (error) {
      debugPrint('LOADING BUDDIES FAILED: $error');
    }
  }

  // EVERY BUDDY IN THE HOUSEHOLD, OLDEST FIRST (FOR THE AVATARS)
  List<Member> get members => _members.values.toList();

  // OFFLINE OR BACK ONLINE
  void _noticeConnection(bool fromPhoneOnly) {
    // 1 - BACK ONLINE: SAY SO RIGHT AWAY
    if (!fromPhoneOnly) {
      _offlineTimer?.cancel();
      _offlineTimer = null;
      _isOffline = false;
      return;
    }

    // 2 - NO SERVER: WAIT A MOMENT BEFORE CALLING IT OFFLINE
    if (_isOffline || _offlineTimer != null) {
      return;
    }
    _offlineTimer = Timer(const Duration(seconds: 3), () {
      _offlineTimer = null;
      _isOffline = true;
      notifyListeners();
    });
  }

  // "Try again now" ON THE OFFLINE BUDDY
  Future<void> tryToReconnect() async {
    try {
      await _database.reconnect();
    } catch (error) {
      debugPrint('RECONNECTING FAILED: $error');
    }
  }

  // THE NAMES OF THE OTHER BUDDIES ("Bea and Carlo")
  List<String> get otherBuddyNames {
    final myUid = _session.user?.uid;
    return _members.values
        .where((member) => member.uid != myUid)
        .map((member) => member.name)
        .toList();
  }

  // "you" OR THE BUDDY'S NAME
  String nameOf(String uid) {
    if (uid == _session.user?.uid) {
      return 'you';
    }
    return _members[uid]?.name ?? 'a buddy';
  }

  String? personalLabelFor(String? ownerUid) {
    if (ownerUid == null) return null;
    if (ownerUid == _session.user?.uid) return 'Just mine';
    return 'For ${nameOf(ownerUid)} only';
  }

  // FINDING ITEMS

  PantryItem? itemById(String itemId) {
    for (final item in _items) {
      if (item.id == itemId) {
        return item;
      }
    }
    return null;
  }

  // ALL ITEMS IN ONE PLACE (FOR THE FILTER CHIP COUNTS)
  int countIn(StoragePlace? place) {
    if (place == null) {
      return _items.length;
    }
    return _items.where((item) => item.storage == place).length;
  }

  // THE ITEMS TO SHOW IN ONE SECTION: SEARCHED, THEN THE ONES TO USE FIRST ON TOP
  List<PantryItem> itemsToShowIn(StoragePlace place) {
    // 1 - ONLY THIS PLACE, AND ONLY NAMES THAT MATCH THE SEARCH
    final searchText = _search.trim().toLowerCase();
    final shown = _items.where((item) {
      if (item.storage != place) {
        return false;
      }
      return item.name.toLowerCase().contains(searchText);
    }).toList();

    // 2 - SOONEST EXPIRY FIRST, NO DATE LAST, THEN A TO Z
    shown.sort((first, second) {
      final firstDays = first.daysLeft;
      final secondDays = second.daysLeft;
      if (firstDays != secondDays) {
        if (firstDays == null) {
          return 1;
        }
        if (secondDays == null) {
          return -1;
        }
        return firstDays.compareTo(secondDays);
      }
      return first.name.toLowerCase().compareTo(second.name.toLowerCase());
    });
    return shown;
  }

  // THE PLACES TO SHOW FOR THE CHOSEN FILTER CHIP
  List<StoragePlace> get placesToShow {
    final filter = _filter;
    if (filter != null) {
      return [filter];
    }
    return StoragePlace.values;
  }

  // USE SOON: ITEMS WITHIN 3 DAYS OF THEIR DATE (OR PAST IT), SOONEST FIRST
  // ITEMS THAT ARE USED UP ARE LEFT OUT, THERE IS NOTHING LEFT TO EAT
  List<PantryItem> get useSoonItems {
    final today = DateTime.now();
    final soon = _items.where((item) {
      if (item.isOut) {
        return false;
      }
      return FreshnessRules.needsUsingSoon(item.expiryDate, today);
    }).toList();
    soon.sort((first, second) {
      final byDays = first.daysLeft!.compareTo(second.daysLeft!);
      if (byDays != 0) {
        return byDays;
      }
      return first.name.toLowerCase().compareTo(second.name.toLowerCase());
    });
    return soon;
  }

  // THE ITEM THE BUDDY SHOULD POINT AT: THE ONE CLOSEST TO EXPIRING
  PantryItem? get mostUrgentItem {
    final soon = useSoonItems;
    return soon.isEmpty ? null : soon.first;
  }

  void setFilter(StoragePlace? place) {
    _filter = place;
    notifyListeners();
  }

  void setSearch(String text) {
    _search = text;
    notifyListeners();
  }

  // QUICK UPDATES (UPDATE IN CRUD)
  // EACH ONE SETS "updatedBy" TO THE CURRENT USER

  // ± ON THE ITEM SHEET, RUNNING LOW AND USED UP
  // RETURNS TRUE WHEN THE ITEM HAS JUST GONE ON SHOPPING
  bool changeQuantity(PantryItem item, int newQuantity) {
    final quantity = newQuantity.clamp(0, 999);
    final wasLow = item.isLow;
    final changed = item.copyWith(quantity: quantity);
    _save(changed);
    return !wasLow && changed.isLow;
  }

  // OPENED ON / OFF
  void toggleOpened(PantryItem item) {
    _save(item.copyWith(opened: !item.opened));
  }

  // UNDO A QUICK UPDATE BY SAVING THE ITEM AS IT WAS
  void putBack(PantryItem oldItem) {
    _save(oldItem);
  }

  // SAVE A CHANGED ITEM (USED BY RESTOCK ON SHOPPING)
  void updateItem(PantryItem item) {
    _save(item);
  }

  // DELETE IN CRUD: REMOVE FROM KITCHEN
  void remove(PantryItem item) {
    final householdId = _householdId;
    if (householdId == null) {
      return;
    }
    _database.deleteItem(householdId, item.id).catchError((Object error) {
      debugPrint('REMOVING ITEM FAILED: $error');
    });
  }

  // UNDO "Remove from kitchen"
  void undoRemove(PantryItem item) {
    final householdId = _householdId;
    if (householdId == null) {
      return;
    }
    _database.restoreItem(householdId, item).catchError((Object error) {
      debugPrint('PUTTING ITEM BACK FAILED: $error');
    });
  }

  void _save(PantryItem item) {
    final householdId = _householdId;
    final uid = _session.user?.uid;
    if (householdId == null || uid == null) {
      return;
    }
    // NOT AWAITED: THE LIVE LIST SHOWS THE CHANGE RIGHT AWAY, EVEN OFFLINE
    _database.saveItem(householdId, item.copyWith(updatedBy: uid)).catchError((
      Object error,
    ) {
      debugPrint('SAVING ITEM FAILED: $error');
    });
  }

  @override
  void dispose() {
    _session.removeListener(_followHousehold);
    _itemsSubscription?.cancel();
    _offlineTimer?.cancel();
    super.dispose();
  }
}
