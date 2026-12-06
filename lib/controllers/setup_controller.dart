import 'package:flutter/foundation.dart';

import '../models/household.dart';
import '../models/invite_code.dart';
import '../models/pantry_database.dart';
import 'session_controller.dart';

// WHERE THE JOIN SCREEN IS UP TO
enum JoinStep { typing, checking, notFound, found, failed }

// CREATE A HOUSEHOLD, OR JOIN ONE WITH AN INVITE CODE
class SetupController extends ChangeNotifier {
  SetupController(this._database, this._session);

  final PantryDatabase _database;
  final SessionController _session;

  static const int longestHouseholdName = 30;

  bool _isBusy = false;
  String? _nameError;
  bool _addingAnother = false; // OPENED FROM "Your households", NOT FIRST SETUP

  String _code = '';
  JoinStep _joinStep = JoinStep.typing;
  Household? _foundHousehold;
  List<String> _foundMemberNames = [];

  bool get isBusy => _isBusy;
  String? get nameError => _nameError;
  String get code => _code;
  JoinStep get joinStep => _joinStep;
  Household? get foundHousehold => _foundHousehold;
  bool get addingAnother => _addingAnother;

  // CALLED WHEN "Name your household" OR "Join a household" OPENS.
  // ALREADY IN A KITCHEN MEANS THIS IS AN EXTRA ONE, SO THE SCREENS
  // HIDE "Step 2 of 3"
  void startSetup() {
    _addingAnother = _session.hasHousehold;
  }

  // CREATING

  // HOUSEHOLD NAME RULE: REQUIRED, AT MOST 30 CHARACTERS
  String? checkHouseholdName(String nameText) {
    final name = nameText.trim();
    if (name.isEmpty) {
      return 'Enter a name';
    }
    if (name.length > longestHouseholdName) {
      return 'Keep it to $longestHouseholdName characters or less';
    }
    return null;
  }

  // HIDE THE NAME ERROR ONCE THEY START TYPING AGAIN
  void nameChanged() {
    if (_nameError != null) {
      _nameError = null;
      notifyListeners();
    }
  }

  // RETURNS TRUE WHEN THE HOUSEHOLD IS SAVED
  Future<bool> createHousehold(String nameText) async {
    // 1 - CHECK THE NAME
    _nameError = checkHouseholdName(nameText);
    if (_nameError != null) {
      notifyListeners();
      return false;
    }

    // 2 - SHOW THAT WE ARE WORKING
    _isBusy = true;
    notifyListeners();

    try {
      // 3 - SAVE IT TO FIRESTORE
      final household = await _database.createHousehold(
        name: nameText.trim(),
        user: _session.user!,
        memberName: _session.firstName,
      );

      // 4 - SWITCH THE APP INTO THE NEW KITCHEN
      _session.enterHousehold(household);
      return true;
    } catch (error) {
      debugPrint('CREATE HOUSEHOLD FAILED: $error');
      _nameError = "Couldn't create it. Check your connection and try again.";
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  // JOINING

  // CALLED EVERY TIME THE CODE BOXES CHANGE
  Future<void> codeChanged(String typedText) async {
    // 1 - TIDY THE CODE AND FORGET THE LAST RESULT
    final code = InviteCode.clean(typedText);
    _code = code;
    _foundHousehold = null;
    _foundMemberNames = [];

    // 2 - WAIT UNTIL ALL 6 CHARACTERS ARE THERE
    if (code.length < InviteCode.length) {
      _joinStep = JoinStep.typing;
      notifyListeners();
      return;
    }

    // 3 - LOOK THE CODE UP
    _joinStep = JoinStep.checking;
    notifyListeners();

    try {
      final household = await _database.findHouseholdByCode(code);
      if (household == null) {
        _showResult(code, JoinStep.notFound);
        return;
      }

      // 4 - LOAD WHO IS ALREADY IN, FOR "Bea and Carlo are already in."
      final members = await _database.loadMembers(household.id);
      if (code != _code) {
        return;
      }
      _foundHousehold = household;
      _foundMemberNames = members.map((member) => member.name).toList();
      _showResult(code, JoinStep.found);
    } catch (error) {
      debugPrint('CODE LOOKUP FAILED: $error');
      _showResult(code, JoinStep.failed);
    }
  }

  // THE LINE UNDER THE CODE BOXES
  String get joinMessage {
    switch (_joinStep) {
      case JoinStep.typing:
        return '';
      case JoinStep.checking:
        return 'Checking the code...';
      case JoinStep.notFound:
        return "We couldn't find a household with that code. "
            'Double-check it with your roommate.';
      case JoinStep.failed:
        return "That didn't work. Check your connection and try again.";
      case JoinStep.found:
        return 'Found it: ${_foundHousehold!.name} · '
            '${_whoIsAlreadyIn()}';
    }
  }

  // RETURNS TRUE WHEN THE USER IS IN THE HOUSEHOLD
  Future<bool> joinFoundHousehold() async {
    final household = _foundHousehold;
    final user = _session.user;
    if (household == null || user == null) {
      return false;
    }

    // 1 - SHOW THAT WE ARE WORKING
    _isBusy = true;
    notifyListeners();

    try {
      // 2 - JOIN, OR JUST SWITCH IF THEY ARE ALREADY A BUDDY THERE
      final alreadyIn = household.memberIds.contains(user.uid);
      if (alreadyIn) {
        await _database.setCurrentHousehold(user.uid, household.id);
      } else {
        await _database.joinHousehold(
          household: household,
          user: user,
          memberName: _session.firstName,
        );
      }

      // 3 - SWITCH THE APP INTO THAT KITCHEN
      final memberIds = [...household.memberIds];
      if (!alreadyIn) {
        memberIds.add(user.uid);
      }
      _session.enterHousehold(
        Household(
          id: household.id,
          name: household.name,
          inviteCode: household.inviteCode,
          createdBy: household.createdBy,
          memberIds: memberIds,
          createdAt: household.createdAt,
        ),
      );
      return true;
    } catch (error) {
      debugPrint('JOIN FAILED: $error');
      _joinStep = JoinStep.failed;
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  // START THE JOIN SCREEN FRESH
  void clearJoin() {
    _code = '';
    _joinStep = JoinStep.typing;
    _foundHousehold = null;
    _foundMemberNames = [];
  }

  // SHOW A RESULT, UNLESS THE CODE CHANGED WHILE WE WERE WAITING
  void _showResult(String checkedCode, JoinStep step) {
    if (checkedCode != _code) {
      return;
    }
    _joinStep = step;
    notifyListeners();
  }

  // "Bea is already in." / "Bea and Carlo are already in." / "Bea, Carlo and Dan..."
  String _whoIsAlreadyIn() {
    final names = _foundMemberNames;
    if (names.isEmpty) {
      return 'Nobody is in yet.';
    }
    if (names.length == 1) {
      return '${names.first} is already in.';
    }
    final allButLast = names.sublist(0, names.length - 1).join(', ');
    return '$allButLast and ${names.last} are already in.';
  }
}
