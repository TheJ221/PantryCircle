import 'package:flutter/material.dart';

import '../../app_routes.dart';
import '../../controllers/setup_controller.dart';
import '../widgets/chunky_button.dart';
import '../widgets/chunky_text_field.dart';
import 'setup_page.dart';

// 03 NAME HOUSEHOLD: TYPE A NAME, THEN CREATE IT
class NameHouseholdScreen extends StatefulWidget {
  const NameHouseholdScreen({super.key, required this.setup});

  final SetupController setup;

  @override
  State<NameHouseholdScreen> createState() => _NameHouseholdScreenState();
}

class _NameHouseholdScreenState extends State<NameHouseholdScreen> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // FIRST SETUP, OR ANOTHER HOUSEHOLD FROM INSIDE THE APP?
    widget.setup.startSetup();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // 1 - PRESS "Create household"
  Future<void> _createHousehold() async {
    final navigator = Navigator.of(context);

    // 2 - THE CONTROLLER CHECKS THE NAME AND SAVES IT
    final created = await widget.setup.createHousehold(_nameController.text);

    // 3 - ON SUCCESS, SHOW THE INVITE CODE (NO GOING BACK TO SETUP)
    if (created) {
      navigator.pushNamedAndRemoveUntil(
        AppRoutes.householdReady,
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.setup,
      builder: (context, child) {
        return SetupPage(
          step: widget.setup.addingAnother ? null : 2,
          title: 'Name your household',
          subtitle: 'Pick something everyone will recognise.',
          content: [
            ChunkyTextField(
              label: 'Household name',
              controller: _nameController,
              hint: 'e.g. Unit 3B',
              helper: 'You can change this later.',
              error: widget.setup.nameError,
              autofocus: true,
              onChanged: (text) => widget.setup.nameChanged(),
              onSubmitted: (text) => _createHousehold(),
            ),
          ],
          bottomButton: ChunkyButton(
            label: 'Create household',
            fullWidth: true,
            isBusy: widget.setup.isBusy,
            onPressed: _createHousehold,
          ),
        );
      },
    );
  }
}
