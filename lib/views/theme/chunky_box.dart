import 'package:flutter/material.dart';

import 'app_colors.dart';

// THE LOOK OF EVERY CARD, CHIP AND BUTTON
// 2 PX INK OUTLINE, ROUND CORNERS, AND A HARD SHADOW ONLY WHEN IT FLOATS
BoxDecoration chunkyBox({
  Color color = AppColors.surface,
  double radius = 20,
  bool floating = false,
}) {
  // 1 - OUTLINE AND CORNERS
  final outline = Border.all(color: AppColors.inkPrimary, width: 2);
  final corners = BorderRadius.circular(radius);

  // 2 - HARD SHADOW (NO BLUR) FOR FLOATING THINGS
  final shadows = <BoxShadow>[];
  if (floating) {
    shadows.add(
      const BoxShadow(
        color: AppColors.inkPrimary,
        offset: Offset(0, 4),
        blurRadius: 0,
      ),
    );
  }

  // 3 - PUT IT TOGETHER
  return BoxDecoration(
    color: color,
    border: outline,
    borderRadius: corners,
    boxShadow: shadows,
  );
}
