import 'package:flutter/material.dart';

import '../../models/freshness_rules.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// THE ROUND FRESHNESS TAG, FOR EXAMPLE "● 2 days" IN AMBER
// GREEN, AMBER AND RED ONLY EVER MEAN FRESHNESS
class FreshPill extends StatelessWidget {
  const FreshPill({super.key, required this.freshness, required this.label});

  final Freshness freshness;
  final String label;

  @override
  Widget build(BuildContext context) {
    // 1 - PICK THE COLORS FOR THIS FRESHNESS
    Color softColor;
    Color dotColor;
    Color textColor;
    switch (freshness) {
      case Freshness.fresh:
        softColor = AppColors.freshOkSoft;
        dotColor = AppColors.freshOk;
        textColor = AppColors.freshOkInk;
      case Freshness.soon:
        softColor = AppColors.freshSoonSoft;
        dotColor = AppColors.freshSoon;
        textColor = AppColors.freshSoonInk;
      case Freshness.urgent:
        softColor = AppColors.freshUrgentSoft;
        dotColor = AppColors.freshUrgent;
        textColor = AppColors.freshUrgentInk;
      case Freshness.noDate:
        softColor = AppColors.sunken;
        dotColor = AppColors.inkTertiary;
        textColor = AppColors.inkSecondary;
    }

    // 2 - A DOT AND THE LABEL IN A PILL
    return Container(
      height: 26,
      padding: const EdgeInsets.only(left: 9, right: 10),
      decoration: BoxDecoration(
        color: softColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label, style: AppText.caption.copyWith(color: textColor)),
        ],
      ),
    );
  }
}
