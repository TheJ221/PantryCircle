import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app_routes.dart';
import '../../controllers/session_controller.dart';
import '../../models/freshness_rules.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/chunky_box.dart';
import '../widgets/buddy_avatar.dart';
import '../widgets/chunky_button.dart';
import '../widgets/fresh_pill.dart';
import '../widgets/label_tag.dart';
import '../widgets/pantry_logo.dart';

// 01 WELCOME: THE FIRST SCREEN, WITH "Continue with Google"
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.session});

  final SessionController session;

  // 1 - PRESS "Continue with Google"
  Future<void> _continueWithGoogle(BuildContext context) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    // 2 - SIGN IN
    final signedIn = await session.signIn();

    // 3 - SHOW WHAT WENT WRONG, IF ANYTHING
    if (!signedIn) {
      final error = session.errorMessage;
      if (error != null) {
        messenger.showSnackBar(SnackBar(content: Text(error)));
      }
      return;
    }

    // 4 - RETURNING BUDDIES GO STRAIGHT TO THEIR KITCHEN, NEW ONES TO SETUP
    final nextRoute = session.hasHousehold
        ? AppRoutes.kitchen
        : AppRoutes.choice;
    navigator.pushNamedAndRemoveUntil(nextRoute, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // LOGO
              const PantryLogo(),

              // PICTURE (SHRINKS TO FIT SMALL PHONES)
              const Expanded(
                child: FittedBox(fit: BoxFit.contain, child: _WelcomeHero()),
              ),

              // TITLE AND INTRO
              Text(
                'Your shared kitchen, finally in sync.',
                style: AppText.display,
              ),
              const SizedBox(height: 12),
              Text(
                'See what’s in the fridge, what to use first, and what to '
                'buy, together with your roommates.',
                style: AppText.bodyL.copyWith(color: AppColors.inkSecondary),
              ),
              const SizedBox(height: 28),

              // SIGN-IN BUTTON
              ListenableBuilder(
                listenable: session,
                builder: (context, child) {
                  return ChunkyButton(
                    label: 'Continue with Google',
                    style: ChunkyButtonStyle.outline,
                    fullWidth: true,
                    isBusy: session.isBusy,
                    leading: SvgPicture.asset(
                      'assets/art/google.svg',
                      height: 20,
                    ),
                    onPressed: () => _continueWithGoogle(context),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// THE PICTURE: FOOD TILES AROUND THE BUDDY ON A LAVENDER CIRCLE
// DRAWN AT FIGMA SIZE (390 x 372) AND SCALED BY THE FittedBox ABOVE
class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 390,
      height: 372,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // LAVENDER CIRCLE AND RING
          Positioned(
            left: 45,
            top: 40,
            child: Container(
              width: 300,
              height: 300,
              decoration: const BoxDecoration(
                color: AppColors.brandSoft,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: 19,
            top: 14,
            child: Container(
              width: 352,
              height: 352,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.brandSoft, width: 2),
              ),
            ),
          ),

          // FOOD TILES (LEFT, TOP, SIZE, TILT IN DEGREES, PICTURE)
          const _HeroTile(44, 70, 104, -7, 'assets/categories/dairy.svg'),
          const _HeroTile(184, 58, 72, 5, 'assets/categories/snacks.svg'),
          const _HeroTile(282, 96, 72, -4, 'assets/categories/grains.svg'),
          const _HeroTile(34, 214, 72, 6, 'assets/categories/meat.svg'),
          const _HeroTile(290, 226, 72, 9, 'assets/categories/cans.svg'),
          const _HeroTile(118, 284, 72, -5, 'assets/categories/produce.svg'),
          const _HeroTile(226, 286, 72, 4, 'assets/storage/pantry.svg'),
          const _HeroTile(150, 150, 104, 0, 'assets/buddy/happy.svg'),

          // LITTLE STICKERS
          const Positioned(
            left: 100,
            top: 50,
            child: FreshPill(freshness: Freshness.soon, label: '2 days'),
          ),
          const Positioned(
            left: 318,
            top: 214,
            child: LabelTag(kind: TagKind.low),
          ),
          const Positioned(left: 192, top: -4, child: _SyncBubble()),
        ],
      ),
    );
  }
}

// ONE WHITE TILE WITH A FOOD PICTURE, TILTED A LITTLE
class _HeroTile extends StatelessWidget {
  const _HeroTile(this.left, this.top, this.size, this.tilt, this.picture);

  final double left;
  final double top;
  final double size;
  final double tilt; // DEGREES, FIGMA STYLE (POSITIVE = COUNTER-CLOCKWISE)
  final String picture;

  @override
  Widget build(BuildContext context) {
    final isBig = size > 90;

    return Positioned(
      left: left,
      top: top,
      child: Transform.rotate(
        angle: -tilt * pi / 180,
        child: Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(isBig ? 18 : 12),
          decoration: chunkyBox(radius: isBig ? 28 : 20, floating: true),
          child: SvgPicture.asset(picture),
        ),
      ),
    );
  }
}

// THE "Bea added Milk" BUBBLE THAT SHOWS THE APP IS SHARED
class _SyncBubble extends StatelessWidget {
  const _SyncBubble();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
      decoration: chunkyBox(radius: 999, floating: true),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BuddyAvatar(name: 'Bea', colorName: 'mint'),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Bea added Milk',
                style: AppText.caption.copyWith(
                  color: AppColors.inkPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text('just now · Fridge', style: AppText.caption),
            ],
          ),
        ],
      ),
    );
  }
}
