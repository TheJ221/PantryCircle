import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../controllers/kitchen_controller.dart';
import '../../models/freshness_rules.dart';
import '../../models/pantry_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/label_tag.dart';
import '../widgets/number_stepper.dart';
import '../widgets/undo_snack_bar.dart';
import 'running_low_sheet.dart';

// 09 ITEM SHEET: OPENS WHEN AN ITEM IS TAPPED
void showItemSheet(
  BuildContext context, {
  required KitchenController kitchen,
  required String itemId,
  required ValueChanged<PantryItem> onEdit,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true, // A TALL SHEET STOPS BELOW THE STATUS BAR
    builder: (sheetContext) {
      return ItemSheet(kitchen: kitchen, itemId: itemId, onEdit: onEdit);
    },
  );
}

// THE ITEM, HOW FRESH IT IS, HOW MANY ARE LEFT, AND QUICK UPDATES
class ItemSheet extends StatelessWidget {
  const ItemSheet({
    super.key,
    required this.kitchen,
    required this.itemId,
    required this.onEdit,
  });

  final KitchenController kitchen;
  final String itemId;
  final ValueChanged<PantryItem> onEdit;

  // PENCIL: CLOSE THE SHEET, OPEN THE EDIT FORM
  void _edit(BuildContext context, PantryItem item) {
    Navigator.of(context).pop();
    onEdit(item);
  }

  // RUNNING LOW: ASK HOW MANY ARE LEFT IN A SECOND SHEET ON TOP
  Future<void> _runningLow(BuildContext context, PantryItem item) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    // 1 - THE SECOND SHEET RETURNS THE NEW AMOUNT (NULL = BACK)
    final newQuantity = await showRunningLowSheet(
      context,
      item: item,
      otherBuddyNames: kitchen.otherBuddyNames,
    );
    if (newQuantity == null) {
      return;
    }

    // 2 - SAVE IT, CLOSE THIS SHEET AND SAY WHAT HAPPENED
    final wentOnShopping = kitchen.changeQuantity(item, newQuantity);
    navigator.pop();
    var message = '${item.name} now has $newQuantity left';
    if (wentOnShopping || item.copyWith(quantity: newQuantity).isLow) {
      message = '${item.name} is low, so it’s on Shopping now';
    }
    showUndoSnackBar(
      messenger,
      message: message,
      onUndo: () => kitchen.putBack(item),
    );
  }

  // USED UP: NONE LEFT, SO IT GOES ON SHOPPING
  void _usedUp(BuildContext context, PantryItem item) {
    final messenger = ScaffoldMessenger.of(context);
    kitchen.changeQuantity(item, 0);
    Navigator.of(context).pop();
    showUndoSnackBar(
      messenger,
      message: '${item.name} is used up, so it’s on Shopping now',
      onUndo: () => kitchen.putBack(item),
    );
  }

  // REMOVE FROM KITCHEN (DELETE IN CRUD), WITH UNDO
  void _remove(BuildContext context, PantryItem item) {
    final messenger = ScaffoldMessenger.of(context);
    kitchen.remove(item);
    Navigator.of(context).pop();
    showUndoSnackBar(
      messenger,
      message: '${item.name} removed from the kitchen',
      onUndo: () => kitchen.undoRemove(item),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: kitchen,
      builder: (context, child) {
        // THE ITEM CAN CHANGE WHILE THE SHEET IS OPEN (A BUDDY EDITS IT)
        final item = kitchen.itemById(itemId);
        if (item == null) {
          return const SizedBox(height: 120);
        }
        final ownerLabel = kitchen.personalLabelFor(item.personalOwnerUid);

        // "Restock alert at 1 left" OR "On Shopping now"
        var restockLine = 'Restock alert at ${item.restockAt} left';
        if (item.isLow) {
          restockLine = 'On Shopping now (alert at ${item.restockAt} left)';
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1 - PICTURE, NAME, PLACE AND WHO ADDED IT, PENCIL
                Row(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: AppColors.sunken,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: SvgPicture.asset(item.category.picture),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: AppText.titleL,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              SvgPicture.asset(
                                item.storage.smallPicture,
                                width: 20,
                                height: 20,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${item.storage.label} · added by '
                                  '${kitchen.nameOf(item.addedBy)}',
                                  style: AppText.caption,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          if (ownerLabel != null) ...[
                            const SizedBox(height: 4),
                            LabelTag.personal(ownerLabel),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _PencilButton(onPressed: () => _edit(context, item)),
                  ],
                ),
                const SizedBox(height: 20),

                // 2 - HOW FRESH IT IS
                _FreshnessCard(item: item),
                const SizedBox(height: 20),

                // 3 - HOW MANY ARE LEFT (SAVES ON EVERY − OR +)
                Text(
                  'How many are left',
                  style: AppText.label.copyWith(color: AppColors.inkSecondary),
                ),
                const SizedBox(height: 10),
                NumberStepper(
                  label: 'How many are left',
                  large: true,
                  value: '${item.quantity}',
                  onChanged: (text) {
                    final number = int.tryParse(text);
                    if (number != null) {
                      kitchen.changeQuantity(item, number);
                    }
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.notifications_none_rounded,
                      size: 16,
                      color: AppColors.inkSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(child: Text(restockLine, style: AppText.caption)),
                  ],
                ),
                const SizedBox(height: 20),

                // 4 - QUICK UPDATES
                Text(
                  'Quick update',
                  style: AppText.label.copyWith(color: AppColors.inkSecondary),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _QuickAction(
                        label: 'Opened',
                        icon: Icons.content_cut_rounded,
                        circleColor: AppColors.sunken,
                        isOn: item.opened,
                        onPressed: () => kitchen.toggleOpened(item),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickAction(
                        label: 'Running low',
                        icon: Icons.battery_2_bar_rounded,
                        circleColor: AppColors.freshSoonSoft,
                        onPressed: () => _runningLow(context, item),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickAction(
                        label: 'Used up',
                        icon: Icons.check_circle_outline_rounded,
                        circleColor: AppColors.freshUrgentSoft,
                        onPressed: () => _usedUp(context, item),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 5 - REMOVE FROM KITCHEN
                TextButton.icon(
                  onPressed: () => _remove(context, item),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.freshUrgentInk,
                    minimumSize: const Size.fromHeight(44),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  label: Text(
                    'Remove from kitchen',
                    style: AppText.label.copyWith(
                      color: AppColors.freshUrgentInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// THE ROUND LAVENDER PENCIL BUTTON
class _PencilButton extends StatelessWidget {
  const _PencilButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Edit item',
      child: Material(
        color: AppColors.brandSoft,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.inkPrimary, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: const SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              Icons.edit_outlined,
              size: 22,
              color: AppColors.brandInk,
            ),
          ),
        ),
      ),
    );
  }
}

// "Use within 2 days   Tue, Dec 8" AND HOW MUCH OF ITS LIFE IS USED UP
class _FreshnessCard extends StatelessWidget {
  const _FreshnessCard({required this.item});

  final PantryItem item;

  @override
  Widget build(BuildContext context) {
    final expiryDate = item.expiryDate;

    // 1 - NO DATE: A QUIET GREY CARD
    if (expiryDate == null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.sunken,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.inkPrimary, width: 2),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.all_inclusive_rounded,
              size: 20,
              color: AppColors.inkSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              'No expiry date',
              style: AppText.titleS.copyWith(color: AppColors.inkSecondary),
            ),
          ],
        ),
      );
    }

    // 2 - THE COLORS AND WORDS FOR THIS FRESHNESS
    final days = item.daysLeft!;
    var softColor = AppColors.freshOkSoft;
    var barColor = AppColors.freshOk;
    var textColor = AppColors.freshOkInk;
    var headline =
        'Good for ${FreshnessRules.pillText(expiryDate, DateTime.now())}';
    if (item.freshness == Freshness.soon) {
      softColor = AppColors.freshSoonSoft;
      barColor = AppColors.freshSoon;
      textColor = AppColors.freshSoonInk;
      headline = days == 1 ? 'Use by tomorrow' : 'Use within $days days';
    }
    if (item.freshness == Freshness.urgent) {
      softColor = AppColors.freshUrgentSoft;
      barColor = AppColors.freshUrgent;
      textColor = AppColors.freshUrgentInk;
      headline = days == 0 ? 'Use today' : 'Past its date';
    }

    // 3 - HOW FAR ALONG IT IS, FROM THE DAY IT WAS ADDED TO ITS DATE
    final addedDay = item.createdAt ?? DateTime.now();
    final lifeDays = FreshnessRules.daysLeft(expiryDate, addedDay);
    final usedDays = FreshnessRules.daysLeft(DateTime.now(), addedDay);
    var usedPart = 1.0;
    if (lifeDays > 0) {
      usedPart = (usedDays / lifeDays).clamp(0.05, 1.0);
    }

    // 4 - THE CARD
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: softColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.inkPrimary, width: 2),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 20, color: textColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  headline,
                  style: AppText.titleS.copyWith(color: textColor),
                ),
              ),
              Text(
                DateFormat('EEE, MMM d').format(expiryDate),
                style: AppText.caption.copyWith(color: textColor),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: usedPart,
              minHeight: 8,
              color: barColor,
              backgroundColor: AppColors.surface,
            ),
          ),
        ],
      ),
    );
  }
}

// ONE OF THE 3 SQUARE QUICK UPDATE BUTTONS
class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.circleColor,
    required this.onPressed,
    this.isOn = false,
  });

  final String label;
  final IconData icon;
  final Color circleColor;
  final VoidCallback onPressed;
  final bool isOn; // "Opened" IS A SWITCH: LAVENDER WHEN ON

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: label == 'Opened' ? isOn : null,
      child: Material(
        color: isOn ? AppColors.brandSoft : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isOn ? AppColors.brandPrimary : AppColors.inkPrimary,
            width: isOn ? 2.5 : 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 16, 6, 14),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isOn ? AppColors.surface : circleColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isOn ? Icons.check_rounded : icon,
                    size: 22,
                    color: isOn ? AppColors.brandPrimary : AppColors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: AppText.label.copyWith(
                      color: isOn ? AppColors.brandInk : AppColors.inkPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
