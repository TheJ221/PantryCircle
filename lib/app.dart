import 'package:flutter/material.dart';

import 'app_routes.dart';
import 'controllers/session_controller.dart';
import 'controllers/setup_controller.dart';
import 'views/kitchen/kitchen_screen.dart';
import 'views/setup/household_choice_screen.dart';
import 'views/setup/household_ready_screen.dart';
import 'views/setup/join_household_screen.dart';
import 'views/setup/name_household_screen.dart';
import 'views/setup/welcome_screen.dart';
import 'views/theme/app_theme.dart';

// THE APP: ONE THEME, EVERY SCREEN BY NAME, AND WHERE IT OPENS
class PantryCircleApp extends StatelessWidget {
  const PantryCircleApp({
    super.key,
    required this.session,
    required this.setup,
  });

  final SessionController session;
  final SetupController setup;

  // SIGNED OUT -> WELCOME, NO HOUSEHOLD YET -> SETUP, OTHERWISE -> KITCHEN
  Widget _firstScreen() {
    if (!session.isSignedIn) {
      return WelcomeScreen(session: session);
    }
    if (!session.hasHousehold) {
      return HouseholdChoiceScreen(session: session);
    }
    return KitchenScreen(session: session);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PantryCircle',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: _firstScreen(),
      routes: {
        AppRoutes.welcome: (context) => WelcomeScreen(session: session),
        AppRoutes.choice: (context) => HouseholdChoiceScreen(session: session),
        AppRoutes.nameHousehold: (context) => NameHouseholdScreen(setup: setup),
        AppRoutes.joinHousehold: (context) => JoinHouseholdScreen(setup: setup),
        AppRoutes.householdReady: (context) =>
            HouseholdReadyScreen(session: session),
        AppRoutes.kitchen: (context) => KitchenScreen(session: session),
      },
    );
  }
}
