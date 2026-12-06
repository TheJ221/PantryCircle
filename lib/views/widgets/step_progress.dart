import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// THE BARS AND "Step 2 of 3" AT THE TOP OF EVERY SETUP SCREEN
// ALSO USED FOR "1 of 3 done" ON THE GETTING STARTED CARD
class StepProgress extends StatelessWidget {
  const StepProgress({
    super.key,
    required this.done,
    this.total = 3,
    required this.label,
  });

  final int done; // HOW MANY BARS ARE FILLED IN
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    // 1 - ONE BAR PER STEP, BLUE WHEN DONE
    final bars = <Widget>[];
    for (var index = 0; index < total; index++) {
      if (index > 0) {
        bars.add(const SizedBox(width: 6));
      }
      bars.add(
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 4,
            decoration: BoxDecoration(
              color: index < done
                  ? AppColors.brandPrimary
                  : AppColors.lineSubtle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      );
    }

    // 2 - THE BARS WITH THE LABEL UNDER THEM
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: bars),
        const SizedBox(height: 8),
        Text(label, style: AppText.caption),
      ],
    );
  }
}
