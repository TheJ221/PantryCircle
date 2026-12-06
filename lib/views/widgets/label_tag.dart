import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// THE SMALL CAPITAL-LETTER TAGS FROM FIGMA
enum TagKind { opened, low, out, fridge, pantry }

// A SMALL TAG SUCH AS "LOW" OR "OPENED"
class LabelTag extends StatelessWidget {
  const LabelTag({super.key, required this.kind});

  final TagKind kind;

  @override
  Widget build(BuildContext context) {
    // 1 - PICK THE COLORS FOR THIS KIND
    Color background;
    Color textColor;
    switch (kind) {
      case TagKind.opened:
        background = AppColors.sunken;
        textColor = AppColors.inkSecondary;
      case TagKind.low:
        background = AppColors.freshSoonSoft;
        textColor = AppColors.freshSoonInk;
      case TagKind.out:
        background = AppColors.freshUrgentSoft;
        textColor = AppColors.freshUrgentInk;
      case TagKind.fridge:
        background = AppColors.fridgeSoft;
        textColor = AppColors.fridgeInk;
      case TagKind.pantry:
        background = AppColors.pantrySoft;
        textColor = AppColors.pantryInk;
    }

    // 2 - THE KIND'S NAME IN CAPITALS
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      // widthFactor 1 KEEPS THE TAG AS NARROW AS ITS WORD
      child: Center(
        widthFactor: 1,
        child: Text(
          kind.name.toUpperCase(),
          style: AppText.micro.copyWith(color: textColor),
        ),
      ),
    );
  }
}
