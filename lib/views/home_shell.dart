import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../controllers/households_controller.dart';
import '../controllers/item_form_controller.dart';
import '../controllers/kitchen_controller.dart';
import '../controllers/notifications_controller.dart';
import '../controllers/session_controller.dart';
import '../controllers/shopping_controller.dart';
import '../models/pantry_item.dart';
import 'household/household_screen.dart';
import 'household/households_sheet.dart';
import 'kitchen/item_sheet.dart';
import 'kitchen/kitchen_screen.dart';
import 'notifications/notifications_sheet.dart';
import 'shopping/shopping_screen.dart';
import 'theme/app_colors.dart';
import 'theme/app_text.dart';
import 'theme/chunky_box.dart';
import 'use_soon/use_soon_screen.dart';
import 'widgets/pantry_header.dart';
import 'widgets/pantry_nav_bar.dart';
import 'widgets/undo_snack_bar.dart';

// THE 3 MAIN TABS WITH THE FLOATING NAV BAR, AND THE "Add item" BUTTON
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.session,
    required this.kitchen,
    required this.shopping,
    required this.households,
    required this.notifications,
    required this.itemForm,
  });

  final SessionController session;
  final KitchenController kitchen;
  final ShoppingController shopping;
  final HouseholdsController households;
  final NotificationsController notifications;
  final ItemFormController itemForm;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedTab = 0; // 0 KITCHEN, 1 SHOPPING, 2 HOUSEHOLD

  // 1 - "Add item": A BLANK FORM
  Future<void> _addItem() async {
    widget.itemForm.startAdding();
    await _openForm('added to the kitchen');
  }

  // 2 - THE PENCIL ON THE ITEM SHEET: THE FORM FILLED IN
  Future<void> _editItem(PantryItem item) async {
    widget.itemForm.startEditing(item);
    await _openForm('saved');
  }

  // 3 - THE FORM RETURNS THE SAVED NAME, OR NULL WHEN IT WAS CLOSED
  Future<void> _openForm(String doneWords) async {
    final messenger = ScaffoldMessenger.of(context);
    // AN OLD "Undo" MESSAGE WOULD COVER THE SAVE BUTTON, SO CLEAR IT FIRST
    messenger.hideCurrentSnackBar();
    // (ROUTES FROM THE routes: MAP ARE UNTYPED, SO THE RESULT IS CHECKED HERE)
    final result = await Navigator.of(context).pushNamed(AppRoutes.itemForm);
    if (result is String) {
      // OFFLINE: SAY IT IS SAFE ON THE PHONE AND WILL SYNC LATER
      var message = '$result $doneWords';
      if (widget.kitchen.isOffline) {
        message = 'Saved on this phone. It will sync when you’re back online.';
      }
      showUndoSnackBar(messenger, message: message);
    }
  }

  // 4 - THE USE SOON GLANCE CARD: OPEN USE SOON ON TOP OF THE TABS
  void _openUseSoon() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) {
          return UseSoonScreen(kitchen: widget.kitchen, onEditItem: _editItem);
        },
      ),
    );
  }

  // 5 - THE OTHER GLANCE CARDS AND "Back to kitchen" SWITCH TABS
  void _showTab(int tab) {
    setState(() => _selectedTab = tab);
  }

  // 6 - "Unit 3B ▾": SWITCH KITCHEN, OR START OR JOIN ANOTHER ONE
  Future<void> _openHouseholds() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    messenger.hideCurrentSnackBar();
    final householdBefore = widget.session.household?.id;

    final choice = await showHouseholdsSheet(
      context,
      households: widget.households,
    );

    // 1 - THE SETUP SCREENS, BUT FROM INSIDE THE APP (BACK RETURNS HERE)
    if (choice == HouseholdsSheetChoice.startNew) {
      navigator.pushNamed(AppRoutes.nameHousehold);
      return;
    }
    if (choice == HouseholdsSheetChoice.join) {
      navigator.pushNamed(AppRoutes.joinHousehold);
      return;
    }

    // 2 - SWITCHED: SAY WHERE WE ARE NOW
    final household = widget.session.household;
    if (household != null && household.id != householdBefore) {
      showUndoSnackBar(messenger, message: 'Now in ${household.name}');
    }
  }

  // 7 - THE BELL: TAPPING A NOTICE OPENS THAT ITEM
  Future<void> _openNotifications() async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final itemId = await showNotificationsSheet(
      context,
      notifications: widget.notifications,
    );
    if (itemId == null || widget.kitchen.itemById(itemId) == null) {
      return;
    }
    if (!mounted) {
      return;
    }
    showItemSheet(
      context,
      kitchen: widget.kitchen,
      itemId: itemId,
      onEdit: _editItem,
    );
  }

  // 8 - AFTER "Leave household": ANOTHER KITCHEN, OR BACK TO SETUP
  void _afterLeaving(String oldName) {
    if (widget.session.hasHousehold) {
      _showTab(0);
      showUndoSnackBar(
        ScaffoldMessenger.of(context),
        message: 'You left $oldName',
      );
      return;
    }
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.choice, (route) => false);
  }

  // THE TOP OF EVERY TAB: "Unit 3B ▾" AND THE BELL (PLUS "?" ON KITCHEN)
  Widget _header({VoidCallback? onHelp}) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.session, widget.notifications]),
      builder: (context, child) {
        return PantryHeader(
          householdName: widget.session.household?.name ?? '',
          hasUnseen: widget.notifications.hasUnseen,
          onSwitchHousehold: _openHouseholds,
          onNotifications: _openNotifications,
          onHelp: onHelp,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // THE ADD ITEM BUTTON ONLY SHOWS ON KITCHEN
    Widget? addButton;
    if (_selectedTab == 0) {
      addButton = _AddItemButton(onPressed: _addItem);
    }

    return ListenableBuilder(
      listenable: widget.kitchen,
      builder: (context, child) {
        final tabs = [
          KitchenScreen(
            session: widget.session,
            kitchen: widget.kitchen,
            onAddItem: _addItem,
            onEditItem: _editItem,
            onOpenUseSoon: _openUseSoon,
            onOpenShopping: () => _showTab(1),
            onOpenHousehold: () => _showTab(2),
            header: _header(
              onHelp: () => widget.session.setSeenKitchenTips(false),
            ),
          ),
          ShoppingScreen(
            shopping: widget.shopping,
            onBackToKitchen: () => _showTab(0),
            header: _header(),
          ),
          HouseholdScreen(
            session: widget.session,
            kitchen: widget.kitchen,
            header: _header(),
            onLeft: _afterLeaving,
          ),
        ];

        return Scaffold(
          // LET THE PAGES SCROLL BEHIND THE FLOATING NAV BAR
          extendBody: true,
          // ALL 3 TABS STAY BUILT (SO SCROLL AND SEARCH ARE KEPT);
          // THE CHOSEN ONE FADES IN ON TOP
          body: Stack(
            fit: StackFit.expand,
            children: [
              for (var index = 0; index < tabs.length; index++)
                _FadingTab(isShown: index == _selectedTab, child: tabs[index]),
            ],
          ),
          floatingActionButton: addButton,
          bottomNavigationBar: PantryNavBar(
            selectedTab: _selectedTab,
            shoppingCount: widget.kitchen.lowCount,
            onTabPressed: _showTab,
          ),
        );
      },
    );
  }
}

// ONE TAB: FADES AND LIFTS IN WHEN CHOSEN, AND CAN'T BE TAPPED WHILE HIDDEN
class _FadingTab extends StatelessWidget {
  const _FadingTab({required this.isShown, required this.child});

  final bool isShown;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 220);
    return IgnorePointer(
      ignoring: !isShown,
      child: ExcludeSemantics(
        excluding: !isShown,
        child: AnimatedOpacity(
          opacity: isShown ? 1 : 0,
          duration: duration,
          curve: Curves.easeOut,
          child: AnimatedSlide(
            offset: isShown ? Offset.zero : const Offset(0, 0.015),
            duration: duration,
            curve: Curves.easeOut,
            child: TickerMode(enabled: isShown, child: child),
          ),
        ),
      ),
    );
  }
}

// "+ Add item": THE BLUE PILL WITH A HARD SHADOW
class _AddItemButton extends StatelessWidget {
  const _AddItemButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: chunkyBox(
        color: AppColors.brandPrimary,
        radius: 999,
        floating: true,
      ),
      child: Material(
        color: Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 15, 26, 15),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.add_rounded,
                  size: 22,
                  color: AppColors.surface,
                ),
                const SizedBox(width: 8),
                Text(
                  'Add item',
                  style: AppText.bodyStrong.copyWith(color: AppColors.surface),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
