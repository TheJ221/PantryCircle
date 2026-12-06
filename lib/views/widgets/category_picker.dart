import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../models/category.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// THE 4 × 2 GRID OF CATEGORY TILES ON THE ADD ITEM FORM
class CategoryPicker extends StatelessWidget {
  const CategoryPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.hasError = false,
  });

  final ItemCategory? selected;
  final ValueChanged<ItemCategory> onChanged;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    // 2 ROWS OF 4 TILES THAT SHARE THE WIDTH
    final categories = ItemCategory.values;
    final rows = <Widget>[];
    for (var start = 0; start < categories.length; start = start + 4) {
      final tiles = <Widget>[];
      for (var index = start; index < start + 4; index++) {
        if (index > start) {
          tiles.add(const SizedBox(width: 8));
        }
        final category = categories[index];
        tiles.add(
          Expanded(
            child: _CategoryTile(
              category: category,
              isSelected: category == selected,
              hasError: hasError,
              onPressed: () => onChanged(category),
            ),
          ),
        );
      }
      if (start > 0) {
        rows.add(const SizedBox(height: 8));
      }
      rows.add(Row(children: tiles));
    }
    return Column(children: rows);
  }
}

// ONE TILE: PICTURE AND LABEL, LAVENDER WITH A TICK WHEN SELECTED
class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.isSelected,
    required this.hasError,
    required this.onPressed,
  });

  final ItemCategory category;
  final bool isSelected;
  final bool hasError;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // 1 - OUTLINE: BLUE WHEN SELECTED, RED WHEN NOTHING IS PICKED YET
    var outline = const BorderSide(color: AppColors.inkPrimary, width: 2);
    if (hasError) {
      outline = const BorderSide(color: AppColors.freshUrgent, width: 2);
    }
    if (isSelected) {
      outline = const BorderSide(color: AppColors.brandPrimary, width: 2.5);
    }

    // 2 - THE TILE, WITH A TICK BADGE IN THE CORNER WHEN SELECTED
    return Semantics(
      button: true,
      selected: isSelected,
      label: category.label,
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: double.infinity, // FILL ITS QUARTER OF THE ROW
            height: 78,
            decoration: ShapeDecoration(
              color: isSelected ? AppColors.brandSoft : AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: outline,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
                  child: Column(
                    children: [
                      Expanded(child: SvgPicture.asset(category.picture)),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          category.label,
                          style: AppText.caption.copyWith(
                            color: isSelected
                                ? AppColors.brandInk
                                : AppColors.inkSecondary,
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (isSelected)
            Positioned(
              top: -6,
              right: -6,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 14,
                  color: AppColors.surface,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
