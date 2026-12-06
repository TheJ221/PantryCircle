import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'code_boxes.dart';
import 'chunky_button.dart';

// THE WHITE CARD WITH THE INVITE CODE, AND COPY AND SHARE BUTTONS
class InviteCard extends StatelessWidget {
  const InviteCard({
    super.key,
    required this.householdName,
    required this.inviteCode,
  });

  final String householdName;
  final String inviteCode;

  // COPY THE CODE AND SAY SO
  Future<void> _copyCode(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: inviteCode));
    messenger.showSnackBar(
      SnackBar(content: Text('Copied $inviteCode. Send it to your roommates.')),
    );
  }

  // OPEN THE PHONE'S SHARE SHEET (MESSENGER, SMS, ...)
  Future<void> _shareCode() async {
    await SharePlus.instance.share(
      ShareParams(
        text:
            'Join "$householdName" on PantryCircle so we can share one '
            'kitchen list. Our invite code is $inviteCode',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.inkPrimary, width: 2),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          // TITLE
          Text(
            'INVITE CODE',
            style: AppText.micro.copyWith(color: AppColors.inkTertiary),
          ),
          const SizedBox(height: 16),

          // THE CODE
          CodeBoxes(code: inviteCode),
          const SizedBox(height: 16),

          // COPY AND SHARE
          Row(
            children: [
              Expanded(
                child: ChunkyButton(
                  label: 'Copy code',
                  style: ChunkyButtonStyle.soft,
                  large: false,
                  fullWidth: true,
                  leading: const Icon(
                    Icons.copy_rounded,
                    size: 18,
                    color: AppColors.brandInk,
                  ),
                  onPressed: () => _copyCode(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChunkyButton(
                  label: 'Share',
                  style: ChunkyButtonStyle.soft,
                  large: false,
                  fullWidth: true,
                  leading: const Icon(
                    Icons.share_rounded,
                    size: 18,
                    color: AppColors.brandInk,
                  ),
                  onPressed: _shareCode,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
