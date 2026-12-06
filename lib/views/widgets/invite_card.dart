import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'code_boxes.dart';
import 'chunky_button.dart';

// THE WHITE CARD WITH THE INVITE CODE, AND COPY AND SHARE BUTTONS
class InviteCard extends StatefulWidget {
  const InviteCard({
    super.key,
    required this.householdName,
    required this.inviteCode,
    this.header,
  });

  final String householdName;
  final String inviteCode;
  final Widget?
  header; // HOUSEHOLD TAB: THE NAME AND "3 buddies · since Oct 26"

  @override
  State<InviteCard> createState() => _InviteCardState();
}

class _InviteCardState extends State<InviteCard> {
  bool _justCopied = false;
  Timer? _copiedTimer;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  // COPY THE CODE AND SAY SO ON THE BUTTON
  // (A SNACKBAR WOULD BE HIDDEN BEHIND THE INVITE SHEET)
  Future<void> _copyCode() async {
    // 1 - PUT THE CODE ON THE CLIPBOARD
    await Clipboard.setData(ClipboardData(text: widget.inviteCode));
    if (!mounted) {
      return;
    }

    // 2 - THE BUTTON SAYS "Copied!" FOR 2 SECONDS
    setState(() => _justCopied = true);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _justCopied = false);
      }
    });
  }

  // OPEN THE PHONE'S SHARE SHEET (MESSENGER, SMS, ...)
  Future<void> _shareCode() async {
    await SharePlus.instance.share(
      ShareParams(
        text:
            'Join "${widget.householdName}" on PantryCircle so we can share '
            'one kitchen list. Our invite code is ${widget.inviteCode}',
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
          // THE HOUSEHOLD, WHEN THE CARD SHOWS ONE
          if (widget.header != null) ...[
            widget.header!,
            const SizedBox(height: 14),
            const Divider(
              height: 2,
              thickness: 1.5,
              color: AppColors.lineSubtle,
            ),
            const SizedBox(height: 14),
          ],

          // TITLE
          Text(
            'INVITE CODE',
            style: AppText.micro.copyWith(color: AppColors.inkTertiary),
          ),
          const SizedBox(height: 16),

          // THE CODE
          CodeBoxes(code: widget.inviteCode),
          const SizedBox(height: 16),

          // COPY AND SHARE
          Row(
            children: [
              Expanded(
                child: ChunkyButton(
                  label: _justCopied ? 'Copied!' : 'Copy code',
                  style: ChunkyButtonStyle.soft,
                  large: false,
                  fullWidth: true,
                  leading: Icon(
                    _justCopied ? Icons.check_rounded : Icons.copy_rounded,
                    size: 18,
                    color: AppColors.brandInk,
                  ),
                  onPressed: _copyCode,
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
