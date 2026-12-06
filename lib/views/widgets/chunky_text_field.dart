import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// A LABELLED TEXT BOX WITH THE 2 PX OUTLINE
// SHOWS THE HELPER TEXT, OR THE ERROR IN RED WHEN THERE IS ONE
class ChunkyTextField extends StatelessWidget {
  const ChunkyTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.helper,
    this.error,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helper;
  final String? error;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  // ROUNDED OUTLINE IN THE GIVEN COLOR
  OutlineInputBorder _outline(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasError = error != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // LABEL
        Text(label, style: AppText.label),
        const SizedBox(height: 8),

        // TEXT BOX
        TextField(
          controller: controller,
          autofocus: autofocus,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          cursorColor: AppColors.brandPrimary,
          // KEEP THE HELPER OR ERROR LINE IN VIEW ABOVE THE KEYBOARD
          scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 64),
          style: AppText.bodyL,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppText.bodyL.copyWith(color: AppColors.inkTertiary),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            enabledBorder: _outline(
              hasError ? AppColors.freshUrgent : AppColors.inkPrimary,
              2,
            ),
            focusedBorder: _outline(
              hasError ? AppColors.freshUrgent : AppColors.brandPrimary,
              2.5,
            ),
          ),
        ),
        const SizedBox(height: 8),

        // HELPER TEXT OR ERROR
        if (hasError)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 16,
                color: AppColors.freshUrgentInk,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  error!,
                  style: AppText.caption.copyWith(
                    color: AppColors.freshUrgentInk,
                  ),
                ),
              ),
            ],
          )
        else if (helper != null)
          Text(helper!, style: AppText.caption),
      ],
    );
  }
}
