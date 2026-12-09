import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// THE TOP OF KITCHEN, SHOPPING AND HOUSEHOLD:
// "Unit 3B ▾" OPENS "Your households", "?" BRINGS BACK QUICK TIPS ON KITCHEN,
// AND THE BELL OPENS NOTIFICATIONS
class PantryHeader extends StatelessWidget {
  const PantryHeader({
    super.key,
    required this.householdName,
    required this.hasUnseen,
    required this.onSwitchHousehold,
    required this.onNotifications,
    this.onHelp,
  });

  final String householdName;
  final bool hasUnseen; // SHOWS THE RED DOT ON THE BELL
  final VoidCallback onSwitchHousehold;
  final VoidCallback onNotifications;
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // 1 - THE HOUSEHOLD NAME WITH A SMALL ARROW (UP TO THE BELL)
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Semantics(
              button: true,
              label: '$householdName. Switch household',
              excludeSemantics: true,
              child: InkWell(
                onTap: onSwitchHousehold,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          householdName,
                          style: AppText.titleS,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.inkPrimary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // 2 - QUICK TIPS BUTTON (KITCHEN ONLY), JUST LEFT OF THE BELL
        if (onHelp != null) ...[
          Tooltip(
            message: 'Quick tips',
            child: _HeaderCircleButton(
              icon: Icons.help_outline_rounded,
              onPressed: onHelp!,
            ),
          ),
          const SizedBox(width: 8),
        ],

        // 3 - THE BELL, WITH A RED DOT WHEN SOMETHING IS NEW
        Tooltip(
          message: 'Notifications',
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _HeaderCircleButton(
                icon: Icons.notifications_none_rounded,
                onPressed: onNotifications,
              ),
              // THE RED DOT POPS IN AND SHRINKS AWAY
              Positioned(
                top: -1,
                right: -1,
                child: AnimatedScale(
                  scale: hasUnseen ? 1 : 0,
                  duration: const Duration(milliseconds: 250),
                  curve: hasUnseen ? Curves.easeOutBack : Curves.easeIn,
                  child: Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      color: AppColors.freshUrgent,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.canvas, width: 2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// A 44 PX ROUND BUTTON IN THE HEADER
class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(
        side: BorderSide(color: AppColors.inkPrimary, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: AppColors.inkPrimary),
        ),
      ),
    );
  }
}
