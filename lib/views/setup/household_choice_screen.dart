import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app_routes.dart';
import '../../controllers/session_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/chunky_box.dart';
import '../widgets/buddy_avatar.dart';
import 'setup_page.dart';

// 02 HOUSEHOLD CHOICE: START A HOUSEHOLD, OR JOIN ONE WITH A CODE
class HouseholdChoiceScreen extends StatelessWidget {
  const HouseholdChoiceScreen({super.key, required this.session});

  final SessionController session;

  // "Not you?" SIGNS OUT AND GOES BACK TO WELCOME
  Future<void> _signOut(BuildContext context) async {
    final navigator = Navigator.of(context);
    await session.signOut();
    navigator.pushNamedAndRemoveUntil(AppRoutes.welcome, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return SetupPage(
      step: 1,
      showBackButton: false,
      title: 'Who do you share food with?',
      subtitle:
          'Set up a household for your place, or join the one a roommate '
          'already made.',
      header: _SignedInChip(
        firstName: session.firstName,
        onNotYou: () => _signOut(context),
      ),
      content: [
        _OptionCard(
          title: 'Start a household',
          subtitle: 'Get a code to invite your roommates.',
          picture: 'assets/art/house.svg',
          color: AppColors.brandSoft,
          onTap: () {
            Navigator.of(context).pushNamed(AppRoutes.nameHousehold);
          },
        ),
        const SizedBox(height: 18),
        _OptionCard(
          title: 'Join with a code',
          subtitle: 'Got a code from a roommate?',
          picture: 'assets/art/ticket.svg',
          color: AppColors.fridgeSoft,
          onTap: () {
            Navigator.of(context).pushNamed(AppRoutes.joinHousehold);
          },
        ),
      ],
    );
  }
}

// "Signed in as Jim  Not you?"
class _SignedInChip extends StatelessWidget {
  const _SignedInChip({required this.firstName, required this.onNotYou});

  final String firstName;
  final VoidCallback onNotYou;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
      decoration: chunkyBox(radius: 999),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BuddyAvatar(name: firstName, colorName: 'peach'),
          const SizedBox(width: 10),
          Text(
            'Signed in as $firstName',
            style: AppText.caption.copyWith(color: AppColors.inkPrimary),
          ),
          TextButton(
            onPressed: onNotYou,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(
              'Not you?',
              style: AppText.caption.copyWith(
                color: AppColors.brandPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// A BIG STICKER CARD: PICTURE, TITLE, SUBTITLE AND A ROUND ARROW
class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.title,
    required this.subtitle,
    required this.picture,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String picture;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // 1 - SMALL PHONES (UNDER 380 DP WIDE) GET A SMALLER PICTURE AND ARROW,
    //     SO BOTH CARDS FIT ON THE SCREEN
    final isSmallPhone = MediaQuery.sizeOf(context).width < 380;
    final pictureSize = isSmallPhone ? 60.0 : 76.0;
    final arrowSize = isSmallPhone ? 36.0 : 40.0;
    final gap = isSmallPhone ? 12.0 : 14.0;

    // 2 - THE CARD
    return Container(
      decoration: chunkyBox(color: color, radius: 26, floating: true),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
            child: Row(
              children: [
                // PICTURE TILE
                Container(
                  width: pictureSize,
                  height: pictureSize,
                  padding: EdgeInsets.all(isSmallPhone ? 8 : 10),
                  decoration: chunkyBox(radius: isSmallPhone ? 18 : 22),
                  child: SvgPicture.asset(picture),
                ),
                SizedBox(width: gap),

                // TITLE (SHRINKS A LITTLE RATHER THAN WRAP) AND SUBTITLE
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(title, style: AppText.titleM),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppText.bodyM.copyWith(
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: gap),

                // ROUND ARROW
                Container(
                  width: arrowSize,
                  height: arrowSize,
                  decoration: const BoxDecoration(
                    color: AppColors.inkPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 22,
                    color: AppColors.surface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
