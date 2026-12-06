import 'package:flutter/material.dart';

import '../../app_routes.dart';
import '../../controllers/session_controller.dart';
import '../theme/app_text.dart';
import '../widgets/buddy_bubble.dart';
import '../widgets/chunky_button.dart';
import '../widgets/invite_card.dart';

// 24 HOUSEHOLD: THE INVITE CODE AND SIGN OUT
// (M5 ADDS THE BUDDIES LIST, LEAVING AND SWITCHING HOUSEHOLDS)
class HouseholdScreen extends StatelessWidget {
  const HouseholdScreen({super.key, required this.session});

  final SessionController session;

  // SIGN OUT AND GO BACK TO WELCOME
  Future<void> _signOut(BuildContext context) async {
    final navigator = Navigator.of(context);
    await session.signOut();
    navigator.pushNamedAndRemoveUntil(AppRoutes.welcome, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, child) {
        final household = session.household;
        if (household == null) {
          return const SizedBox.shrink();
        }

        final buddyWord = household.memberCount == 1 ? 'buddy' : 'buddies';
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
            children: [
              Text(household.name, style: AppText.titleS),
              const SizedBox(height: 4),
              Text('Household', style: AppText.display),
              const SizedBox(height: 14),
              BuddyBubble(
                mood: BuddyMood.happy,
                message: '${household.memberCount} $buddyWord in here',
                subMessage: 'Share the code to add more.',
              ),
              const SizedBox(height: 20),
              InviteCard(
                householdName: household.name,
                inviteCode: household.inviteCode,
              ),
              const SizedBox(height: 24),
              ChunkyButton(
                label: 'Sign out',
                style: ChunkyButtonStyle.outline,
                fullWidth: true,
                leading: const Icon(Icons.logout_rounded, size: 20),
                onPressed: () => _signOut(context),
              ),
            ],
          ),
        );
      },
    );
  }
}
