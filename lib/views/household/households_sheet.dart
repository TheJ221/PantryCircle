import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../controllers/households_controller.dart';
import '../../models/member.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/chunky_box.dart';
import '../widgets/buddy_avatar.dart';

// WHAT THE SHEET'S BOTTOM BUTTONS ASK FOR
enum HouseholdsSheetChoice { startNew, join }

// 08a YOUR HOUSEHOLDS: OPENS FROM "Unit 3B ▾" AT THE TOP OF THE TABS
// TAPPING A CARD SWITCHES KITCHEN RIGHT AWAY.
// RETURNS "Start new" OR "Join with code", OR NULL
Future<HouseholdsSheetChoice?> showHouseholdsSheet(
  BuildContext context, {
  required HouseholdsController households,
}) {
  households.loadSummaries();
  return showModalBottomSheet<HouseholdsSheetChoice>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => HouseholdsSheet(households: households),
  );
}

class HouseholdsSheet extends StatelessWidget {
  const HouseholdsSheet({super.key, required this.households});

  final HouseholdsController households;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: households,
      builder: (context, child) {
        // 1 - THE TITLE
        final children = <Widget>[
          Text('Your households', style: AppText.titleL),
          const SizedBox(height: 4),
          Text(
            'Each one has its own kitchen and buddies.',
            style: AppText.bodyM.copyWith(color: AppColors.inkSecondary),
          ),
          const SizedBox(height: 16),
        ];

        // 2 - THE CARDS (OR A SPINNER, OR A MESSAGE)
        if (households.isLoading) {
          children.add(
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        } else if (households.loadFailed && households.summaries.isEmpty) {
          children.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Couldn’t load your households. Check your connection.',
                textAlign: TextAlign.center,
                style: AppText.bodyM.copyWith(color: AppColors.inkSecondary),
              ),
            ),
          );
        } else {
          final summaries = households.summaries;
          for (var index = 0; index < summaries.length; index++) {
            final summary = summaries[index];
            children.add(
              _HouseholdCard(
                summary: summary,
                colorNumber: index,
                isCurrent:
                    summary.household.id == households.currentHouseholdId,
                onPressed: () {
                  households.switchTo(summary);
                  Navigator.of(context).pop();
                },
              ),
            );
            children.add(const SizedBox(height: 10));
          }
        }

        // 3 - START A NEW ONE, OR JOIN ONE WITH A CODE
        children.add(const SizedBox(height: 6));
        children.add(
          Row(
            children: [
              Expanded(
                child: _BottomChoice(
                  picture: 'assets/art/house.svg',
                  label: 'Start new',
                  color: AppColors.brandSoft,
                  onPressed: () =>
                      Navigator.of(context).pop(HouseholdsSheetChoice.startNew),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _BottomChoice(
                  picture: 'assets/art/ticket.svg',
                  label: 'Join with code',
                  color: AppColors.fridgeSoft,
                  onPressed: () =>
                      Navigator.of(context).pop(HouseholdsSheetChoice.join),
                ),
              ),
            ],
          ),
        );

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

// ONE HOUSEHOLD: PICTURE, NAME, AVATARS, COUNTS, AND A TICK ON THE CURRENT ONE
class _HouseholdCard extends StatelessWidget {
  const _HouseholdCard({
    required this.summary,
    required this.colorNumber,
    required this.isCurrent,
    required this.onPressed,
  });

  final HouseholdSummary summary;
  final int colorNumber; // EACH CARD GETS ITS OWN PICTURE COLOR
  final bool isCurrent;
  final VoidCallback onPressed;

  static const List<Color> pictureColors = [
    AppColors.fridgeSoft,
    AppColors.freshOkSoft,
    AppColors.brandSoft,
  ];

  // "5 to use soon · 3 to buy", "All fresh · nothing to buy" OR "New · ..."
  String get _statusText {
    if (summary.itemCount == 0) {
      return 'New · add your first item';
    }
    var useSoon = 'All fresh';
    if (summary.useSoonCount > 0) {
      useSoon = '${summary.useSoonCount} to use soon';
    }
    var toBuy = 'nothing to buy';
    if (summary.toBuyCount > 0) {
      toBuy = '${summary.toBuyCount} to buy';
    }
    return '$useSoon · $toBuy';
  }

  Color get _statusDot {
    if (summary.itemCount == 0 || summary.useSoonCount == 0) {
      return AppColors.freshOk;
    }
    return AppColors.freshSoon;
  }

  @override
  Widget build(BuildContext context) {
    final buddyCount = summary.members.length;
    final buddyText = buddyCount == 1 ? '1 buddy' : '$buddyCount buddies';
    final itemText = summary.itemCount == 1
        ? '1 item'
        : '${summary.itemCount} items';

    return Semantics(
      button: true,
      selected: isCurrent,
      label: '${summary.household.name}, $buddyText, $_statusText',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: chunkyBox(
          color: isCurrent ? AppColors.brandSoft : AppColors.surface,
          radius: 20,
          floating: isCurrent,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // 1 - THE HOUSE PICTURE
                  Container(
                    width: 56,
                    height: 56,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: pictureColors[colorNumber % pictureColors.length],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.inkPrimary, width: 2),
                    ),
                    child: SvgPicture.asset('assets/art/house.svg'),
                  ),
                  const SizedBox(width: 12),

                  // 2 - NAME, AVATARS AND COUNTS, AND WHAT NEEDS DOING
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          summary.household.name,
                          style: AppText.bodyStrong,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            _AvatarStack(members: summary.members),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '$buddyText · $itemText',
                                style: AppText.caption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: _statusDot,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _statusText,
                                style: AppText.caption.copyWith(
                                  color: AppColors.inkPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // 3 - A TICK ON THE KITCHEN ON SCREEN, A RING ON THE OTHERS
                  if (isCurrent)
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.brandPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: AppColors.surface,
                      ),
                    )
                  else
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.inkPrimary,
                          width: 2,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// UP TO 4 SMALL AVATARS, EACH TUCKED UNDER THE LAST
class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.members});

  final List<Member> members;

  @override
  Widget build(BuildContext context) {
    const size = 22.0;
    const step = 15.0;
    final shown = members.take(4).toList();
    if (shown.isEmpty) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      width: size + (shown.length - 1) * step,
      height: size,
      child: Stack(
        children: [
          for (var index = 0; index < shown.length; index++)
            Positioned(
              left: index * step,
              child: BuddyAvatar(
                name: shown[index].name,
                colorName: shown[index].color,
                size: size,
              ),
            ),
        ],
      ),
    );
  }
}

// "Start new" AND "Join with code" AT THE BOTTOM
class _BottomChoice extends StatelessWidget {
  const _BottomChoice({
    required this.picture,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String picture;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: chunkyBox(color: color, radius: 18),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
            child: Row(
              children: [
                SvgPicture.asset(picture, width: 30, height: 30),
                const SizedBox(width: 8),
                Expanded(child: Text(label, style: AppText.label, maxLines: 2)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
