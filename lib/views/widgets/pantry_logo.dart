import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_text.dart';

// THE HAPPY BUDDY WITH THE "PantryCircle" WORDMARK
class PantryLogo extends StatelessWidget {
  const PantryLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset('assets/buddy/happy.svg', height: 34),
        const SizedBox(width: 9),
        Text('PantryCircle', style: AppText.wordmark),
      ],
    );
  }
}
