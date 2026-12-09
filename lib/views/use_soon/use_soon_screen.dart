import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../controllers/kitchen_controller.dart';
import '../../models/pantry_item.dart';
import '../kitchen/item_sheet.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/chunky_box.dart';
import '../widgets/buddy_bubble.dart';
import '../widgets/empty_picture.dart';
import '../widgets/item_row.dart';
import '../widgets/round_icon_button.dart';

// ONE GROUP ON USE SOON: "Today", "Tomorrow" OR "In 2–3 days"
class _DayGroup {
  _DayGroup({required this.title, required this.dateText, required this.dot});

  final String title;
  final String dateText; // "Sun, Dec 6" OR "Dec 8 – 9"
  final Color dot;
  final List<PantryItem> items = [];
}

// 17 USE SOON: EVERYTHING WITHIN 3 DAYS OF ITS DATE, GROUPED BY DAY
// OPENED WITH Navigator.push FROM THE USE SOON GLANCE CARD ON KITCHEN
class UseSoonScreen extends StatelessWidget {
  const UseSoonScreen({
    super.key,
    required this.kitchen,
    required this.onEditItem,
  });

  final KitchenController kitchen;
  final ValueChanged<PantryItem> onEditItem;

  // PUT EACH ITEM IN ITS DAY GROUP (THE LIST IS ALREADY SOONEST FIRST)
  List<_DayGroup> _groupByDay(List<PantryItem> items) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final shortDay = DateFormat('EEE, MMM d');

    // 1 - THE FOUR POSSIBLE GROUPS
    final pastDate = _DayGroup(
      title: 'Past its date',
      dateText: 'Check before using',
      dot: AppColors.freshUrgent,
    );
    final todayGroup = _DayGroup(
      title: 'Today',
      dateText: shortDay.format(today),
      dot: AppColors.freshUrgent,
    );
    final tomorrow = _DayGroup(
      title: 'Tomorrow',
      dateText: shortDay.format(today.add(const Duration(days: 1))),
      dot: AppColors.freshSoon,
    );
    final later = _DayGroup(
      title: 'In 2–3 days',
      dateText: _dayRange(
        today.add(const Duration(days: 2)),
        today.add(const Duration(days: 3)),
      ),
      dot: AppColors.freshSoon,
    );

    // 2 - SORT THE ITEMS INTO THEM
    for (final item in items) {
      final days = item.daysLeft!;
      if (days < 0) {
        pastDate.items.add(item);
      } else if (days == 0) {
        todayGroup.items.add(item);
      } else if (days == 1) {
        tomorrow.items.add(item);
      } else {
        later.items.add(item);
      }
    }

    // 3 - ONLY THE GROUPS WITH SOMETHING IN THEM
    return [
      pastDate,
      todayGroup,
      tomorrow,
      later,
    ].where((group) => group.items.isNotEmpty).toList();
  }

  // "Dec 8 – 9", OR "Dec 31 – Jan 1" ACROSS TWO MONTHS
  String _dayRange(DateTime first, DateTime last) {
    if (first.month == last.month) {
      return '${DateFormat('MMM d').format(first)} – ${last.day}';
    }
    final format = DateFormat('MMM d');
    return '${format.format(first)} – ${format.format(last)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: kitchen,
          builder: (context, child) {
            final groups = _groupByDay(kitchen.useSoonItems);

            // 1 - BACK BUTTON, TITLE AND THE BUDDY
            final children = <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: RoundIconButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: 'Back to kitchen',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(height: 14),
              Text('Use soon', style: AppText.display),
              const SizedBox(height: 14),
            ];
            if (groups.isEmpty) {
              children.add(
                const BuddyBubble(
                  mood: BuddyMood.sleepy,
                  message: 'Nothing to use up soon.',
                  subMessage: 'Items show up here 3 days before their date.',
                ),
              );
              children.add(const SizedBox(height: 32));
              children.add(
                const Center(
                  child: EmptyPicture(
                    picture: 'assets/storage/fridge.svg',
                    badgeIcon: Icons.check_rounded,
                  ),
                ),
              );
            } else {
              children.add(
                const BuddyBubble(
                  mood: BuddyMood.happy,
                  message: 'Eat these first, so nothing goes to waste.',
                  subMessage: 'Everyone gets a reminder 3 days before.',
                ),
              );
            }
            children.add(const SizedBox(height: 20));

            // 2 - ONE HEADING AND ONE CARD PER DAY
            for (final group in groups) {
              children.add(_GroupHeading(group: group));
              children.add(const SizedBox(height: 8));
              children.add(
                _GroupCard(
                  items: group.items,
                  kitchen: kitchen,
                  onItemPressed: (item) {
                    showItemSheet(
                      context,
                      kitchen: kitchen,
                      itemId: item.id,
                      onEdit: onEditItem,
                    );
                  },
                ),
              );
              children.add(const SizedBox(height: 18));
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: children,
            );
          },
        ),
      ),
    );
  }
}

// "• Today                Sun, Dec 6"
class _GroupHeading extends StatelessWidget {
  const _GroupHeading({required this.group});

  final _DayGroup group;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: group.dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(group.title, style: AppText.titleS)),
        Text(
          group.dateText,
          style: AppText.caption.copyWith(color: AppColors.inkTertiary),
        ),
      ],
    );
  }
}

// THE ITEMS FOR ONE DAY: "1 left · Fridge" AND AN ARROW TO OPEN THE SHEET
class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.items,
    required this.kitchen,
    required this.onItemPressed,
  });

  final List<PantryItem> items;
  final KitchenController kitchen;
  final ValueChanged<PantryItem> onItemPressed;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var index = 0; index < items.length; index++) {
      final item = items[index];
      if (index > 0) {
        rows.add(
          const Divider(
            height: 2,
            thickness: 1.5,
            indent: 80,
            endIndent: 14,
            color: AppColors.lineSubtle,
          ),
        );
      }
      rows.add(
        ItemRow(
          item: item,
          personalLabel: kitchen.personalLabelFor(item.personalOwnerUid),
          detail: '${item.quantity} left · ${item.storage.label}',
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.inkTertiary,
          ),
          onPressed: () => onItemPressed(item),
        ),
      );
    }

    return Container(
      decoration: chunkyBox(radius: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Material(
          color: Colors.transparent,
          child: Column(children: rows),
        ),
      ),
    );
  }
}
