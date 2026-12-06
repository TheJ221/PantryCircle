import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// THE ONE BUTTON THAT OPENS THE CALENDAR (ADD ITEM, EDIT ITEM AND RESTOCK)
class ExpiryButton extends StatelessWidget {
  const ExpiryButton({super.key, required this.date, required this.onPressed});

  final DateTime? date; // NULL = NO EXPIRY DATE
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // 1 - WHAT THE BUTTON SAYS: THE DATE, OR "No expiry date" WITH A HINT
    final chosen = date;
    final noDate = chosen == null;
    var text = 'No expiry date';
    String? hint = 'Tap to add one';
    if (chosen != null) {
      text = DateFormat('EEE, MMM d, y').format(chosen);
      hint = null;
    }

    // 2 - THE BUTTON
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.inkPrimary, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.brandSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  noDate
                      ? Icons.all_inclusive_rounded
                      : Icons.calendar_today_rounded,
                  size: 18,
                  color: AppColors.brandPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(text, style: AppText.bodyStrong),
                    if (hint != null) Text(hint, style: AppText.caption),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.inkTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
