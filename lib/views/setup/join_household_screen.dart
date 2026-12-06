import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_routes.dart';
import '../../controllers/setup_controller.dart';
import '../../models/invite_code.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/chunky_button.dart';
import '../widgets/code_boxes.dart';
import '../widgets/invite_code_input.dart';
import 'setup_page.dart';

// 05-06 JOIN HOUSEHOLD: TYPE OR PASTE A CODE, SEE WHO IS IN, THEN JOIN
class JoinHouseholdScreen extends StatefulWidget {
  const JoinHouseholdScreen({super.key, required this.setup});

  final SetupController setup;

  @override
  State<JoinHouseholdScreen> createState() => _JoinHouseholdScreenState();
}

class _JoinHouseholdScreenState extends State<JoinHouseholdScreen> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // START FRESH EVERY TIME THE SCREEN OPENS
    widget.setup.clearJoin();
    widget.setup.startSetup();
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  // PASTE A CODE A ROOMMATE SENT
  Future<void> _pasteCode() async {
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    final pastedCode = InviteCode.clean(clipboard?.text ?? '');
    _codeController.text = pastedCode;
    widget.setup.codeChanged(pastedCode);
  }

  // 1 - PRESS "Join Unit 3B"
  Future<void> _join() async {
    final navigator = Navigator.of(context);

    // 2 - THE CONTROLLER ADDS THE USER TO THE HOUSEHOLD
    final joined = await widget.setup.joinFoundHousehold();

    // 3 - GO TO THE SHARED KITCHEN
    if (joined) {
      navigator.pushNamedAndRemoveUntil(AppRoutes.kitchen, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.setup,
      builder: (context, child) {
        final setup = widget.setup;
        final found = setup.joinStep == JoinStep.found;

        // 1 - BOXES TURN GREEN WHEN FOUND, RED WHEN NOT
        var look = CodeBoxesLook.normal;
        if (found) {
          look = CodeBoxesLook.success;
        }
        if (setup.joinStep == JoinStep.notFound) {
          look = CodeBoxesLook.error;
        }

        // 2 - THE BUTTON SAYS WHICH HOUSEHOLD YOU ARE JOINING
        var buttonLabel = 'Join household';
        if (found) {
          buttonLabel = 'Join ${setup.foundHousehold!.name}';
        }

        return SetupPage(
          step: setup.addingAnother ? null : 2,
          title: 'Join a household',
          subtitle:
              'Ask a roommate for their invite code. They’ll find it in the '
              'Household tab.',
          content: [
            Text('Invite code', style: AppText.label),
            const SizedBox(height: 10),
            InviteCodeInput(
              controller: _codeController,
              look: look,
              onChanged: setup.codeChanged,
            ),
            const SizedBox(height: 10),
            _JoinMessage(step: setup.joinStep, message: setup.joinMessage),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: ChunkyButton(
                label: 'Paste from clipboard',
                style: ChunkyButtonStyle.ghost,
                large: false,
                leading: const Icon(
                  Icons.content_paste_rounded,
                  size: 18,
                  color: AppColors.brandPrimary,
                ),
                onPressed: _pasteCode,
              ),
            ),
          ],
          bottomButton: ChunkyButton(
            label: buttonLabel,
            fullWidth: true,
            isBusy: setup.isBusy,
            onPressed: found ? _join : null,
          ),
        );
      },
    );
  }
}

// THE LINE UNDER THE BOXES: RED WHEN NOT FOUND, GREEN WHEN FOUND
class _JoinMessage extends StatelessWidget {
  const _JoinMessage({required this.step, required this.message});

  final JoinStep step;
  final String message;

  @override
  Widget build(BuildContext context) {
    // 1 - PICK THE ICON AND COLOR FOR THIS STEP
    Widget? icon;
    var color = AppColors.inkSecondary;
    switch (step) {
      case JoinStep.typing:
        break;
      case JoinStep.checking:
        icon = const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.inkSecondary,
          ),
        );
      case JoinStep.notFound:
      case JoinStep.failed:
        color = AppColors.freshUrgentInk;
        icon = Icon(Icons.error_outline_rounded, size: 18, color: color);
      case JoinStep.found:
        color = AppColors.freshOkInk;
        icon = Icon(Icons.check_circle_outline_rounded, size: 18, color: color);
    }

    // 2 - FADE BETWEEN MESSAGES
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: message.isEmpty
          ? const SizedBox(height: 18, width: double.infinity)
          : Row(
              key: ValueKey(message),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icon != null) ...[icon, const SizedBox(width: 8)],
                Expanded(
                  child: Text(
                    message,
                    style: AppText.caption.copyWith(color: color),
                  ),
                ),
              ],
            ),
    );
  }
}
