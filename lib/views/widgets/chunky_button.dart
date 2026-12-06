import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// THE 5 BUTTON LOOKS FROM THE FIGMA "Button" COMPONENT
enum ChunkyButtonStyle { primary, soft, outline, ghost, danger }

// A ROUND PILL BUTTON WITH THE 2 PX INK OUTLINE
// onPressed = null MAKES IT FADED AND UNTAPPABLE
class ChunkyButton extends StatelessWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = ChunkyButtonStyle.primary,
    this.large = true,
    this.fullWidth = false,
    this.leading,
    this.isBusy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final ChunkyButtonStyle style;
  final bool large; // 56 TALL, OR 44 WHEN FALSE
  final bool fullWidth;
  final Widget? leading; // AN ICON OR PICTURE BEFORE THE LABEL
  final bool isBusy; // SHOWS A SPINNER WHILE SAVING

  Color get _backgroundColor {
    switch (style) {
      case ChunkyButtonStyle.primary:
        return AppColors.brandPrimary;
      case ChunkyButtonStyle.soft:
        return AppColors.brandSoft;
      case ChunkyButtonStyle.outline:
        return AppColors.surface;
      case ChunkyButtonStyle.ghost:
        return Colors.transparent;
      case ChunkyButtonStyle.danger:
        return AppColors.freshUrgentSoft;
    }
  }

  Color get _textColor {
    switch (style) {
      case ChunkyButtonStyle.primary:
        return AppColors.surface;
      case ChunkyButtonStyle.soft:
        return AppColors.brandInk;
      case ChunkyButtonStyle.outline:
        return AppColors.inkPrimary;
      case ChunkyButtonStyle.ghost:
        return AppColors.brandPrimary;
      case ChunkyButtonStyle.danger:
        return AppColors.freshUrgentInk;
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1 - SHAPE: A PILL, OUTLINED UNLESS IT IS A GHOST BUTTON
    final outline = style == ChunkyButtonStyle.ghost
        ? BorderSide.none
        : const BorderSide(color: AppColors.inkPrimary, width: 2);
    final shape = StadiumBorder(side: outline);

    // 2 - WHAT SITS INSIDE: SPINNER OR LEADING PICTURE, THEN THE LABEL
    final labelStyle = (large ? AppText.bodyStrong : AppText.label).copyWith(
      color: _textColor,
    );
    Widget? beforeLabel = leading;
    if (isBusy) {
      beforeLabel = SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: _textColor),
      );
    }
    final content = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (beforeLabel != null) ...[beforeLabel, const SizedBox(width: 8)],
        // WITH BIG SYSTEM TEXT, THE LABEL SHRINKS A LITTLE INSTEAD OF
        // BEING CUT OFF ("Copy c...")
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: labelStyle, maxLines: 1),
          ),
        ),
      ],
    );

    // 3 - FULL WIDTH BUTTONS CENTER THEIR LABEL, SO THEY NEED LESS SIDE PADDING
    //     (KEEPS "Copy code" READABLE WHEN TWO BUTTONS SHARE A SMALL ROW)
    var sidePadding = large ? 24.0 : 18.0;
    if (fullWidth) {
      sidePadding = 12;
    }

    // 4 - THE TAPPABLE PILL, FADED WHEN IT CAN'T BE PRESSED
    final canPress = onPressed != null && !isBusy;
    return AnimatedOpacity(
      opacity: onPressed == null ? 0.45 : 1,
      duration: const Duration(milliseconds: 150),
      child: Material(
        color: _backgroundColor,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: canPress ? onPressed : null,
          child: Container(
            height: large ? 56 : 44,
            padding: EdgeInsets.symmetric(horizontal: sidePadding),
            child: content,
          ),
        ),
      ),
    );
  }
}
