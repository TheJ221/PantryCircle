import 'package:flutter/material.dart';

import 'views/theme/app_theme.dart';
import 'views/theme_check_screen.dart';

// THE APP: ONE THEME AND THE FIRST SCREEN
class PantryCircleApp extends StatelessWidget {
  const PantryCircleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PantryCircle',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: const ThemeCheckScreen(),
    );
  }
}
