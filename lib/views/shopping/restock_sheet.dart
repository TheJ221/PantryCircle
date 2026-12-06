import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../models/freshness_rules.dart';
import '../../models/pantry_item.dart';
import '../add_item/expiry_calendar_sheet.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/chunky_button.dart';
import '../widgets/expiry_button.dart';
import '../widgets/number_stepper.dart';

// WHAT THE RESTOCK SHEET SENDS BACK
class RestockChoice {
  const RestockChoice({required this.quantity, required this.expiryDate});

  final int quantity;
  final DateTime? expiryDate; // NULL = NO EXPIRY DATE
}

// 20 RESTOCK: OPENS FROM THE "Restock" BUTTON ON SHOPPING
// RETURNS NULL WHEN THE SHEET IS CLOSED WITHOUT SAVING
Future<RestockChoice?> showRestockSheet(
  BuildContext context, {
  required PantryItem item,
}) {
  return showModalBottomSheet<RestockChoice>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true, // A TALL SHEET STOPS BELOW THE STATUS BAR
    builder: (sheetContext) => RestockSheet(item: item),
  );
}

class RestockSheet extends StatefulWidget {
  const RestockSheet({super.key, required this.item});

  final PantryItem item;

  @override
  State<RestockSheet> createState() => _RestockSheetState();
}

class _RestockSheetState extends State<RestockSheet> {
  late String _amountText;
  DateTime? _expiryDate;

  @override
  void initState() {
    super.initState();
    final item = widget.item;

    // 1 - START ONE ABOVE THE RESTOCK ALERT, SO IT COMES OFF THE LIST
    _amountText = '${item.restockAt + 1}';

    // 2 - NEW STOCK NEEDS A NEW DATE, SO ONLY KEEP THE OLD ONE WHILE IT IS
    //     STILL FRESH (MORE THAN 3 DAYS AWAY), FOR THINGS LIKE RICE
    final days = item.daysLeft;
    if (days != null && days > FreshnessRules.reminderDays) {
      _expiryDate = item.expiryDate;
    }
  }

  // THE CALENDAR OPENS ON TOP, WITH "‹ Milk" TO COME BACK
  Future<void> _pickExpiryDate() async {
    final choice = await showExpiryCalendarSheet(
      context,
      date: _expiryDate,
      backLabel: widget.item.name,
    );
    if (choice != null) {
      setState(() => _expiryDate = choice.date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final amount = int.tryParse(_amountText);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          22,
          0,
          22,
          12 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1 - PICTURE, "Restock milk" AND THE CLOSE BUTTON
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.sunken,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: SvgPicture.asset(item.category.picture),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Restock ${item.name.toLowerCase()}',
                        style: AppText.titleM,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${item.quantity} left right now',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 2 - HOW MANY NOW
            Text('How many do you have now?', style: AppText.label),
            const SizedBox(height: 8),
            NumberStepper(
              label: 'How many do you have now',
              large: true,
              unit: 'in total',
              value: _amountText,
              hasError: amount == null,
              onChanged: (text) => setState(() => _amountText = text),
            ),
            const SizedBox(height: 18),

            // 3 - THE NEW EXPIRY DATE (OPTIONAL)
            Row(
              children: [
                Text('Expiry date', style: AppText.label),
                const SizedBox(width: 6),
                Text('(optional)', style: AppText.caption),
              ],
            ),
            const SizedBox(height: 8),
            ExpiryButton(date: _expiryDate, onPressed: _pickExpiryDate),
            const SizedBox(height: 16),

            // 4 - SAY WHAT WILL HAPPEN BEFORE SAVING
            if (amount != null) _ResultCard(item: item, amount: amount),
            const SizedBox(height: 20),

            // 5 - SAVE SENDS THE NUMBER AND DATE BACK TO SHOPPING
            ChunkyButton(
              label: 'Save',
              fullWidth: true,
              onPressed: amount == null
                  ? null
                  : () => Navigator.of(context).pop(
                      RestockChoice(quantity: amount, expiryDate: _expiryDate),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// GREEN "Milk comes off everyone's list", OR AMBER WHEN IT IS STILL LOW
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.item, required this.amount});

  final PantryItem item;
  final int amount;

  @override
  Widget build(BuildContext context) {
    // 1 - WILL THE NEW COUNT TAKE IT OFF THE LIST?
    final comesOff = amount > item.restockAt;
    var title = '${item.name} comes off everyone’s list';
    var detail = '$amount is above the restock alert of ${item.restockAt}.';
    var softColor = AppColors.freshOkSoft;
    var dotColor = AppColors.freshOk;
    var inkColor = AppColors.freshOkInk;
    var icon = Icons.check_rounded;
    if (!comesOff) {
      title = '${item.name} stays on the list';
      detail = 'Add more than ${item.restockAt} to take it off.';
      softColor = AppColors.freshSoonSoft;
      dotColor = AppColors.freshSoon;
      inkColor = AppColors.freshSoonInk;
      icon = Icons.priority_high_rounded;
    }

    // 2 - THE CARD
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: softColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.inkPrimary, width: 2),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: AppColors.surface),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.label.copyWith(color: inkColor)),
                Text(detail, style: AppText.caption.copyWith(color: inkColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
