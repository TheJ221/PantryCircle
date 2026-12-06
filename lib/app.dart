import 'package:flutter/material.dart';

import 'app_routes.dart';
import 'controllers/households_controller.dart';
import 'controllers/item_form_controller.dart';
import 'controllers/kitchen_controller.dart';
import 'controllers/notifications_controller.dart';
import 'controllers/session_controller.dart';
import 'controllers/setup_controller.dart';
import 'controllers/shopping_controller.dart';
import 'views/add_item/item_form_screen.dart';
import 'views/home_shell.dart';
import 'views/setup/household_choice_screen.dart';
import 'views/setup/household_ready_screen.dart';
import 'views/setup/join_household_screen.dart';
import 'views/setup/name_household_screen.dart';
import 'views/setup/welcome_screen.dart';
import 'views/theme/app_theme.dart';
import 'views/widgets/phone_frame.dart';

// THE APP: ONE THEME, EVERY SCREEN BY NAME, AND WHERE IT OPENS
class PantryCircleApp extends StatelessWidget {
  const PantryCircleApp({
    super.key,
    required this.session,
    required this.setup,
    required this.kitchen,
    required this.shopping,
    required this.households,
    required this.notifications,
    required this.itemForm,
  });

  final SessionController session;
  final SetupController setup;
  final KitchenController kitchen;
  final ShoppingController shopping;
  final HouseholdsController households;
  final NotificationsController notifications;
  final ItemFormController itemForm;

  Widget _homeShell() {
    return HomeShell(
      session: session,
      kitchen: kitchen,
      shopping: shopping,
      households: households,
      notifications: notifications,
      itemForm: itemForm,
    );
  }

  // SIGNED OUT -> WELCOME, NO HOUSEHOLD YET -> SETUP, OTHERWISE -> KITCHEN
  Widget _firstScreen() {
    if (!session.isSignedIn) {
      return WelcomeScreen(session: session);
    }
    if (!session.hasHousehold) {
      return HouseholdChoiceScreen(session: session);
    }
    return _homeShell();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PantryCircle',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      // IN A WIDE BROWSER WINDOW, KEEP THE PHONE LAYOUT IN THE MIDDLE
      builder: (context, child) => PhoneFrame(child: child!),
      home: _firstScreen(),
      routes: {
        AppRoutes.welcome: (context) => WelcomeScreen(session: session),
        AppRoutes.choice: (context) => HouseholdChoiceScreen(session: session),
        AppRoutes.nameHousehold: (context) => NameHouseholdScreen(setup: setup),
        AppRoutes.joinHousehold: (context) => JoinHouseholdScreen(setup: setup),
        AppRoutes.householdReady: (context) =>
            HouseholdReadyScreen(session: session, setup: setup),
        AppRoutes.kitchen: (context) => _homeShell(),
        AppRoutes.itemForm: (context) => ItemFormScreen(form: itemForm),
      },
    );
  }
}
