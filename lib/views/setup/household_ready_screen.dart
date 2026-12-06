import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app_routes.dart';
import '../../controllers/session_controller.dart';
import '../../controllers/setup_controller.dart';
import '../widgets/buddy_bubble.dart';
import '../widgets/chunky_button.dart';
import '../widgets/invite_card.dart';
import 'setup_page.dart';

// 04 HOUSEHOLD READY: THE NEW INVITE CODE, READY TO SHARE
class HouseholdReadyScreen extends StatelessWidget {
  const HouseholdReadyScreen({
    super.key,
    required this.session,
    required this.setup,
  });

  final SessionController session;
  final SetupController setup; // ONLY TO KNOW IF THIS WAS AN EXTRA HOUSEHOLD

  @override
  Widget build(BuildContext context) {
    final household = session.household!;

    // SHORT PHONES (UNDER 700 DP TALL) GET A SMALLER BUDDY,
    // SO COPY AND SHARE ARE VISIBLE WITHOUT SCROLLING
    final isShortPhone = MediaQuery.sizeOf(context).height < 700;
    final buddyHeight = isShortPhone ? 84.0 : 127.0;

    return SetupPage(
      step: setup.addingAnother ? null : 3,
      showBackButton: false,
      centerText: true,
      header: SvgPicture.asset(BuddyMood.excited.picture, height: buddyHeight),
      title: '${household.name} is ready!',
      subtitle: 'Invite your roommates with this code.',
      content: [
        InviteCard(
          householdName: household.name,
          inviteCode: household.inviteCode,
        ),
      ],
      bottomButton: ChunkyButton(
        label: 'Go to my kitchen',
        fullWidth: true,
        onPressed: () {
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil(AppRoutes.kitchen, (route) => false);
        },
      ),
    );
  }
}
