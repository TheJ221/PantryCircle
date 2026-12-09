import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// THE SMALL CAPITAL-LETTER TAGS FROM FIGMA
enum TagKind { opened, low, out, fridge, pantry, personal }

// A SMALL TAG SUCH AS "LOW" OR "OPENED"
class LabelTag extends StatelessWidget {
  const LabelTag({super.key, required this.kind}) : _label = null;
  const LabelTag.personal(String label, {super.key})
    : kind = TagKind.personal,
      _label = label;

  final TagKind kind;
  final String? _label;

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
      case TagKind.personal:
        background = AppColors.brandSoft;
        textColor = AppColors.brandInk;
    }

    // Keep status tags compact and allow a buddy's name to wrap.
    return Container(
      constraints: _label == null
          ? const BoxConstraints.tightFor(height: 20)
          : const BoxConstraints(minHeight: 20),
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          _label ?? kind.name.toUpperCase(),
          style: AppText.micro.copyWith(color: textColor),
        ),
      ),
    );
  }
}
