import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../controllers/item_form_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/category_picker.dart';
import '../widgets/chunky_button.dart';
import '../widgets/chunky_text_field.dart';
import '../widgets/number_stepper.dart';
import '../widgets/round_icon_button.dart';
import '../widgets/storage_picker.dart';
import 'expiry_calendar_sheet.dart';

// 13-16 ADD ITEM AND EDIT ITEM (CREATE AND UPDATE IN CRUD)
// NAME, CATEGORY, FRIDGE OR PANTRY, QUANTITY, RESTOCK AT AND EXPIRY DATE
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, required this.form});

  final ItemFormController form;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.form.nameText);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // CLOSE THE KEYBOARD BY UNFOCUSING THE FIELD ITSELF, SO THE PAGE FORGETS IT
  // (OTHERWISE CLOSING THE CALENDAR PUTS THE CURSOR BACK IN "Name")
  void _closeKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  // 1 - TAP THE DATE BUTTON: OPEN THE CALENDAR SHEET
  Future<void> _pickExpiryDate() async {
    _closeKeyboard();
    final form = widget.form;
    final choice = await showExpiryCalendarSheet(
      context,
      date: form.expiryDate,
      noDate: form.noExpiryDate,
    );
    if (choice != null) {
      form.expiryChanged(choice.date, choice.noDate);
    }
  }

  // 2 - SAVE: THE CONTROLLER CHECKS THE FORM, THEN SAVES IT
  void _save() {
    _closeKeyboard();
    final savedName = widget.form.save();

    // 3 - BACK TO THE KITCHEN WITH THE NAME, SO IT CAN SAY "Milk added"
    if (savedName != null) {
      Navigator.of(context).pop(savedName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.form,
      builder: (context, child) {
        final form = widget.form;

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                // TOP BAR: CLOSE AND TITLE
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Row(
                    children: [
                      RoundIconButton(
                        icon: Icons.close_rounded,
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Expanded(
                        child: Text(
                          form.title,
                          textAlign: TextAlign.center,
                          style: AppText.titleS,
                        ),
                      ),
                      const SizedBox(width: 44),
                    ],
                  ),
                ),

                // THE FORM, SCROLLING ON SMALL PHONES
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    children: [
                      // NAME
                      ChunkyTextField(
                        label: 'Name',
                        controller: _nameController,
                        hint: 'e.g. Milk, Eggs, Rice',
                        error: form.nameError,
                        autofocus: !form.isEditing,
                        onChanged: form.nameChanged,
                      ),
                      const SizedBox(height: 18),

                      // CATEGORY
                      Text('Category', style: AppText.label),
                      const SizedBox(height: 8),
                      CategoryPicker(
                        selected: form.category,
                        hasError: form.categoryError != null,
                        onChanged: (category) {
                          _closeKeyboard();
                          form.categoryChanged(category);
                        },
                      ),
                      _ErrorLine(message: form.categoryError),
                      const SizedBox(height: 18),

                      // STORAGE
                      Text('Storage', style: AppText.label),
                      const SizedBox(height: 8),
                      StoragePicker(
                        selected: form.storage,
                        onChanged: form.storageChanged,
                      ),
                      const SizedBox(height: 18),

                      // QUANTITY AND RESTOCK AT, SIDE BY SIDE
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _NumberField(
                              label: 'Quantity',
                              value: form.quantityText,
                              error: form.quantityError,
                              onChanged: form.quantityChanged,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _NumberField(
                              label: 'Restock at',
                              value: form.restockAtText,
                              error: form.restockAtError,
                              onChanged: form.restockAtChanged,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _RestockHint(
                        hint: form.restockHint,
                        goesOnShoppingNow: form.goesOnShoppingNow,
                      ),
                      const SizedBox(height: 18),

                      // EXPIRY DATE
                      Text('Expiry date', style: AppText.label),
                      const SizedBox(height: 8),
                      _ExpiryButton(
                        date: form.expiryDate,
                        noDate: form.noExpiryDate,
                        hasError: form.expiryError != null,
                        onPressed: _pickExpiryDate,
                      ),
                      _ErrorLine(message: form.expiryError),
                    ],
                  ),
                ),

                // SAVE, PINNED AT THE BOTTOM
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  decoration: const BoxDecoration(
                    color: AppColors.canvas,
                    border: Border(
                      top: BorderSide(color: AppColors.inkPrimary, width: 2),
                    ),
                  ),
                  child: ChunkyButton(
                    label: form.saveLabel,
                    fullWidth: true,
                    onPressed: _save,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// "Quantity" ABOVE A STEPPER, WITH ITS ERROR UNDER IT
class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.value,
    required this.error,
    required this.onChanged,
  });

  final String label;
  final String value;
  final String? error;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label),
        const SizedBox(height: 8),
        NumberStepper(
          label: label,
          value: value,
          hasError: error != null,
          onChanged: onChanged,
        ),
        _ErrorLine(message: error),
      ],
    );
  }
}

// "Goes on Shopping when 1 is left", OR A LAVENDER BOX WHEN IT GOES THERE NOW
class _RestockHint extends StatelessWidget {
  const _RestockHint({required this.hint, required this.goesOnShoppingNow});

  final String? hint;
  final bool goesOnShoppingNow;

  @override
  Widget build(BuildContext context) {
    final text = hint;
    if (text == null) {
      return const SizedBox.shrink();
    }

    // 1 - THE QUIET LINE
    if (!goesOnShoppingNow) {
      return Row(
        children: [
          const Icon(
            Icons.shopping_cart_outlined,
            size: 16,
            color: AppColors.inkSecondary,
          ),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: AppText.caption)),
        ],
      );
    }

    // 2 - THE LAVENDER BOX: SAYS WHAT WILL HAPPEN BEFORE SAVING
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.brandSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.inkPrimary, width: 2),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_cart_outlined,
              size: 17,
              color: AppColors.brandInk,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppText.caption.copyWith(color: AppColors.brandInk),
            ),
          ),
        ],
      ),
    );
  }
}

// THE ONE BUTTON THAT OPENS THE CALENDAR
class _ExpiryButton extends StatelessWidget {
  const _ExpiryButton({
    required this.date,
    required this.noDate,
    required this.hasError,
    required this.onPressed,
  });

  final DateTime? date;
  final bool noDate;
  final bool hasError;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // 1 - WHAT THE BUTTON SAYS
    var text = 'Pick a date';
    var textColor = AppColors.inkTertiary;
    final chosen = date;
    if (noDate) {
      text = 'No expiry date';
      textColor = AppColors.inkPrimary;
    } else if (chosen != null) {
      text = DateFormat('EEE, MMM d, y').format(chosen);
      textColor = AppColors.inkPrimary;
    }

    // 2 - THE BUTTON
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: hasError ? AppColors.freshUrgent : AppColors.inkPrimary,
          width: 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.brandSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  noDate
                      ? Icons.all_inclusive_rounded
                      : Icons.calendar_today_rounded,
                  size: 18,
                  color: AppColors.brandPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: AppText.bodyStrong.copyWith(color: textColor),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.inkTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// A RED "(!) Pick a category" LINE, OR NOTHING
class _ErrorLine extends StatelessWidget {
  const _ErrorLine({required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 16,
            color: AppColors.freshUrgentInk,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: AppText.caption.copyWith(color: AppColors.freshUrgentInk),
            ),
          ),
        ],
      ),
    );
  }
}
