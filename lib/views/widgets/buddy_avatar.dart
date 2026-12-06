import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// A ROUND AVATAR WITH THE BUDDY'S FIRST LETTER
class BuddyAvatar extends StatelessWidget {
  const BuddyAvatar({
    super.key,
    required this.name,
    required this.colorName,
    this.size = 28,
  });

  final String name;
  final String colorName; // "peach", "mint" OR "periwinkle" (SEE Member)
  final double size;

  Color get _color {
    switch (colorName) {
      case 'mint':
        return AppColors.avatarMint;
      case 'periwinkle':
        return AppColors.avatarPeriwinkle;
      default:
        return AppColors.avatarPeach;
    }
  }

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.inkPrimary, width: 2),
      ),
      child: Text(
        initial,
        style: AppText.micro.copyWith(
          color: AppColors.inkPrimary,
          fontSize: size * 0.42,
          height: 1,
        ),
      ),
    );
  }
}
