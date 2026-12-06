import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/round_icon_button.dart';
import '../widgets/step_progress.dart';

// THE LAYOUT SHARED BY EVERY SETUP SCREEN:
// BACK BUTTON, "Step N of 3", TITLE, CONTENT, AND A BUTTON PINNED AT THE BOTTOM
class SetupPage extends StatelessWidget {
  const SetupPage({
    super.key,
    required this.step,
    required this.title,
    this.subtitle,
    this.showBackButton = true,
    this.centerText = false,
    this.header,
    this.content = const [],
    this.bottomButton,
  });

  final int? step; // 1, 2 OR 3, OR NULL TO HIDE THE STEP BAR
  final String title;
  final String? subtitle;
  final bool showBackButton;
  final bool centerText;
  final Widget? header; // SHOWN BETWEEN THE STEP BAR AND THE TITLE
  final List<Widget> content; // THE SCREEN'S OWN WIDGETS
  final Widget? bottomButton;

  @override
  Widget build(BuildContext context) {
    final textAlign = centerText ? TextAlign.center : TextAlign.start;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1 - CONTENT THAT SCROLLS ON SMALL PHONES
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  24,
                  showBackButton ? 8 : 20,
                  24,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // BACK BUTTON
                    if (showBackButton) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: RoundIconButton(
                          icon: Icons.chevron_left_rounded,
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // STEP BAR (NOT WHEN ADDING ANOTHER HOUSEHOLD)
                    if (step != null) ...[
                      StepProgress(done: step!, label: 'Step $step of 3'),
                      const SizedBox(height: 28),
                    ],

                    // OPTIONAL HEADER
                    if (header != null) ...[
                      Align(
                        alignment: centerText
                            ? Alignment.center
                            : Alignment.centerLeft,
                        child: header,
                      ),
                      const SizedBox(height: 28),
                    ],

                    // TITLE AND SUBTITLE
                    Text(title, style: AppText.titleL, textAlign: textAlign),
                    if (subtitle != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        subtitle!,
                        textAlign: textAlign,
                        style: AppText.bodyL.copyWith(
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 28),

                    // THE SCREEN'S OWN CONTENT
                    ...content,
                  ],
                ),
              ),
            ),

            // 2 - THE MAIN BUTTON STAYS AT THE BOTTOM (ABOVE THE KEYBOARD)
            if (bottomButton != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: bottomButton,
              ),
          ],
        ),
      ),
    );
  }
}
