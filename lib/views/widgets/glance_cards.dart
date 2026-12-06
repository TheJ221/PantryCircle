import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../models/freshness_rules.dart';
import '../../models/member.dart';
import '../../models/pantry_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/chunky_box.dart';
import 'buddy_avatar.dart';
import 'fresh_pill.dart';

// THE KITCHEN BENTO UNDER THE BUDDY
// LEFT: USE SOON (AMBER). RIGHT: TO BUY (GINGHAM) ABOVE BUDDIES (BLUE)
class GlanceCards extends StatelessWidget {
  const GlanceCards({
    super.key,
    required this.useSoon,
    required this.toBuyCount,
    required this.members,
    required this.onUseSoon,
    required this.onToBuy,
    required this.onBuddies,
  });

  final List<PantryItem> useSoon; // SOONEST FIRST
  final int toBuyCount;
  final List<Member> members;
  final VoidCallback onUseSoon;
  final VoidCallback onToBuy;
  final VoidCallback onBuddies;

  @override
  Widget build(BuildContext context) {
    // THE TWO COLUMNS SHARE ONE HEIGHT: THE TALLER ONE DECIDES IT
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 11,
            child: _UseSoonCard(items: useSoon, onPressed: onUseSoon),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // TO BUY TAKES ANY SPARE HEIGHT, BUDDIES STAYS SMALL
                Expanded(
                  child: _ToBuyCard(count: toBuyCount, onPressed: onToBuy),
                ),
                const SizedBox(height: 10),
                _BuddiesCard(members: members, onPressed: onBuddies),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// A TAPPABLE CARD WITH THE INK OUTLINE
class _GlanceCard extends StatelessWidget {
  const _GlanceCard({
    required this.color,
    required this.label,
    required this.onPressed,
    required this.child,
    this.background,
  });

  final Color color;
  final String label; // READ OUT BY SCREEN READERS
  final VoidCallback onPressed;
  final Widget child;
  final CustomPainter? background; // THE GINGHAM ON "To buy"

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Container(
        decoration: chunkyBox(color: color, radius: 20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: CustomPaint(
            painter: background,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onPressed,
                child: Padding(padding: const EdgeInsets.all(12), child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// USE SOON: THE NEXT 3 ITEMS AND "+2 more"
class _UseSoonCard extends StatelessWidget {
  const _UseSoonCard({required this.items, required this.onPressed});

  final List<PantryItem> items;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final shown = items.take(3).toList();
    final moreCount = items.length - shown.length;

    // 1 - THE TITLE AND THE COUNT
    final children = <Widget>[
      Row(
        children: [
          Expanded(
            child: Text(
              'Use soon',
              style: AppText.titleS.copyWith(color: AppColors.freshSoonInk),
            ),
          ),
          if (items.isNotEmpty)
            Container(
              constraints: const BoxConstraints(minWidth: 24),
              height: 24,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.inkPrimary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${items.length}',
                style: AppText.label.copyWith(color: AppColors.surface),
              ),
            ),
        ],
      ),
      const SizedBox(height: 8),
    ];

    // 2 - NOTHING DUE: A CALM LINE
    if (items.isEmpty) {
      children.add(
        Expanded(
          child: Center(
            child: Text(
              'All fresh.\nNothing due in the next 3 days.',
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(color: AppColors.freshSoonInk),
            ),
          ),
        ),
      );
    }

    // 3 - ONE WHITE ROW PER ITEM
    for (final item in shown) {
      children.add(
        Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.fromLTRB(6, 4, 4, 4),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              SvgPicture.asset(item.category.picture, width: 20, height: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.name,
                  style: AppText.caption.copyWith(
                    color: AppColors.inkPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              FreshPill(
                small: true,
                freshness: item.freshness,
                // "1 day" FITS BETTER THAN "Tomorrow" IN THIS SMALL CARD
                label: item.daysLeft == 1
                    ? '1 day'
                    : FreshnessRules.pillText(item.expiryDate, today),
              ),
            ],
          ),
        ),
      );
    }

    // 4 - "+2 more · tap to see all"
    if (items.isNotEmpty) {
      var footer = 'Tap to see all';
      if (moreCount > 0) {
        footer = '+$moreCount more · tap to see all';
      }
      children.add(const Spacer());
      children.add(
        Text(
          footer,
          style: AppText.micro.copyWith(color: AppColors.freshSoonInk),
        ),
      );
    }

    return _GlanceCard(
      color: AppColors.freshSoonSoft,
      label: 'Use soon: ${items.length} items. Open Use soon',
      onPressed: onPressed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

// TO BUY: A BASKET AND THE COUNT ON LAVENDER GINGHAM
class _ToBuyCard extends StatelessWidget {
  const _ToBuyCard({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _GlanceCard(
      color: AppColors.brandSoft,
      background: _GinghamPainter(),
      label: '$count to buy. Open Shopping',
      onPressed: onPressed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset('assets/nav/shopping.svg', width: 26, height: 26),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$count',
                style: AppText.numberL.copyWith(color: AppColors.brandInk),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  'to buy',
                  style: AppText.label.copyWith(color: AppColors.brandInk),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// BUDDIES: UP TO 3 AVATARS OVERLAPPING, AND HOW MANY
class _BuddiesCard extends StatelessWidget {
  const _BuddiesCard({required this.members, required this.onPressed});

  final List<Member> members;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // 1 - "3 buddies", OR "Just you" BEFORE ANYONE JOINS
    var countText = '${members.length} buddies';
    if (members.length <= 1) {
      countText = 'Just you';
    }

    // 2 - THE AVATARS, EACH ONE TUCKED UNDER THE LAST
    final shown = members.take(3).toList();
    const avatarSize = 26.0;
    const overlap = 8.0;
    final avatarRow = SizedBox(
      height: avatarSize,
      width: shown.isEmpty
          ? avatarSize
          : avatarSize + (shown.length - 1) * (avatarSize - overlap),
      child: Stack(
        children: [
          for (var index = 0; index < shown.length; index++)
            Positioned(
              left: index * (avatarSize - overlap),
              child: BuddyAvatar(
                name: shown[index].name,
                colorName: shown[index].color,
                size: avatarSize,
              ),
            ),
        ],
      ),
    );

    return _GlanceCard(
      color: AppColors.fridgeSoft,
      label: '$countText. Open Household',
      onPressed: onPressed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          avatarRow,
          const SizedBox(height: 8),
          Text(
            countText,
            style: AppText.label.copyWith(color: AppColors.fridgeInk),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// LAVENDER GINGHAM: SEE-THROUGH STRIPES ACROSS AND DOWN
class _GinghamPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const stripe = 8.0;
    const gap = 16.0;
    final paint = Paint()
      ..color = AppColors.brandPrimary.withValues(alpha: 0.13);

    // 1 - STRIPES DOWN
    for (var x = 4.0; x < size.width; x = x + gap) {
      canvas.drawRect(Rect.fromLTWH(x, 0, stripe, size.height), paint);
    }

    // 2 - STRIPES ACROSS (WHERE THEY CROSS IT GETS DARKER, LIKE CLOTH)
    for (var y = 4.0; y < size.height; y = y + gap) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, stripe), paint);
    }
  }

  @override
  bool shouldRepaint(_GinghamPainter oldDelegate) => false;
}
