import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app.dart';
import 'controllers/households_controller.dart';
import 'controllers/item_form_controller.dart';
import 'controllers/kitchen_controller.dart';
import 'controllers/notifications_controller.dart';
import 'controllers/session_controller.dart';
import 'controllers/setup_controller.dart';
import 'controllers/shopping_controller.dart';
import 'firebase_options.dart';
import 'models/auth_service.dart';
import 'models/pantry_database.dart';

Future<void> main() async {
  // PREPARE FLUTTER AND USE BUNDLED FONTS
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  // CONNECT TO FIREBASE
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // CREATE THE DATA SOURCES
  final authService = AuthService();
  final pantryDatabase = PantryDatabase();
  await authService.initialize();

  // GIVE DATA SOURCES TO CONTROLLERS
  final sessionController = SessionController(authService, pantryDatabase);
  final setupController = SetupController(pantryDatabase, sessionController);
  final kitchenController = KitchenController(
    pantryDatabase,
    sessionController,
  );
  final shoppingController = ShoppingController(kitchenController);
  final householdsController = HouseholdsController(
    pantryDatabase,
    sessionController,
  );
  final notificationsController = NotificationsController(kitchenController);
  final itemFormController = ItemFormController(
    pantryDatabase,
    sessionController,
    kitchenController,
  );

  // FIND OUT WHO IS SIGNED IN, SO RETURNING BUDDIES SKIP SETUP
  await sessionController.start();

  // GIVE CONTROLLERS TO APP
  final pantryApp = PantryCircleApp(
    session: sessionController,
    setup: setupController,
    kitchen: kitchenController,
    shopping: shoppingController,
    households: householdsController,
    notifications: notificationsController,
    itemForm: itemFormController,
  );

  // START APP
  runApp(pantryApp);
}
