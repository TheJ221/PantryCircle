import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../models/freshness_rules.dart';
import '../../models/pantry_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'fresh_pill.dart';
import 'label_tag.dart';

// ONE ITEM IN A LIST: PICTURE, NAME, "3 left", TAG AND FRESHNESS
// SHOPPING AND USE SOON CHANGE THE SMALL LINE AND THE RIGHT SIDE
class ItemRow extends StatelessWidget {
  const ItemRow({
    super.key,
    required this.item,
    this.onPressed,
    this.detail,
    this.trailing,
    this.personalLabel,
    this.tagBesideName = false,
    this.onTakeOne,
  });

  final PantryItem item;
  final VoidCallback? onPressed; // NULL = NOT TAPPABLE
  final String? detail; // "1 left · Bea" IN PLACE OF "1 left"
  final Widget? trailing; // IN PLACE OF THE FRESHNESS PILL
  final String? personalLabel;
  final bool tagBesideName; // SHOPPING SHOWS "Milk LOW" ON ONE LINE
  final VoidCallback? onTakeOne;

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

    // 2 - THE TAG, AND THE SMALL LINE UNDER THE NAME
    Widget? tagWidget;
    if (tag != null) {
      tagWidget = LabelTag(kind: tag);
    }
    final detailText = Text(
      detail ?? '${item.quantity} left',
      style: AppText.caption,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final ownerLabel = personalLabel;

    // 3 - THE ROW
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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // BIG SYSTEM TEXT LEAVES NO ROOM FOR "Yogurt OUT" ON ONE
                  // LINE, SO THE TAG GOES ON ITS OWN LINE UNDER THE DETAIL
                  // (ANDROID GROWS BIG TEXT LESS THAN SMALL TEXT, SO MEASURE
                  //  HOW MUCH 14 PX BODY TEXT GROWS)
                  final textGrowth =
                      MediaQuery.textScalerOf(context).scale(14) / 14;
                  final roomNeeded = 100 * textGrowth;
                  final tagOnNameLine =
                      tagBesideName && constraints.maxWidth >= roomNeeded;
                  final tagOnOwnLine = tagBesideName && !tagOnNameLine;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              item.name,
                              style: AppText.bodyStrong,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (tagWidget != null && tagOnNameLine) ...[
                            const SizedBox(width: 8),
                            tagWidget,
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(child: detailText),
                          if (tagWidget != null && !tagBesideName) ...[
                            const SizedBox(width: 8),
                            tagWidget,
                          ],
                        ],
                      ),
                      if (tagWidget != null && tagOnOwnLine) ...[
                        const SizedBox(height: 4),
                        tagWidget,
                      ],
                      if (ownerLabel != null) ...[
                        const SizedBox(height: 4),
                        LabelTag.personal(ownerLabel),
                      ],
                    ],
                  );
                },
              ),
            ),
            const SizedBox(width: 8),

            // 4 - TAKE ONE, ONLY WHEN THIS ROW ALLOWS IT
            if (onTakeOne != null && item.quantity > 0) ...[
              Semantics(
                button: true,
                label: 'Take one ${item.name}',
                child: Tooltip(
                  message: 'Take one ${item.name}',
                  child: Material(
                    color: AppColors.surface,
                    shape: const CircleBorder(
                      side: BorderSide(color: AppColors.inkPrimary, width: 2),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onTakeOne,
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Center(
                          child: Text('−1', style: AppText.label),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],

            // FRESHNESS (OR A BUTTON, OR AN ARROW)
            trailing ??
                FreshPill(
                  freshness: item.freshness,
                  label: FreshnessRules.pillText(
                    item.expiryDate,
                    DateTime.now(),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
