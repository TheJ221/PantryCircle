import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../controllers/item_form_controller.dart';
import '../controllers/kitchen_controller.dart';
import '../controllers/session_controller.dart';
import '../controllers/shopping_controller.dart';
import '../models/pantry_item.dart';
import 'household/household_screen.dart';
import 'kitchen/kitchen_screen.dart';
import 'shopping/shopping_screen.dart';
import 'theme/app_colors.dart';
import 'theme/app_text.dart';
import 'theme/chunky_box.dart';
import 'use_soon/use_soon_screen.dart';
import 'widgets/pantry_nav_bar.dart';
import 'widgets/undo_snack_bar.dart';

// THE 3 MAIN TABS WITH THE FLOATING NAV BAR, AND THE "Add item" BUTTON
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.session,
    required this.kitchen,
    required this.shopping,
    required this.itemForm,
  });

  final SessionController session;
  final KitchenController kitchen;
  final ShoppingController shopping;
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
      showUndoSnackBar(messenger, message: '$result $doneWords');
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
        return Scaffold(
          // LET THE PAGES SCROLL BEHIND THE FLOATING NAV BAR
          extendBody: true,
          body: IndexedStack(
            index: _selectedTab,
            children: [
              KitchenScreen(
                session: widget.session,
                kitchen: widget.kitchen,
                onAddItem: _addItem,
                onEditItem: _editItem,
                onOpenUseSoon: _openUseSoon,
                onOpenShopping: () => _showTab(1),
                onOpenHousehold: () => _showTab(2),
              ),
              ShoppingScreen(
                shopping: widget.shopping,
                onBackToKitchen: () => _showTab(0),
              ),
              HouseholdScreen(session: widget.session),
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
