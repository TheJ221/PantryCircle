import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// THE DARK MESSAGE AT THE BOTTOM, FOR EXAMPLE
// "Milk is low, so it's on Shopping now   Undo"
void showUndoSnackBar(
  ScaffoldMessengerState messenger, {
  required String message,
  VoidCallback? onUndo,
}) {
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Row(
        children: [
          // GREEN TICK
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: AppColors.freshOk,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 16,
              color: AppColors.surface,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: AppText.bodyM.copyWith(color: AppColors.surface),
            ),
          ),
        ],
      ),
      action: onUndo == null
          ? null
          : SnackBarAction(
              label: 'Undo',
              textColor: AppColors.brandSoft,
              onPressed: onUndo,
            ),
    ),
  );
}
