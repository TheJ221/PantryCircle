import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/chunky_box.dart';

// THE FLOATING PILL AT THE BOTTOM: KITCHEN, SHOPPING, HOUSEHOLD
class PantryNavBar extends StatelessWidget {
  const PantryNavBar({
    super.key,
    required this.selectedTab,
    required this.onTabPressed,
    this.shoppingCount = 0,
  });

  final int selectedTab; // 0 KITCHEN, 1 SHOPPING, 2 HOUSEHOLD
  final ValueChanged<int> onTabPressed;
  final int shoppingCount; // THE RED BADGE ON SHOPPING

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Container(
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: chunkyBox(radius: 30, floating: true),
          child: Row(
            children: [
              _NavTab(
                label: 'Kitchen',
                picture: 'assets/nav/kitchen.svg',
                isSelected: selectedTab == 0,
                onPressed: () => onTabPressed(0),
              ),
              _NavTab(
                label: 'Shopping',
                picture: 'assets/nav/shopping.svg',
                isSelected: selectedTab == 1,
                badgeCount: shoppingCount,
                onPressed: () => onTabPressed(1),
              ),
              _NavTab(
                label: 'Household',
                picture: 'assets/nav/household.svg',
                isSelected: selectedTab == 2,
                onPressed: () => onTabPressed(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ONE TAB: PICTURE IN A PILL (LAVENDER WHEN SELECTED) AND A LABEL
class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.label,
    required this.picture,
    required this.isSelected,
    required this.onPressed,
    this.badgeCount = 0,
  });

  final String label;
  final String picture;
  final bool isSelected;
  final VoidCallback onPressed;
  final int badgeCount;

  // MAKES THE PICTURE GREY WHEN THE TAB IS NOT SELECTED
  static const ColorFilter _greyPicture = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 0.45, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    // 1 - THE PICTURE, COLORED ONLY WHEN SELECTED
    Widget icon = SvgPicture.asset(picture, width: 28, height: 28);
    if (!isSelected) {
      icon = ColorFiltered(colorFilter: _greyPicture, child: icon);
    }

    // 2 - THE PILL BEHIND THE PICTURE, WITH THE SHOPPING BADGE ON TOP
    final indicator = Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 56,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.brandSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: isSelected ? AppColors.inkPrimary : Colors.transparent,
              width: 2,
            ),
          ),
          child: icon,
        ),
        // THE BADGE POPS IN, AND POPS AGAIN WHEN THE COUNT CHANGES
        Positioned(
          right: -4,
          top: -5,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            switchInCurve: Curves.easeOutBack,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: badgeCount > 0
                ? Container(
                    key: ValueKey(badgeCount),
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.freshUrgent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.inkPrimary, width: 2),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: AppText.micro.copyWith(
                        color: AppColors.surface,
                        fontSize: 11,
                        height: 1,
                      ),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey(0)),
          ),
        ),
      ],
    );

    // 3 - THE WHOLE TAB IS TAPPABLE
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(22),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              indicator,
              const SizedBox(height: 2),
              Text(
                label,
                style: AppText.caption.copyWith(
                  color: isSelected
                      ? AppColors.inkPrimary
                      : AppColors.inkTertiary,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
