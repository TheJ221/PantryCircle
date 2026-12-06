import 'package:flutter/foundation.dart';

import '../models/freshness_rules.dart';
import '../models/household.dart';
import '../models/member.dart';
import '../models/pantry_database.dart';
import 'session_controller.dart';

// ONE CARD ON THE "Your households" SHEET
class HouseholdSummary {
  const HouseholdSummary({
    required this.household,
    required this.members,
    required this.itemCount,
    required this.useSoonCount,
    required this.toBuyCount,
  });

  final Household household;
  final List<Member> members;
  final int itemCount;
  final int useSoonCount;
  final int toBuyCount;
}

// THE "Your households" SHEET: EVERY HOUSEHOLD THE USER IS IN, AND SWITCHING
class HouseholdsController extends ChangeNotifier {
  HouseholdsController(this._database, this._session);

  final PantryDatabase _database;
  final SessionController _session;

  List<HouseholdSummary> _summaries = [];
  bool _isLoading = false;
  bool _loadFailed = false;

  List<HouseholdSummary> get summaries => _summaries;
  bool get isLoading => _isLoading;
  bool get loadFailed => _loadFailed;
  String? get currentHouseholdId => _session.household?.id;

  // LOAD A SUMMARY OF EVERY HOUSEHOLD (WHEN THE SHEET OPENS)
  Future<void> loadSummaries() async {
    final user = _session.user;
    if (user == null) {
      return;
    }

    // 1 - SHOW A SPINNER ONLY THE FIRST TIME, AFTER THAT REFRESH QUIETLY
    _isLoading = _summaries.isEmpty;
    _loadFailed = false;
    notifyListeners();

    try {
      // 2 - LOAD THEM ALL AT THE SAME TIME
      final loaded = await Future.wait(user.householdIds.map(_loadSummary));
      _summaries = loaded.whereType<HouseholdSummary>().toList();
    } catch (error) {
      debugPrint('LOADING HOUSEHOLDS FAILED: $error');
      _loadFailed = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ONE HOUSEHOLD: ITS BUDDIES AND WHAT IS IN ITS KITCHEN
  Future<HouseholdSummary?> _loadSummary(String householdId) async {
    // 1 - THE HOUSEHOLD ITSELF (NULL IF IT WAS DELETED)
    final household = await _database.loadHousehold(householdId);
    if (household == null) {
      return null;
    }

    // 2 - ITS BUDDIES (ONLY PEOPLE STILL IN IT) AND ITS ITEMS
    final allMembers = await _database.loadMembers(householdId);
    final members = allMembers
        .where((member) => household.memberIds.contains(member.uid))
        .toList();
    final items = await _database.loadItems(householdId);

    // 3 - COUNT WHAT THE CARD SAYS: "5 to use soon · 3 to buy"
    final today = DateTime.now();
    final useSoonCount = items.where((item) {
      return !item.isOut &&
          FreshnessRules.needsUsingSoon(item.expiryDate, today);
    }).length;
    final toBuyCount = items.where((item) => item.isLow).length;

    return HouseholdSummary(
      household: household,
      members: members,
      itemCount: items.length,
      useSoonCount: useSoonCount,
      toBuyCount: toBuyCount,
    );
  }

  // TAP A CARD: SHOW THAT KITCHEN
  void switchTo(HouseholdSummary summary) {
    _session.switchHousehold(summary.household);
    notifyListeners();
  }
}
