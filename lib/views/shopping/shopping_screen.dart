import 'package:flutter/material.dart';

import '../../controllers/kitchen_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/chunky_box.dart';
import '../widgets/buddy_bubble.dart';
import '../widgets/item_row.dart';

// 18 SHOPPING: EVERY ITEM AT OR BELOW ITS RESTOCK ALERT
// NOTHING IS STORED FOR THIS LIST, IT IS WORKED OUT FROM THE ITEMS
// (M4 ADDS RESTOCK WITH A NEW DATE)
class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key, required this.kitchen});

  final KitchenController kitchen;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: kitchen,
      builder: (context, child) {
        // 1 - THE ITEMS TO BUY, OUT OF STOCK FIRST
        final toBuy = kitchen.items.where((item) => item.isLow).toList();
        toBuy.sort(
          (first, second) => first.quantity.compareTo(second.quantity),
        );

        // 2 - THE BUDDY SAYS HOW MANY
        var buddy = const BuddyBubble(
          mood: BuddyMood.excited,
          message: 'All stocked up!',
          subMessage: 'Running low items show up here for everyone.',
        );
        if (toBuy.isNotEmpty) {
          final thingWord = toBuy.length == 1 ? 'thing' : 'things';
          buddy = BuddyBubble(
            mood: BuddyMood.happy,
            message: '${toBuy.length} $thingWord to pick up',
            subMessage: 'Everyone in the household sees this list.',
          );
        }

        // 3 - THE LIST IN ONE CARD
        final rows = <Widget>[];
        for (var index = 0; index < toBuy.length; index++) {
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
          rows.add(ItemRow(item: toBuy[index]));
        }

        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
            children: [
              Text(kitchen.householdName, style: AppText.titleS),
              const SizedBox(height: 4),
              Text('Shopping', style: AppText.display),
              const SizedBox(height: 14),
              buddy,
              const SizedBox(height: 20),
              if (rows.isNotEmpty)
                Container(
                  decoration: chunkyBox(radius: 24),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Column(children: rows),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
