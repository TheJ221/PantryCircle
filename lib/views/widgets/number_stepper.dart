import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/item_validation.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// − 3 left +
// TAP THE NUMBER TO TYPE IT. THE VALUE IS TEXT, SO AN EMPTY BOX CAN SHOW AN ERROR
class NumberStepper extends StatefulWidget {
  const NumberStepper({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.large = false,
    this.hasError = false,
    this.unit = 'left',
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String label; // "Quantity", READ OUT BY SCREEN READERS
  final bool large; // THE BIG ONE ON THE ITEM SHEET
  final bool hasError;
  final String unit; // THE WORD UNDER THE NUMBER: "left" OR "in total"

  @override
  State<NumberStepper> createState() => _NumberStepperState();
}

class _NumberStepperState extends State<NumberStepper> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    // LEAVING THE BOX GOES BACK TO SHOWING THE NUMBER
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus && _isTyping) {
        setState(() => _isTyping = false);
      }
    });
  }

  @override
  void didUpdateWidget(NumberStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    // − OR + WHILE TYPING: SHOW THE NEW NUMBER IN THE BOX
    if (_isTyping && _textController.text != widget.value) {
      _textController.text = widget.value;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // 1 - TAP THE NUMBER: TURN IT INTO A BOX WITH THE KEYPAD OPEN
  void _startTyping() {
    _textController.text = widget.value;
    _textController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.value.length,
    );
    setState(() => _isTyping = true);
    _focusNode.requestFocus();
  }

  // 2 - − AND + ADD OR TAKE AWAY ONE, STAYING BETWEEN 0 AND 999
  void _step(int change) {
    final current = int.tryParse(widget.value) ?? 0;
    final next = (current + change).clamp(
      ItemValidation.smallestNumber,
      ItemValidation.biggestNumber,
    );
    widget.onChanged('$next');
  }

  @override
  Widget build(BuildContext context) {
    final buttonSize = widget.large ? 52.0 : 36.0;
    final current = int.tryParse(widget.value);

    // 1 - THE NUMBER, OR THE BOX WHILE TYPING
    Widget number;
    if (_isTyping) {
      number = SizedBox(
        width: widget.large ? 72 : 48,
        child: TextField(
          controller: _textController,
          focusNode: _focusNode,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          style: widget.large ? AppText.numberL : AppText.titleM,
          cursorColor: AppColors.brandPrimary,
          onChanged: widget.onChanged,
          onSubmitted: (text) => _focusNode.unfocus(),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 4),
            enabledBorder: _boxOutline(AppColors.brandPrimary),
            focusedBorder: _boxOutline(AppColors.brandPrimary),
          ),
        ),
      );
    } else {
      final shownNumber = widget.value.isEmpty ? '–' : widget.value;
      final numberText = Text(
        shownNumber,
        style: widget.large ? AppText.numberL : AppText.titleM,
      );
      final unitText = Text(widget.unit, style: AppText.caption);
      number = Semantics(
        button: true,
        label: '${widget.label}: $shownNumber. Tap to type a number',
        excludeSemantics: true,
        child: InkWell(
          onTap: _startTyping,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: widget.large
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [numberText, unitText],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [numberText, const SizedBox(width: 4), unitText],
                  ),
          ),
        ),
      );
    }

    // 2 - − NUMBER + IN AN OUTLINED BOX
    return Container(
      height: widget.large ? 72 : 52,
      padding: EdgeInsets.symmetric(horizontal: widget.large ? 10 : 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(widget.large ? 20 : 16),
        border: Border.all(
          color: widget.hasError ? AppColors.freshUrgent : AppColors.inkPrimary,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          _StepButton(
            icon: Icons.remove_rounded,
            size: buttonSize,
            isPlus: false,
            tooltip: 'One less',
            onPressed: current == null || current <= 0 ? null : () => _step(-1),
          ),
          Expanded(child: Center(child: number)),
          _StepButton(
            icon: Icons.add_rounded,
            size: buttonSize,
            isPlus: true,
            tooltip: 'One more',
            onPressed: current != null && current >= 999
                ? null
                : () => _step(1),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _boxOutline(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color, width: 2),
    );
  }
}

// THE ROUND − (MINT) AND + (BLUE) BUTTONS
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.size,
    required this.isPlus,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final double size;
  final bool isPlus;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Opacity(
        opacity: onPressed == null ? 0.4 : 1,
        child: Material(
          color: isPlus ? AppColors.brandPrimary : AppColors.sunken,
          shape: const CircleBorder(
            side: BorderSide(color: AppColors.inkPrimary, width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(
                icon,
                size: size * 0.45,
                color: isPlus ? AppColors.surface : AppColors.inkPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
