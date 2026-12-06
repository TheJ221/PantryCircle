import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// THE FRIDGE BUDDY'S 4 MOODS AND THEIR PICTURES
enum BuddyMood {
  happy('assets/buddy/happy.svg'),
  excited('assets/buddy/excited.svg'),
  worried('assets/buddy/worried.svg'),
  sleepy('assets/buddy/sleepy.svg');

  const BuddyMood(this.picture);

  final String picture;
}

// THE BUDDY TALKING IN A SPEECH BUBBLE AT THE TOP OF THE MAIN SCREENS
class BuddyBubble extends StatelessWidget {
  const BuddyBubble({
    super.key,
    required this.mood,
    required this.message,
    this.subMessage,
    this.actionLabel,
    this.onAction,
  });

  final BuddyMood mood;
  final String message;
  final String? subMessage; // THE QUIETER SECOND LINE
  final String?
  actionLabel; // A BLUE LINK UNDER IT, FOR EXAMPLE "Try again now"
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // THE BUDDY
        SvgPicture.asset(mood.picture, height: 68),
        const SizedBox(width: 6),

        // THE SPEECH BUBBLE (SMALL CORNER POINTS AT THE BUDDY)
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.inkPrimary, width: 2),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                bottomLeft: Radius.circular(6),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: AppText.titleS),
                if (subMessage != null) ...[
                  const SizedBox(height: 2),
                  Text(subMessage!, style: AppText.caption),
                ],
                if (actionLabel != null)
                  InkWell(
                    onTap: onAction,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        actionLabel!,
                        style: AppText.label.copyWith(
                          color: AppColors.brandPrimary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
