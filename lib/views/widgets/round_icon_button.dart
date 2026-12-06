import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

// A 44 PX ROUND WHITE BUTTON WITH ONE ICON, FOR EXAMPLE THE BACK BUTTON
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip; // READ OUT BY SCREEN READERS

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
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
            child: Icon(icon, size: 24, color: AppColors.inkPrimary),
          ),
        ),
      ),
    );
  }
}
