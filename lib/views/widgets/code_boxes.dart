import 'package:flutter/material.dart';

import '../../models/invite_code.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// HOW THE CODE BOXES LOOK: NORMAL, RED (NOT FOUND) OR GREEN (FOUND)
enum CodeBoxesLook { normal, error, success }

// SIX BOXES SHOWING AN INVITE CODE, ONE CHARACTER EACH
class CodeBoxes extends StatelessWidget {
  const CodeBoxes({
    super.key,
    required this.code,
    this.look = CodeBoxesLook.normal,
    this.activeBox,
  });

  final String code;
  final CodeBoxesLook look;
  final int? activeBox; // THE BOX WITH A BLUE OUTLINE WHILE TYPING

  @override
  Widget build(BuildContext context) {
    // 1 - PICK THE COLORS FOR THIS LOOK
    var fillColor = AppColors.surface;
    var outlineColor = AppColors.inkPrimary;
    var textColor = AppColors.inkPrimary;
    if (look == CodeBoxesLook.error) {
      fillColor = AppColors.freshUrgentSoft;
      outlineColor = AppColors.freshUrgent;
      textColor = AppColors.freshUrgentInk;
    }
    if (look == CodeBoxesLook.success) {
      fillColor = AppColors.freshOkSoft;
      outlineColor = AppColors.freshOk;
      textColor = AppColors.freshOkInk;
    }

    // 2 - BUILD ONE BOX PER CHARACTER
    final boxes = <Widget>[];
    for (var index = 0; index < InviteCode.length; index++) {
      if (index > 0) {
        boxes.add(const SizedBox(width: 8));
      }
      final character = index < code.length ? code[index] : '';
      final isActive = index == activeBox;

      boxes.add(
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 60,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isActive ? AppColors.brandPrimary : outlineColor,
                width: isActive ? 2.5 : 2,
              ),
            ),
            child: Text(
              character,
              style: AppText.titleL.copyWith(color: textColor),
            ),
          ),
        ),
      );
    }

    return Row(children: boxes);
  }
}
