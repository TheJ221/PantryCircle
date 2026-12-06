import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../models/storage_place.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// FRIDGE OR PANTRY: TWO BIG CARDS, ONE IS ALWAYS SELECTED
class StoragePicker extends StatelessWidget {
  const StoragePicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final StoragePlace selected;
  final ValueChanged<StoragePlace> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final place in StoragePlace.values) ...[
          if (place != StoragePlace.values.first) const SizedBox(width: 10),
          Expanded(
            child: _StorageCard(
              place: place,
              isSelected: place == selected,
              onPressed: () => onChanged(place),
            ),
          ),
        ],
      ],
    );
  }
}

class _StorageCard extends StatelessWidget {
  const _StorageCard({
    required this.place,
    required this.isSelected,
    required this.onPressed,
  });

  final StoragePlace place;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // 1 - A BLUE TICK WHEN SELECTED, AN EMPTY RING WHEN NOT
    Widget mark = Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.inkPrimary, width: 2),
      ),
    );
    if (isSelected) {
      mark = Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: AppColors.brandPrimary,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 15,
          color: AppColors.surface,
        ),
      );
    }

    // 2 - THE CARD
    return Semantics(
      button: true,
      selected: isSelected,
      label: place.label,
      excludeSemantics: true,
      child: Material(
        color: isSelected ? AppColors.brandSoft : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isSelected ? AppColors.brandPrimary : AppColors.inkPrimary,
            width: isSelected ? 2.5 : 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                SvgPicture.asset(place.picture, width: 40, height: 40),
                const SizedBox(width: 8),
                // WITH BIG SYSTEM TEXT, "Pantry" SHRINKS A LITTLE TO FIT
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        place.label,
                        maxLines: 1,
                        style: AppText.bodyStrong.copyWith(
                          color: isSelected
                              ? AppColors.brandInk
                              : AppColors.inkPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                mark,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
