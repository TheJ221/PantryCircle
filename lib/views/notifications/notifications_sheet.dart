import 'package:flutter/material.dart';

import '../../controllers/notifications_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/chunky_box.dart';
import '../widgets/buddy_bubble.dart';

// NOTIFICATIONS: OPENS FROM THE BELL AT THE TOP OF THE TABS
// RETURNS THE ID OF THE ITEM THAT WAS TAPPED, OR NULL
Future<String?> showNotificationsSheet(
  BuildContext context, {
  required NotificationsController notifications,
}) {
  // OPENING THE SHEET HIDES THE RED DOT
  notifications.markAllSeen();
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      return NotificationsSheet(notifications: notifications);
    },
  );
}

class NotificationsSheet extends StatelessWidget {
  const NotificationsSheet({super.key, required this.notifications});

  final NotificationsController notifications;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: notifications,
      builder: (context, child) {
        final notices = notifications.notices;

        // 1 - THE TITLE
        final children = <Widget>[
          Text('Notifications', style: AppText.titleL),
          const SizedBox(height: 4),
          Text(
            'Reminders start 3 days before a date.',
            style: AppText.bodyM.copyWith(color: AppColors.inkSecondary),
          ),
          const SizedBox(height: 16),
        ];

        // 2 - NOTHING YET
        if (notices.isEmpty) {
          children.add(
            const BuddyBubble(
              mood: BuddyMood.sleepy,
              message: 'Nothing new.',
              subMessage: 'Reminders and buddy updates show up here.',
            ),
          );
        }
        // 3 - ONE CARD WITH A ROW PER NOTICE
        else {
          final rows = <Widget>[];
          for (var index = 0; index < notices.length; index++) {
            if (index > 0) {
              rows.add(
                const Divider(
                  height: 2,
                  thickness: 1.5,
                  indent: 66,
                  endIndent: 14,
                  color: AppColors.lineSubtle,
                ),
              );
            }
            final notice = notices[index];
            rows.add(
              _NoticeRow(
                notice: notice,
                onPressed: () => Navigator.of(context).pop(notice.itemId),
              ),
            );
          }
          children.add(
            Container(
              decoration: chunkyBox(radius: 22),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Material(
                  color: Colors.transparent,
                  child: Column(children: rows),
                ),
              ),
            ),
          );
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        );
      },
    );
  }
}

// ONE NOTICE: A ROUND ICON, THE TITLE, THE DETAIL AND AN ARROW
class _NoticeRow extends StatelessWidget {
  const _NoticeRow({required this.notice, required this.onPressed});

  final Notice notice;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // 1 - THE ICON AND ITS COLORS FOR EACH KIND
    IconData icon;
    Color softColor;
    Color inkColor;
    switch (notice.kind) {
      case NoticeKind.pastDate:
      case NoticeKind.today:
        icon = Icons.schedule_rounded;
        softColor = AppColors.freshUrgentSoft;
        inkColor = AppColors.freshUrgentInk;
      case NoticeKind.soon:
        icon = Icons.priority_high_rounded;
        softColor = AppColors.freshSoonSoft;
        inkColor = AppColors.freshSoonInk;
      case NoticeKind.added:
        icon = Icons.add_rounded;
        softColor = AppColors.freshOkSoft;
        inkColor = AppColors.freshOkInk;
      case NoticeKind.low:
        icon = Icons.shopping_cart_outlined;
        softColor = AppColors.brandSoft;
        inkColor = AppColors.brandInk;
    }

    // 2 - THE ROW
    return InkWell(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: softColor,
                shape: BoxShape.circle,
                border: Border.all(color: inkColor, width: 1.5),
              ),
              child: Icon(icon, size: 20, color: inkColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(notice.title, style: AppText.label),
                  const SizedBox(height: 2),
                  Text(notice.detail, style: AppText.caption),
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
    );
  }
}
