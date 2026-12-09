import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/auth_service.dart';
import '../models/household.dart';
import '../models/pantry_database.dart';

// WHO IS SIGNED IN, AND WHICH KITCHEN THEY ARE LOOKING AT
class SessionController extends ChangeNotifier {
  SessionController(this._authService, this._database);

  final AuthService _authService;
  final PantryDatabase _database;

  AppUser? _user;
  Household? _household;
  StreamSubscription<Household?>? _householdSubscription;
  bool _isBusy = false;
  String? _errorMessage;

  AppUser? get user => _user;
  Household? get household => _household;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  bool get isSignedIn => _user != null;
  bool get hasHousehold => _household != null;

  // FIRST NAME ONLY, FOR "Signed in as Jim" AND THE BUDDY LIST
  String get firstName {
    final fullName = _user?.name ?? '';
    if (fullName.trim().isEmpty) {
      return 'Buddy';
    }
    return fullName.trim().split(' ').first;
  }

  // RUNS ONCE WHEN THE APP OPENS, SO A RETURNING USER SKIPS SETUP
  Future<void> start() async {
    final firebaseUser = _authService.currentUser;
    if (firebaseUser == null) {
      return;
    }

    try {
      await _loadUserAndHousehold(firebaseUser);
    } catch (error) {
      // NO CONNECTION AND NOTHING SAVED ON THE PHONE YET: START AT WELCOME
      debugPrint('SESSION START FAILED: $error');
      _user = null;
      _household = null;
    }
    _followHousehold();
    notifyListeners();
  }

  // CONTINUE WITH GOOGLE. RETURNS TRUE WHEN THE USER IS SIGNED IN
  Future<bool> signIn() async {
    // 1 - SHOW THAT WE ARE WORKING
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 2 - SIGN IN WITH GOOGLE (NULL MEANS THEY CLOSED THE PICKER)
      final firebaseUser = await _authService.signInWithGoogle();
      if (firebaseUser == null) {
        return false;
      }

      // 3 - LOAD THEIR PROFILE AND KITCHEN
      await _loadUserAndHousehold(firebaseUser);
      _followHousehold();
      return true;
    } catch (error) {
      debugPrint('SIGN IN FAILED: $error');
      _errorMessage = "Couldn't sign in. Check your connection and try again.";
      return false;
    } finally {
      // 4 - STOP SHOWING BUSY
      _isBusy = false;
      notifyListeners();
    }
  }

  // SIGN OUT AND FORGET THE KITCHEN
  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _household = null;
    _followHousehold();
    notifyListeners();
  }

  // CALLED BY SETUP AFTER A HOUSEHOLD IS CREATED OR JOINED
  void enterHousehold(Household household) {
    final currentUser = _user;
    if (currentUser == null) {
      return;
    }

    // 1 - REMEMBER THE NEW HOUSEHOLD IN THE USER'S LIST
    final householdIds = [...currentUser.householdIds];
    if (!householdIds.contains(household.id)) {
      householdIds.add(household.id);
    }

    // 2 - MAKE IT THE KITCHEN ON SCREEN
    _user = currentUser.copyWith(
      householdIds: householdIds,
      currentHouseholdId: household.id,
    );
    _household = household;
    _followHousehold();
    notifyListeners();
  }

  // "Your households" SHEET: SHOW ANOTHER KITCHEN
  void switchHousehold(Household household) {
    final currentUser = _user;
    if (currentUser == null || household.id == _household?.id) {
      return;
    }

    // 1 - CHANGE THE SCREEN RIGHT AWAY (KITCHEN AND SHOPPING FOLLOW THIS)
    _user = currentUser.copyWith(currentHouseholdId: household.id);
    _household = household;
    _followHousehold();
    notifyListeners();

    // 2 - REMEMBER IT FOR NEXT TIME THE APP OPENS (NOT AWAITED, WORKS OFFLINE)
    _database.setCurrentHousehold(currentUser.uid, household.id).catchError((
      Object error,
    ) {
      debugPrint('SAVING CURRENT HOUSEHOLD FAILED: $error');
    });
  }

  // "Leave household": RETURNS TRUE WHEN ANOTHER KITCHEN IS LEFT TO SHOW
  Future<bool> leaveHousehold() async {
    final currentUser = _user;
    final leaving = _household;
    if (currentUser == null || leaving == null) {
      return false;
    }

    // 1 - THE HOUSEHOLDS THAT ARE LEFT, AND WHICH ONE TO SHOW NEXT
    final householdIds = currentUser.householdIds
        .where((householdId) => householdId != leaving.id)
        .toList();
    String? nextHouseholdId;
    if (householdIds.isNotEmpty) {
      nextHouseholdId = householdIds.first;
    }

    // 2 - SAVE IT (NOT AWAITED: FIRESTORE SENDS IT LATER IF OFFLINE)
    _database
        .leaveHousehold(
          householdId: leaving.id,
          uid: currentUser.uid,
          nextHouseholdId: nextHouseholdId,
        )
        .catchError((Object error) {
          debugPrint('LEAVING HOUSEHOLD FAILED: $error');
        });

    // 3 - LOAD THE NEXT KITCHEN, IF THERE IS ONE
    Household? nextHousehold;
    if (nextHouseholdId != null) {
      try {
        nextHousehold = await _database.loadHousehold(nextHouseholdId);
      } catch (error) {
        debugPrint('LOADING NEXT HOUSEHOLD FAILED: $error');
      }
    }

    // 4 - SHOW IT (OR NOTHING, SO THE APP GOES BACK TO SETUP)
    if (nextHousehold == null) {
      _user = currentUser.copyWith(
        householdIds: householdIds,
        clearCurrentHousehold: true,
      );
    } else {
      _user = currentUser.copyWith(
        householdIds: householdIds,
        currentHouseholdId: nextHousehold.id,
      );
    }
    _household = nextHousehold;
    _followHousehold();
    notifyListeners();
    return nextHousehold != null;
  }

  // KEEP THE HOUSEHOLD ON SCREEN UP TO DATE (A NEW BUDDY, A NEW NAME)
  void _followHousehold() {
    _householdSubscription?.cancel();
    _householdSubscription = null;
    final householdId = _household?.id;
    if (householdId == null) {
      return;
    }
    _householdSubscription = _database
        .watchHousehold(householdId)
        .listen(
          (household) {
            // IGNORE AN OLD HOUSEHOLD AFTER A SWITCH, OR ONE THAT WAS DELETED
            if (household == null || household.id != _household?.id) {
              return;
            }
            _household = household;
            notifyListeners();
          },
          onError: (Object error) {
            debugPrint('WATCHING HOUSEHOLD FAILED: $error');
          },
        );
  }

  @override
  void dispose() {
    _householdSubscription?.cancel();
    super.dispose();
  }

  // "Skip" ON THE SET UP CARD HIDES IT, "Undo" BRINGS IT BACK
  Future<void> setHidesKitchenSetup(bool hides) async {
    final currentUser = _user;
    if (currentUser == null) {
      return;
    }

    // 1 - CHANGE THE SCREEN RIGHT AWAY
    _user = currentUser.copyWith(hidesKitchenSetup: hides);
    notifyListeners();

    // 2 - SAVE IT (FIRESTORE KEEPS IT AND SENDS IT LATER IF OFFLINE)
    try {
      await _database.setHidesKitchenSetup(currentUser.uid, hides);
    } catch (error) {
      debugPrint('SAVING SETUP CARD CHOICE FAILED: $error');
    }
  }

  // "Got it" ON THE TIPS CARD HIDES IT, "?" IN THE HEADER BRINGS IT BACK
  Future<void> setSeenKitchenTips(bool seen) async {
    final currentUser = _user;
    if (currentUser == null) {
      return;
    }

    // 1 - CHANGE THE SCREEN RIGHT AWAY
    _user = currentUser.copyWith(seenKitchenTips: seen);
    notifyListeners();

    // 2 - SAVE IT (FIRESTORE KEEPS IT AND SENDS IT LATER IF OFFLINE)
    try {
      await _database.setSeenKitchenTips(currentUser.uid, seen);
    } catch (error) {
      debugPrint('SAVING TIPS CARD CHOICE FAILED: $error');
    }
  }

  // LOAD THE USER'S PROFILE (OR MAKE ONE) AND THEIR CURRENT KITCHEN
  Future<void> _loadUserAndHousehold(User firebaseUser) async {
    // 1 - LOAD THE PROFILE, OR SAVE A NEW ONE ON FIRST SIGN-IN
    var appUser = await _database.loadUser(firebaseUser.uid);
    if (appUser == null) {
      appUser = AppUser(
        uid: firebaseUser.uid,
        name: firebaseUser.displayName ?? '',
        email: firebaseUser.email ?? '',
      );
      await _database.saveUser(appUser);
    }
    _user = appUser;

    // 2 - LOAD THE KITCHEN THEY WERE IN LAST TIME
    _household = null;
    final householdId = appUser.currentHouseholdId;
    if (householdId != null) {
      _household = await _database.loadHousehold(householdId);
    }
  }
}
