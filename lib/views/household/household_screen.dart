import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_links.dart';
import '../../app_routes.dart';
import '../../controllers/kitchen_controller.dart';
import '../../controllers/session_controller.dart';
import '../../models/household.dart';
import '../../models/member.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/chunky_box.dart';
import '../widgets/buddy_avatar.dart';
import '../widgets/buddy_bubble.dart';
import '../widgets/chunky_button.dart';
import '../widgets/invite_card.dart';

// 24 HOUSEHOLD: THE INVITE CODE, THE BUDDIES, LEAVE AND SIGN OUT
class HouseholdScreen extends StatelessWidget {
  const HouseholdScreen({
    super.key,
    required this.session,
    required this.kitchen,
    required this.header,
    required this.onLeft,
  });

  final SessionController session;
  final KitchenController kitchen;
  final Widget header; // "Unit 3B ▾" AND THE BELL
  final ValueChanged<String> onLeft; // AFTER LEAVING, WITH THE OLD NAME

  // SIGN OUT AND GO BACK TO WELCOME
  Future<void> _signOut(BuildContext context) async {
    final navigator = Navigator.of(context);
    await session.signOut();
    navigator.pushNamedAndRemoveUntil(AppRoutes.welcome, (route) => false);
  }

  // "Give feedback": OPEN THE TESTER SURVEY IN THE BROWSER
  Future<void> _openSurvey() async {
    await launchUrl(
      Uri.parse(AppLinks.survey),
      mode: LaunchMode.externalApplication,
    );
  }

  // "Leave household": ASK FIRST, BECAUSE THE KITCHEN GOES AWAY
  Future<void> _leave(BuildContext context, Household household) async {
    // 1 - ASK IN A SHEET
    final sure = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      isScrollControlled: true, // TALLER THAN HALF A SMALL SCREEN
      useSafeArea: true,
      builder: (sheetContext) => _LeaveSheet(householdName: household.name),
    );
    if (sure != true) {
      return;
    }

    // 2 - LEAVE, THEN LET THE TABS DECIDE WHERE TO GO
    await session.leaveHousehold();
    onLeft(household.name);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([session, kitchen]),
      builder: (context, child) {
        final household = session.household;
        if (household == null) {
          return const SizedBox.shrink();
        }
        final members = kitchen.members;
        final myUid = session.user?.uid;

        // 1 - THE BUDDY: INVITE MORE WHEN ALONE
        var buddy = BuddyBubble(
          mood: BuddyMood.happy,
          message: '${members.length} buddies share this kitchen.',
          subMessage: 'Share the code below to add more.',
        );
        if (members.length <= 1) {
          buddy = const BuddyBubble(
            mood: BuddyMood.happy,
            message: 'Invite roommates with the code below.',
            subMessage: 'Everyone sees the same kitchen.',
          );
        }

        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
            children: [
              header,
              Text('Household', style: AppText.display),
              const SizedBox(height: 14),
              buddy,
              const SizedBox(height: 20),

              // 2 - THE HOUSEHOLD AND ITS INVITE CODE
              InviteCard(
                householdName: household.name,
                inviteCode: household.inviteCode,
                header: _HouseholdTitle(
                  household: household,
                  buddyCount: members.isEmpty
                      ? household.memberCount
                      : members.length,
                ),
              ),
              const SizedBox(height: 22),

              // 3 - THE BUDDIES
              Text('Buddies', style: AppText.titleS),
              const SizedBox(height: 8),
              _BuddyList(members: members, household: household, myUid: myUid),
              const SizedBox(height: 24),

              // 4 - THE TESTER SURVEY (ONLY WHEN THERE IS A LINK)
              if (AppLinks.survey.isNotEmpty) ...[
                ChunkyButton(
                  label: 'Give feedback',
                  style: ChunkyButtonStyle.soft,
                  fullWidth: true,
                  leading: const Icon(Icons.rate_review_outlined, size: 20),
                  onPressed: _openSurvey,
                ),
                const SizedBox(height: 12),
              ],

              // 5 - LEAVE AND SIGN OUT
              ChunkyButton(
                label: 'Leave household',
                style: ChunkyButtonStyle.danger,
                fullWidth: true,
                leading: const Icon(Icons.door_back_door_outlined, size: 20),
                onPressed: () => _leave(context, household),
              ),
              const SizedBox(height: 12),
              ChunkyButton(
                label: 'Sign out',
                style: ChunkyButtonStyle.outline,
                fullWidth: true,
                leading: const Icon(Icons.logout_rounded, size: 20),
                onPressed: () => _signOut(context),
              ),
            ],
          ),
        );
      },
    );
  }
}

// THE TOP OF THE CARD: HOUSE PICTURE, "Unit 3B", "3 buddies · since Oct 26"
class _HouseholdTitle extends StatelessWidget {
  const _HouseholdTitle({required this.household, required this.buddyCount});

  final Household household;
  final int buddyCount;

  @override
  Widget build(BuildContext context) {
    var detail = buddyCount == 1 ? '1 buddy' : '$buddyCount buddies';
    final createdAt = household.createdAt;
    if (createdAt != null) {
      detail = '$detail · since ${DateFormat('MMM d').format(createdAt)}';
    }

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.brandSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.inkPrimary, width: 2),
          ),
          child: SvgPicture.asset('assets/art/house.svg'),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                household.name,
                style: AppText.titleM,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(detail, style: AppText.caption),
            ],
          ),
        ),
      ],
    );
  }
}

// EVERY BUDDY: AVATAR, NAME, "Joined Oct 27", AND "You" NEXT TO YOURSELF
class _BuddyList extends StatelessWidget {
  const _BuddyList({
    required this.members,
    required this.household,
    required this.myUid,
  });

  final List<Member> members;
  final Household household;
  final String? myUid;

  // "Started it · Oct 26" OR "Joined Oct 27"
  String _detailFor(Member member) {
    final joinedAt = member.joinedAt;
    final day = joinedAt == null ? '' : DateFormat('MMM d').format(joinedAt);
    if (member.uid == household.createdBy) {
      return day.isEmpty ? 'Started it' : 'Started it · $day';
    }
    return day.isEmpty ? 'Joined' : 'Joined $day';
  }

  @override
  Widget build(BuildContext context) {
    // STILL LOADING THE NAMES
    if (members.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final rows = <Widget>[];
    for (var index = 0; index < members.length; index++) {
      final member = members[index];
      if (index > 0) {
        rows.add(
          const Divider(
            height: 2,
            thickness: 1.5,
            indent: 70,
            endIndent: 14,
            color: AppColors.lineSubtle,
          ),
        );
      }
      rows.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            children: [
              BuddyAvatar(name: member.name, colorName: member.color, size: 42),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: AppText.bodyStrong,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _detailFor(member),
                      style: AppText.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (member.uid == myUid)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.sunken,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'You',
                    style: AppText.caption.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: chunkyBox(radius: 24),
      child: Column(children: rows),
    );
  }
}

// "Leave Unit 3B?" WITH LEAVE AND STAY
class _LeaveSheet extends StatelessWidget {
  const _LeaveSheet({required this.householdName});

  final String householdName;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BuddyBubble(
              mood: BuddyMood.worried,
              message: 'Are you sure?',
              subMessage: 'Your buddies will miss you.',
            ),
            const SizedBox(height: 18),
            Text('Leave $householdName?', style: AppText.titleL),
            const SizedBox(height: 6),
            Text(
              'You’ll stop seeing its kitchen and shopping list. '
              'You can come back any time with the invite code.',
              style: AppText.bodyM.copyWith(color: AppColors.inkSecondary),
            ),
            const SizedBox(height: 20),
            ChunkyButton(
              label: 'Leave household',
              style: ChunkyButtonStyle.danger,
              fullWidth: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 10),
            ChunkyButton(
              label: 'Stay',
              style: ChunkyButtonStyle.ghost,
              fullWidth: true,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
