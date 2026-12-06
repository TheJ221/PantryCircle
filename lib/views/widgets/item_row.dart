import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../models/freshness_rules.dart';
import '../../models/pantry_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'fresh_pill.dart';
import 'label_tag.dart';

// ONE ITEM IN THE KITCHEN LIST: PICTURE, NAME, "3 left", TAG AND FRESHNESS
class ItemRow extends StatelessWidget {
  const ItemRow({super.key, required this.item, this.onPressed});

  final PantryItem item;
  final VoidCallback? onPressed; // NULL = NOT TAPPABLE

  @override
  Widget build(BuildContext context) {
    // 1 - ONE SMALL TAG: OUT BEATS LOW, LOW BEATS OPENED
    TagKind? tag;
    if (item.opened) {
      tag = TagKind.opened;
    }
    if (item.isLow) {
      tag = TagKind.low;
    }
    if (item.isOut) {
      tag = TagKind.out;
    }

    // 2 - THE ROW
    return InkWell(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          children: [
            // CATEGORY PICTURE
            Container(
              width: 52,
              height: 52,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.sunken,
                borderRadius: BorderRadius.circular(14),
              ),
              child: SvgPicture.asset(item.category.picture),
            ),
            const SizedBox(width: 14),

            // NAME, AMOUNT AND TAG
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: AppText.bodyStrong,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text('${item.quantity} left', style: AppText.caption),
                      if (tag != null) ...[
                        const SizedBox(width: 8),
                        LabelTag(kind: tag),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // FRESHNESS
            FreshPill(
              freshness: item.freshness,
              label: FreshnessRules.pillText(item.expiryDate, DateTime.now()),
            ),
          ],
        ),
      ),
    );
  }
}
