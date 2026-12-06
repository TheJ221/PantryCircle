import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

// ON A WIDE SCREEN (A LAPTOP BROWSER), THE APP STAYS PHONE-SIZED IN THE
// MIDDLE, WITH A SOFT GREEN BACKGROUND ON BOTH SIDES. ON A PHONE IT DOES NOTHING
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  static const double widest = 480; // A BIG PHONE

  @override
  Widget build(BuildContext context) {
    // 1 - NARROW ENOUGH: SHOW THE APP AS IT IS
    final media = MediaQuery.of(context);
    if (media.size.width <= widest) {
      return child;
    }

    // 2 - WIDE: A PHONE-WIDTH COLUMN WITH AN INK LINE ON EACH SIDE.
    //     THE SCREENS INSIDE ARE TOLD THE SCREEN IS ONLY THIS WIDE
    return ColoredBox(
      color: AppColors.freshOkSoft,
      child: Center(
        child: Container(
          width: widest,
          decoration: const BoxDecoration(
            border: Border.symmetric(
              vertical: BorderSide(color: AppColors.inkPrimary, width: 2),
            ),
          ),
          child: ClipRect(
            child: MediaQuery(
              data: media.copyWith(size: Size(widest, media.size.height)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
