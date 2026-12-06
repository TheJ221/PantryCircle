import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'theme/app_colors.dart';
import 'theme/app_text.dart';
import 'theme/chunky_box.dart';

// TEMPORARY M0 SCREEN: CHECKS THE FONTS, COLORS, CARD LOOK AND FIGMA ART
// M1 REPLACES IT WITH THE WELCOME SCREEN
class ThemeCheckScreen extends StatelessWidget {
  const ThemeCheckScreen({super.key});

  // EVERY SVG FROM FIGMA
  static const List<String> artPaths = [
    'assets/buddy/happy.svg',
    'assets/buddy/excited.svg',
    'assets/buddy/worried.svg',
    'assets/buddy/sleepy.svg',
    'assets/categories/dairy.svg',
    'assets/categories/produce.svg',
    'assets/categories/meat.svg',
    'assets/categories/grains.svg',
    'assets/categories/cans.svg',
    'assets/categories/drinks.svg',
    'assets/categories/snacks.svg',
    'assets/categories/other.svg',
    'assets/storage/fridge.svg',
    'assets/storage/pantry.svg',
    'assets/storage/fridge_small.svg',
    'assets/storage/pantry_small.svg',
    'assets/nav/kitchen.svg',
    'assets/nav/shopping.svg',
    'assets/nav/household.svg',
    'assets/art/house.svg',
    'assets/art/ticket.svg',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // TITLE IN BALOO 2
            Text('Kitchen', style: AppText.display),
            Text('Unit 3B', style: AppText.caption),
            const SizedBox(height: 16),

            // FLOATING CHUNKY CARD WITH THE HAPPY BUDDY
            Container(
              padding: const EdgeInsets.all(16),
              decoration: chunkyBox(floating: true),
              child: Row(
                children: [
                  SvgPicture.asset('assets/buddy/happy.svg', height: 72),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Hi! Your kitchen is ready.',
                      style: AppText.bodyStrong,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // FLAT CHUNKY CARD WITH THE NUMBER AND BODY STYLES
            Container(
              padding: const EdgeInsets.all(16),
              decoration: chunkyBox(color: AppColors.freshSoonSoft),
              child: Row(
                children: [
                  Text('3', style: AppText.numberXL),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('items to use soon', style: AppText.bodyL),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ALL THE FIGMA ART
            Text('All the art', style: AppText.titleM),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final path in artPaths) SvgPicture.asset(path, height: 44),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
