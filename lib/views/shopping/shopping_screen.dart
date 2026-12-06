import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../controllers/shopping_controller.dart';
import '../../models/pantry_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/chunky_box.dart';
import '../widgets/buddy_bubble.dart';
import '../widgets/chunky_button.dart';
import '../widgets/item_row.dart';
import '../widgets/undo_snack_bar.dart';
import 'restock_sheet.dart';

// 18-23 SHOPPING: EVERY ITEM AT OR BELOW ITS RESTOCK ALERT, WITH RESTOCK
class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({
    super.key,
    required this.shopping,
    required this.onBackToKitchen,
  });

  final ShoppingController shopping;
  final VoidCallback onBackToKitchen;

  // "Restock": ASK FOR THE NEW COUNT AND DATE, SAVE, THEN OFFER UNDO
  Future<void> _restock(BuildContext context, PantryItem item) async {
    final messenger = ScaffoldMessenger.of(context);
    final choice = await showRestockSheet(context, item: item);
    if (choice == null) {
      return;
    }
    final oldItem = shopping.restock(item, choice.quantity, choice.expiryDate);
    final place = item.storage.label.toLowerCase();
    showUndoSnackBar(
      messenger,
      message: '${item.name} restocked · ${choice.quantity} in the $place',
      onUndo: () => shopping.undoRestock(oldItem),
    );
  }

  // "Bea and Carlo see this list too."
  String _whoSeesIt() {
    final names = shopping.otherBuddyNames;
    if (names.isEmpty) {
      return 'Buddies you invite will see it too.';
    }
    if (names.length == 1) {
      return '${names.first} sees this list too.';
    }
    final allButLast = names.sublist(0, names.length - 1).join(', ');
    return '$allButLast and ${names.last} see this list too.';
  }

  // "1 left · Bea" OR "Used up · Carlo"
  String _detailFor(PantryItem item) {
    final who = shopping.whoChanged(item);
    if (item.isOut) {
      return 'Used up · $who';
    }
    return '${item.quantity} left · $who';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: shopping,
      builder: (context, child) {
        final toBuy = shopping.toBuy;

        // 1 - THE BUDDY: HOW MANY TO PICK UP (CHEERS RIGHT AFTER A RESTOCK)
        BuddyBubble buddy;
        if (toBuy.isEmpty) {
          buddy = const BuddyBubble(
            mood: BuddyMood.excited,
            message: 'All stocked up!',
            subMessage: 'Nothing to pick up right now.',
          );
        } else {
          final thingWord = toBuy.length == 1 ? 'thing' : 'things';
          buddy = BuddyBubble(
            mood: shopping.justRestocked ? BuddyMood.excited : BuddyMood.happy,
            message: '${toBuy.length} $thingWord to pick up',
            subMessage: _whoSeesIt(),
          );
        }

        // 2 - THE TOP OF THE PAGE
        final children = <Widget>[
          Text(shopping.householdName, style: AppText.titleS),
          const SizedBox(height: 4),
          Text('Shopping', style: AppText.display),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(
              key: ValueKey('${buddy.message}${buddy.mood}'),
              child: buddy,
            ),
          ),
          const SizedBox(height: 20),
        ];

        // 3 - NOTHING TO BUY: THE BASKET PICTURE
        if (toBuy.isEmpty) {
          children.add(_AllStocked(onBackToKitchen: onBackToKitchen));
        }
        // 4 - THE LIST IN ONE CARD, EACH ROW WITH A RESTOCK BUTTON
        else {
          final rows = <Widget>[];
          for (var index = 0; index < toBuy.length; index++) {
            final item = toBuy[index];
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
                detail: _detailFor(item),
                tagBesideName: true,
                trailing: ChunkyButton(
                  label: 'Restock',
                  style: ChunkyButtonStyle.soft,
                  large: false,
                  onPressed: () => _restock(context, item),
                ),
              ),
            );
          }
          children.add(
            Container(
              decoration: chunkyBox(radius: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Column(children: rows),
              ),
            ),
          );
        }

        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
            children: children,
          ),
        );
      },
    );
  }
}

// 23 ALL STOCKED: A BASKET WITH A TICK IN A DASHED MINT CIRCLE
class _AllStocked extends StatelessWidget {
  const _AllStocked({required this.onBackToKitchen});

  final VoidCallback onBackToKitchen;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 24),
        SizedBox(
          width: 180,
          height: 180,
          child: CustomPaint(
            painter: _DashedCirclePainter(),
            child: Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // THE BASKET ON A FLOATING WHITE TILE
                  Container(
                    width: 96,
                    height: 96,
                    padding: const EdgeInsets.all(18),
                    decoration: chunkyBox(radius: 24, floating: true),
                    child: SvgPicture.asset('assets/nav/shopping.svg'),
                  ),
                  // THE GREEN TICK
                  Positioned(
                    right: -12,
                    bottom: -12,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.freshOk,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.inkPrimary,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 22,
                        color: AppColors.surface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        ChunkyButton(
          label: 'Back to kitchen',
          style: ChunkyButtonStyle.soft,
          onPressed: onBackToKitchen,
        ),
      ],
    );
  }
}

// A MINT CIRCLE WITH A DASHED INK OUTLINE
class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 1;

    // 1 - THE MINT FILL
    canvas.drawCircle(center, radius, Paint()..color = AppColors.freshOkSoft);

    // 2 - THE DASHES: 40 SHORT ARCS AROUND THE CIRCLE
    final outline = Paint()
      ..color = AppColors.inkPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const dashCount = 40;
    const step = 2 * pi / dashCount;
    final rect = Rect.fromCircle(center: center, radius: radius);
    for (var index = 0; index < dashCount; index++) {
      canvas.drawArc(rect, index * step, step * 0.55, false, outline);
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter oldDelegate) => false;
}
