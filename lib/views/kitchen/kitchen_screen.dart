import 'package:flutter/material.dart';

import '../../controllers/session_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/chunky_box.dart';
import '../widgets/buddy_bubble.dart';
import '../widgets/invite_card.dart';
import '../widgets/step_progress.dart';

// 07 KITCHEN (EMPTY): WHERE SETUP ENDS
// M3 ADDS THE LIVE ITEM LIST, ADD ITEM AND THE NAV BAR
class KitchenScreen extends StatelessWidget {
  const KitchenScreen({super.key, required this.session});

  final SessionController session;

  // OPEN THE INVITE CODE IN A SHEET FROM THE BOTTOM
  void _showInviteSheet(BuildContext context) {
    final household = session.household!;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.canvas,
      showDragHandle: true,
      // LET THE SHEET BE AS TALL AS ITS CONTENT (SMALL PHONES NEED THIS)
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Invite roommates', style: AppText.titleL),
                const SizedBox(height: 6),
                Text(
                  'They join with this code from their own phone.',
                  style: AppText.bodyL.copyWith(color: AppColors.inkSecondary),
                ),
                const SizedBox(height: 20),
                InviteCard(
                  householdName: household.name,
                  inviteCode: household.inviteCode,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // "Skip" HIDES THE SET UP CARD, WITH A WAY TO UNDO IT
  void _skipSetup(BuildContext context) {
    // 1 - HIDE THE CARD
    session.setHidesKitchenSetup(true);

    // 2 - SAY WHERE INVITING LIVES NOW, AND OFFER UNDO
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text(
          'Setup hidden. You can invite roommates any time from Household.',
        ),
        action: SnackBarAction(
          label: 'Undo',
          textColor: AppColors.brandSoft,
          onPressed: () => session.setHidesKitchenSetup(false),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, child) {
        final household = session.household!;
        final showSetup = !session.user!.hidesKitchenSetup;

        // 1 - THE BUDDY GREETS NEW KITCHENS, OR WAITS QUIETLY AFTER SKIP
        var buddy = const BuddyBubble(
          mood: BuddyMood.excited,
          message: 'Hi! I’m your fridge buddy.',
          subMessage: 'Let’s fill up your kitchen together.',
        );
        if (!showSetup) {
          buddy = const BuddyBubble(
            mood: BuddyMood.happy,
            message: 'Your kitchen is empty.',
            subMessage: 'Add your first item whenever you’re ready.',
          );
        }

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                // HOUSEHOLD NAME AND TITLE
                Text(household.name, style: AppText.titleS),
                const SizedBox(height: 4),
                Text('Kitchen', style: AppText.display),
                const SizedBox(height: 14),

                // THE BUDDY
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: KeyedSubtree(key: ValueKey(showSetup), child: buddy),
                ),
                const SizedBox(height: 20),

                // GETTING STARTED CARD, SLIDES AWAY WHEN SKIPPED
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  alignment: Alignment.topCenter,
                  child: showSetup
                      ? _SetupCard(
                          householdName: household.name,
                          hasRoommates: household.memberCount > 1,
                          onInvite: () => _showInviteSheet(context),
                          onSkip: () => _skipSetup(context),
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// "Set up your kitchen": 3 STEPS, AND A "Skip" FOR PEOPLE WAITING ON A BUDDY
class _SetupCard extends StatelessWidget {
  const _SetupCard({
    required this.householdName,
    required this.hasRoommates,
    required this.onInvite,
    required this.onSkip,
  });

  final String householdName;
  final bool hasRoommates;
  final VoidCallback onInvite;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    // 1 - COUNT THE STEPS THAT ARE DONE
    var stepsDone = 1; // THE HOUSEHOLD EXISTS
    if (hasRoommates) {
      stepsDone = stepsDone + 1;
    }

    // 2 - THE CARD
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
      decoration: chunkyBox(radius: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TITLE AND SKIP
          Row(
            children: [
              Expanded(
                child: Text('Set up your kitchen', style: AppText.titleM),
              ),
              TextButton(
                onPressed: onSkip,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.inkSecondary,
                  minimumSize: const Size(48, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: Text(
                  'Skip',
                  style: AppText.label.copyWith(color: AppColors.inkSecondary),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '3 quick steps, then everyone in $householdName sees '
                  'the same list.',
                  style: AppText.caption,
                ),
                const SizedBox(height: 16),
                StepProgress(done: stepsDone, label: '$stepsDone of 3 done'),
                const SizedBox(height: 8),
                const _ChecklistStep(
                  number: 1,
                  title: 'Create household',
                  isDone: true,
                ),
                _ChecklistStep(
                  number: 2,
                  title: 'Invite roommates',
                  isDone: hasRoommates,
                  onTap: onInvite,
                ),
                const _ChecklistStep(
                  number: 3,
                  title: 'Add your first item',
                  isDone: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ONE ROW OF THE GETTING STARTED CHECKLIST
class _ChecklistStep extends StatelessWidget {
  const _ChecklistStep({
    required this.number,
    required this.title,
    required this.isDone,
    this.onTap,
  });

  final int number;
  final String title;
  final bool isDone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // 1 - DONE STEPS GET A BLACK TICK, OTHERS AN OUTLINED NUMBER
    final Widget mark;
    if (isDone) {
      mark = Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: AppColors.inkPrimary,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 16,
          color: AppColors.surface,
        ),
      );
    } else {
      mark = Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.lineStrong, width: 1.5),
        ),
        child: Text('$number', style: AppText.caption),
      );
    }

    // 2 - THE ROW, WITH A CHEVRON WHEN IT CAN BE TAPPED
    final titleStyle = isDone
        ? AppText.bodyM.copyWith(color: AppColors.inkSecondary)
        : AppText.bodyStrong;
    return InkWell(
      onTap: isDone ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            mark,
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: titleStyle)),
            if (!isDone && onTap != null)
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.inkTertiary,
              ),
          ],
        ),
      ),
    );
  }
}
