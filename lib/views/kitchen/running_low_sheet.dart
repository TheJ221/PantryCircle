import 'package:flutter/material.dart';

import '../../models/pantry_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/chunky_button.dart';
import '../widgets/number_stepper.dart';

// 10 RUNNING LOW: OPENS ON TOP OF THE ITEM SHEET
// RETURNS THE NEW AMOUNT, OR NULL WHEN "‹ Milk" GOES BACK
Future<int?> showRunningLowSheet(
  BuildContext context, {
  required PantryItem item,
  required List<String> otherBuddyNames,
}) {
  return showModalBottomSheet<int>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true, // A TALL SHEET STOPS BELOW THE STATUS BAR
    builder: (sheetContext) {
      return RunningLowSheet(item: item, otherBuddyNames: otherBuddyNames);
    },
  );
}

class RunningLowSheet extends StatefulWidget {
  const RunningLowSheet({
    super.key,
    required this.item,
    required this.otherBuddyNames,
  });

  final PantryItem item;
  final List<String> otherBuddyNames;

  @override
  State<RunningLowSheet> createState() => _RunningLowSheetState();
}

class _RunningLowSheetState extends State<RunningLowSheet> {
  late String _amountText;

  @override
  void initState() {
    super.initState();
    // START AT THE RESTOCK ALERT, SO IT COUNTS AS LOW (BUT NEVER ABOVE WHAT IS LEFT)
    final item = widget.item;
    var start = item.restockAt;
    if (item.quantity < start) {
      start = item.quantity;
    }
    _amountText = '$start';
  }

  // "Bea and Carlo will see it too." OR "Your buddies will see it too."
  String get _whoSeesIt {
    final names = widget.otherBuddyNames;
    if (names.isEmpty) {
      return 'It stays there until you restock.';
    }
    if (names.length == 1) {
      return '${names.first} will see it too.';
    }
    final allButLast = names.sublist(0, names.length - 1).join(', ');
    return '$allButLast and ${names.last} will see it too.';
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final amount = int.tryParse(_amountText);
    final willBeLow = amount != null && amount <= item.restockAt;

    // "Now 1 left · Low"
    var nowText = 'Now – left';
    if (amount != null) {
      nowText = willBeLow ? 'Now $amount left · Low' : 'Now $amount left';
    }

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          0,
          22,
          12 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1 - "‹ Milk" GOES BACK TO THE ITEM SHEET
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.brandPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                icon: const Icon(Icons.chevron_left_rounded, size: 22),
                label: Text(
                  item.name,
                  style: AppText.label.copyWith(color: AppColors.brandPrimary),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // 2 - THE QUESTION AND THE NUMBER
            Text('How many are left?', style: AppText.titleL),
            const SizedBox(height: 18),
            NumberStepper(
              label: 'How many are left',
              large: true,
              value: _amountText,
              hasError: amount == null,
              onChanged: (text) => setState(() => _amountText = text),
            ),
            const SizedBox(height: 16),

            // 3 - WAS → NOW
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ChangeChip(
                  text: 'Was ${item.quantity} left',
                  color: AppColors.sunken,
                  textColor: AppColors.inkSecondary,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: AppColors.inkTertiary,
                  ),
                ),
                Flexible(
                  child: _ChangeChip(
                    text: nowText,
                    color: willBeLow
                        ? AppColors.freshSoonSoft
                        : AppColors.sunken,
                    textColor: willBeLow
                        ? AppColors.freshSoonInk
                        : AppColors.inkSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 4 - SAY WHAT WILL HAPPEN BEFORE SAVING
            if (willBeLow)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.brandSoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.inkPrimary, width: 2),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shopping_cart_outlined,
                        size: 20,
                        color: AppColors.brandInk,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item.name} will be added to Shopping',
                            style: AppText.label.copyWith(
                              color: AppColors.brandInk,
                            ),
                          ),
                          Text(
                            _whoSeesIt,
                            style: AppText.caption.copyWith(
                              color: AppColors.brandInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              Text(
                'Still above the restock alert at ${item.restockAt} left.',
                textAlign: TextAlign.center,
                style: AppText.caption,
              ),
            const SizedBox(height: 20),

            // 5 - SAVE SENDS THE NUMBER BACK TO THE ITEM SHEET
            ChunkyButton(
              label: 'Save',
              fullWidth: true,
              onPressed: amount == null
                  ? null
                  : () => Navigator.of(context).pop(amount),
            ),
          ],
        ),
      ),
    );
  }
}

// "Was 3 left" / "Now 1 left · Low"
class _ChangeChip extends StatelessWidget {
  const _ChangeChip({
    required this.text,
    required this.color,
    required this.textColor,
  });

  final String text;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: AppText.caption.copyWith(color: textColor),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
