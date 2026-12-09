import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../controllers/kitchen_controller.dart';
import '../../controllers/session_controller.dart';
import '../../models/pantry_item.dart';
import '../../models/storage_place.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/chunky_box.dart';
import '../widgets/buddy_bubble.dart';
import '../widgets/chunky_button.dart';
import '../widgets/empty_picture.dart';
import '../widgets/glance_cards.dart';
import '../widgets/invite_card.dart';
import '../widgets/item_row.dart';
import '../widgets/step_progress.dart';
import '../widgets/undo_snack_bar.dart';
import 'item_sheet.dart';

// 08 KITCHEN: THE BUDDY, THE GLANCE CARDS, SEARCH, FILTER CHIPS AND THE LIVE ITEM LIST
// (READ IN CRUD). AN EMPTY KITCHEN SHOWS THE "Set up your kitchen" CARD
class KitchenScreen extends StatelessWidget {
  const KitchenScreen({
    super.key,
    required this.session,
    required this.kitchen,
    required this.onAddItem,
    required this.onEditItem,
    required this.onOpenUseSoon,
    required this.onOpenShopping,
    required this.onOpenHousehold,
    required this.header,
  });

  final SessionController session;
  final KitchenController kitchen;
  final VoidCallback onAddItem;
  final ValueChanged<PantryItem> onEditItem;
  final VoidCallback onOpenUseSoon;
  final VoidCallback onOpenShopping;
  final VoidCallback onOpenHousehold;
  final Widget header; // "Unit 3B ▾" AND THE BELL

  // OPEN THE INVITE CODE IN A SHEET FROM THE BOTTOM
  void _showInviteSheet(BuildContext context) {
    final household = session.household!;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.canvas,
      showDragHandle: true,
      // LET THE SHEET BE AS TALL AS ITS CONTENT (SMALL PHONES NEED THIS)
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Invite roommates', style: AppText.titleL),
                const SizedBox(height: 6),
                Text(
                  'They join with this code from their own phone.',
                  style: AppText.bodyL.copyWith(color: AppColors.inkSecondary),
                ),
                const SizedBox(height: 20),
                InviteCard(
                  householdName: household.name,
                  inviteCode: household.inviteCode,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // "Skip" HIDES THE SET UP CARD, WITH A WAY TO UNDO IT
  void _skipSetup(BuildContext context) {
    session.setHidesKitchenSetup(true);
    showUndoSnackBar(
      ScaffoldMessenger.of(context),
      message:
          'Setup hidden. You can invite roommates any time from Household.',
      onUndo: () => session.setHidesKitchenSetup(false),
    );
  }

  // TAP AN ITEM: OPEN ITS SHEET
  void _openItem(BuildContext context, PantryItem item) {
    showItemSheet(
      context,
      kitchen: kitchen,
      itemId: item.id,
      onEdit: onEditItem,
    );
  }

  // 1 - TAKE ONE FROM A KITCHEN ROW, WITH A WAY TO UNDO IT
  void _takeOne(BuildContext context, PantryItem item) {
    final newQuantity = item.quantity - 1;
    final wentOnShopping = kitchen.changeQuantity(item, newQuantity);
    final String message;
    if (newQuantity == 0) {
      message = '${item.name} is used up, so it’s on Shopping now';
    } else if (wentOnShopping) {
      message = '${item.name} is low, so it’s on Shopping now';
    } else {
      message = '${item.name} now has $newQuantity left';
    }
    showUndoSnackBar(
      ScaffoldMessenger.of(context),
      message: message,
      onUndo: () => kitchen.putBack(item),
    );
  }

  // WHAT THE BUDDY SAYS, FROM THE LIVE LIST
  BuddyBubble _buddy(bool showSetup) {
    // 0 - OFFLINE: SAY THAT CHANGES ARE SAFE ON THE PHONE
    if (kitchen.isOffline) {
      return BuddyBubble(
        mood: BuddyMood.worried,
        message: 'We’re offline right now.',
        subMessage: 'Your changes stay on this phone and sync later.',
        actionLabel: 'Try again now',
        onAction: kitchen.tryToReconnect,
      );
    }

    // 1 - EMPTY KITCHEN
    if (kitchen.isEmpty) {
      if (showSetup) {
        return const BuddyBubble(
          mood: BuddyMood.excited,
          message: 'Hi! I’m your fridge buddy.',
          subMessage: 'Let’s fill up your kitchen together.',
        );
      }
      return const BuddyBubble(
        mood: BuddyMood.happy,
        message: 'Your kitchen is empty.',
        subMessage: 'Add your first item whenever you’re ready.',
      );
    }

    // 2 - THE SYNC LINE UNDER EVERY MESSAGE
    var syncLine = 'Everyone’s synced';
    if (kitchen.waitingToSync) {
      syncLine = 'Saved on this phone · syncing soon';
    }

    // 3 - POINT AT THE ITEM CLOSEST TO EXPIRING
    final urgent = kitchen.mostUrgentItem;
    if (urgent == null) {
      return BuddyBubble(
        mood: BuddyMood.sleepy,
        message: 'All quiet. Nothing is about to expire.',
        subMessage: syncLine,
      );
    }
    final days = urgent.daysLeft!;
    var when = 'today';
    if (days < 0) {
      when = 'soon, it’s past its date';
    } else if (days == 1) {
      when = 'by tomorrow';
    } else if (days > 1) {
      when = 'within $days days';
    }
    return BuddyBubble(
      mood: BuddyMood.happy,
      message: 'Psst! ${urgent.name} needs using $when.',
      subMessage: syncLine,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([session, kitchen]),
      builder: (context, child) {
        // SIGNED OUT, OR JUST LEFT THE LAST HOUSEHOLD: THE APP IS LEAVING
        final household = session.household;
        final user = session.user;
        if (household == null || user == null) {
          return const SizedBox.shrink();
        }
        final showSetup = !user.hidesKitchenSetup;
        final showTips = !user.seenKitchenTips;
        final buddy = _buddy(showSetup);

        // 1 - THE TOP: HOUSEHOLD SWITCHER AND BELL, TITLE, THE BUDDY AND TIPS
        final children = <Widget>[
          header,
          Text('Kitchen', style: AppText.display),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(key: ValueKey(buddy.message), child: buddy),
          ),
          const SizedBox(height: 20),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: showTips
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: _TipsCard(
                      onGotIt: () => session.setSeenKitchenTips(true),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ];

        // 2 - STILL LOADING: A SPINNER
        if (kitchen.isLoading) {
          children.add(
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        // 3 - EMPTY: THE SET UP CARD (UNLESS SKIPPED)
        else if (kitchen.isEmpty) {
          children.add(
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: showSetup
                  ? _SetupCard(
                      householdName: household.name,
                      hasRoommates: household.memberCount > 1,
                      onInvite: () => _showInviteSheet(context),
                      onSkip: () => _skipSetup(context),
                      onAddItem: onAddItem,
                    )
                  : const _EmptyKitchen(),
            ),
          );
        }
        // 4 - ITEMS: GLANCE CARDS, SEARCH, FILTER CHIPS AND ONE SECTION PER PLACE
        else {
          children.add(
            GlanceCards(
              useSoon: kitchen.useSoonItems,
              toBuyCount: kitchen.lowCount,
              members: kitchen.members,
              onUseSoon: onOpenUseSoon,
              onToBuy: onOpenShopping,
              onBuddies: onOpenHousehold,
            ),
          );
          children.add(const SizedBox(height: 18));
          children.add(_SearchBox(onChanged: kitchen.setSearch));
          children.add(const SizedBox(height: 14));
          children.add(_FilterChips(kitchen: kitchen));
          children.add(const SizedBox(height: 18));

          var shownCount = 0;
          for (final place in kitchen.placesToShow) {
            final placeItems = kitchen.itemsToShowIn(place);
            if (placeItems.isEmpty) {
              continue;
            }
            shownCount = shownCount + placeItems.length;
            children.add(
              _PlaceSection(
                place: place,
                items: placeItems,
                kitchen: kitchen,
                onItemPressed: (item) => _openItem(context, item),
                onTakeOne: (item) => _takeOne(context, item),
              ),
            );
            children.add(const SizedBox(height: 18));
          }

          // NOTHING MATCHES THE SEARCH OR FILTER
          if (shownCount == 0) {
            children.add(
              _NothingFound(search: kitchen.search, filter: kitchen.filter),
            );
          }
        }

        // 5 - THE PAGE. EXTRA SPACE AT THE BOTTOM SO THE NAV BAR AND
        //     THE ADD ITEM BUTTON NEVER COVER THE LAST ITEM
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 170),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: children,
          ),
        );
      },
    );
  }
}

// THE ROUND SEARCH BOX
class _SearchBox extends StatefulWidget {
  const _SearchBox({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  State<_SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<_SearchBox> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  // 1 - TYPING: FILTER THE LIST (AND SHOW OR HIDE THE X)
  void _typed(String text) {
    setState(() {});
    widget.onChanged(text);
  }

  // 2 - THE X: EMPTY THE BOX AND CLOSE THE KEYBOARD
  void _clear() {
    _textController.clear();
    _typed('');
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    Widget? clearButton;
    if (_textController.text.isNotEmpty) {
      clearButton = IconButton(
        tooltip: 'Clear search',
        onPressed: _clear,
        icon: const Icon(Icons.close_rounded, color: AppColors.inkSecondary),
      );
    }

    return TextField(
      controller: _textController,
      onChanged: _typed,
      // TAPPING ANYWHERE ELSE CLOSES THE KEYBOARD
      onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
      textInputAction: TextInputAction.search,
      style: AppText.bodyL,
      cursorColor: AppColors.brandPrimary,
      decoration: InputDecoration(
        hintText: 'Search your kitchen',
        hintStyle: AppText.bodyL.copyWith(color: AppColors.inkTertiary),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.inkSecondary,
        ),
        suffixIcon: clearButton,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: _outline(AppColors.inkPrimary, 2),
        focusedBorder: _outline(AppColors.brandPrimary, 2.5),
      ),
    );
  }

  OutlineInputBorder _outline(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

// ALL 14 · FRIDGE 8 · PANTRY 6
class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.kitchen});

  final KitchenController kitchen;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: 'All',
            count: kitchen.countIn(null),
            isSelected: kitchen.filter == null,
            onPressed: () => kitchen.setFilter(null),
          ),
          for (final place in StoragePlace.values) ...[
            const SizedBox(width: 8),
            _FilterChip(
              label: place.label,
              picture: place.smallPicture,
              count: kitchen.countIn(place),
              isSelected: kitchen.filter == place,
              onPressed: () => kitchen.setFilter(place),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onPressed,
    this.picture,
  });

  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onPressed;
  final String? picture;

  @override
  Widget build(BuildContext context) {
    // SELECTED = INK PILL WITH WHITE TEXT, OTHERWISE WHITE PILL
    final textColor = isSelected ? AppColors.surface : AppColors.inkPrimary;
    final countColor = isSelected
        ? AppColors.lineStrong
        : AppColors.inkTertiary;

    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected ? AppColors.inkPrimary : AppColors.surface,
        shape: const StadiumBorder(
          side: BorderSide(color: AppColors.inkPrimary, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (picture != null) ...[
                  SvgPicture.asset(picture!, width: 18, height: 18),
                  const SizedBox(width: 8),
                ],
                Text(label, style: AppText.label.copyWith(color: textColor)),
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: AppText.label.copyWith(color: countColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// "Fridge  8 items" AND ONE CARD WITH THAT PLACE'S ITEMS
class _PlaceSection extends StatelessWidget {
  const _PlaceSection({
    required this.place,
    required this.items,
    required this.kitchen,
    required this.onItemPressed,
    required this.onTakeOne,
  });

  final StoragePlace place;
  final List<PantryItem> items;
  final KitchenController kitchen;
  final ValueChanged<PantryItem> onItemPressed;
  final ValueChanged<PantryItem> onTakeOne;

  @override
  Widget build(BuildContext context) {
    // 1 - THE ROWS, WITH A THIN LINE BETWEEN THEM
    final rows = <Widget>[];
    for (var index = 0; index < items.length; index++) {
      if (index > 0) {
        rows.add(
          const Divider(
            height: 2,
            thickness: 1.5,
            indent: 80,
            endIndent: 14,
            color: AppColors.lineSubtle,
          ),
        );
      }
      final item = items[index];
      rows.add(
        ItemRow(
          item: item,
          personalLabel: kitchen.personalLabelFor(item.personalOwnerUid),
          onPressed: () => onItemPressed(item),
          onTakeOne: () => onTakeOne(item),
        ),
      );
    }

    // 2 - TITLE, THEN THE CARD
    final itemWord = items.length == 1 ? 'item' : 'items';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.asset(place.smallPicture, width: 22, height: 22),
            const SizedBox(width: 8),
            Text(place.label, style: AppText.titleS),
            const SizedBox(width: 8),
            Text(
              '${items.length} $itemWord',
              style: AppText.caption.copyWith(color: AppColors.inkTertiary),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: chunkyBox(radius: 24),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Material(
              color: AppColors.surface,
              // ADDING OR REMOVING AN ITEM GROWS OR SHRINKS THE CARD SMOOTHLY
              child: AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                alignment: Alignment.topCenter,
                child: Column(children: rows),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// NO RESULTS: "Nothing matches “eggs”" OR "Nothing in the pantry yet"
class _NothingFound extends StatelessWidget {
  const _NothingFound({required this.search, required this.filter});

  final String search;
  final StoragePlace? filter; // NULL = ALL

  @override
  Widget build(BuildContext context) {
    // 1 - SEARCHING: A MAGNIFIER ON THE KITCHEN
    final searchText = search.trim();
    var picture = 'assets/nav/kitchen.svg';
    var badgeIcon = Icons.search_rounded;
    var message = 'Nothing matches “$searchText”.';
    var hint = 'Check the spelling.';
    if (filter != null) {
      hint = 'Check the spelling, or look in All.';
    }

    // 2 - A PLACE WITH NOTHING IN IT: A PLUS ON THAT PLACE
    if (searchText.isEmpty) {
      final place = filter ?? StoragePlace.fridge;
      picture = place.picture;
      badgeIcon = Icons.add_rounded;
      message = 'Nothing in the ${place.label.toLowerCase()} yet.';
      hint = 'Tap Add item to put something there.';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          EmptyPicture(
            picture: picture,
            badgeIcon: badgeIcon,
            badgeColor: AppColors.brandPrimary,
            size: 130,
          ),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center, style: AppText.titleS),
          const SizedBox(height: 4),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: AppText.bodyM.copyWith(color: AppColors.inkSecondary),
          ),
        ],
      ),
    );
  }
}

// AN EMPTY KITCHEN AFTER "Skip": A FRIDGE WITH A PLUS
// (THE BUDDY ALREADY SAYS WHAT TO DO, AND "Add item" IS RIGHT BELOW)
class _EmptyKitchen extends StatelessWidget {
  const _EmptyKitchen();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Center(
        child: EmptyPicture(
          picture: StoragePlace.fridge.picture,
          badgeIcon: Icons.add_rounded,
          badgeColor: AppColors.brandPrimary,
        ),
      ),
    );
  }
}

// "Quick tips": THREE NUMBERED TIPS FROM THE BUDDY, DISMISSED BY "Got it"
class _TipsCard extends StatelessWidget {
  const _TipsCard({required this.onGotIt});

  final VoidCallback onGotIt;

  static const _tips = [
    'Tap any item for quick updates: Opened, Running low or Used up.',
    'Ate one? Tap \u22121 on its row.',
    'Low food goes on Shopping by itself, for every buddy.',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: chunkyBox(radius: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1 - SMALL EXCITED BUDDY AND TITLE
          Row(
            children: [
              SvgPicture.asset('assets/buddy/excited.svg', height: 36),
              const SizedBox(width: 10),
              Expanded(child: Text('Quick tips', style: AppText.titleS)),
            ],
          ),
          const SizedBox(height: 14),

          // 2 - THE THREE NUMBERED TIPS
          for (var index = 0; index < _tips.length; index++) ...[
            if (index > 0) const SizedBox(height: 10),
            _TipRow(number: index + 1, text: _tips[index]),
          ],
          const SizedBox(height: 16),

          // 3 - DISMISS BUTTON
          ChunkyButton(
            label: 'Got it',
            style: ChunkyButtonStyle.soft,
            large: false,
            fullWidth: true,
            onPressed: onGotIt,
          ),
        ],
      ),
    );
  }
}

// ONE NUMBERED TIP ROW INSIDE THE TIPS CARD
class _TipRow extends StatelessWidget {
  const _TipRow({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.brandSoft,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            style: AppText.caption.copyWith(color: AppColors.brandInk),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: AppText.bodyM)),
      ],
    );
  }
}

// "Set up your kitchen": 3 STEPS, AND A "Skip" FOR PEOPLE WAITING ON A BUDDY
class _SetupCard extends StatelessWidget {
  const _SetupCard({
    required this.householdName,
    required this.hasRoommates,
    required this.onInvite,
    required this.onSkip,
    required this.onAddItem,
  });

  final String householdName;
  final bool hasRoommates;
  final VoidCallback onInvite;
  final VoidCallback onSkip;
  final VoidCallback onAddItem;

  @override
  Widget build(BuildContext context) {
    // 1 - COUNT THE STEPS THAT ARE DONE
    var stepsDone = 1; // THE HOUSEHOLD EXISTS
    if (hasRoommates) {
      stepsDone = stepsDone + 1;
    }

    // 2 - THE CARD
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
      decoration: chunkyBox(radius: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TITLE AND SKIP
          Row(
            children: [
              Expanded(
                child: Text('Set up your kitchen', style: AppText.titleM),
              ),
              TextButton(
                onPressed: onSkip,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.inkSecondary,
                  minimumSize: const Size(48, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: Text(
                  'Skip',
                  style: AppText.label.copyWith(color: AppColors.inkSecondary),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '3 quick steps, then everyone in $householdName sees '
                  'the same list.',
                  style: AppText.caption,
                ),
                const SizedBox(height: 16),
                StepProgress(done: stepsDone, label: '$stepsDone of 3 done'),
                const SizedBox(height: 8),
                const _ChecklistStep(
                  number: 1,
                  title: 'Create household',
                  isDone: true,
                ),
                _ChecklistStep(
                  number: 2,
                  title: 'Invite roommates',
                  isDone: hasRoommates,
                  onTap: onInvite,
                ),
                _ChecklistStep(
                  number: 3,
                  title: 'Add your first item',
                  isDone: false,
                  onTap: onAddItem,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ONE ROW OF THE GETTING STARTED CHECKLIST
class _ChecklistStep extends StatelessWidget {
  const _ChecklistStep({
    required this.number,
    required this.title,
    required this.isDone,
    this.onTap,
  });

  final int number;
  final String title;
  final bool isDone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // 1 - DONE STEPS GET A BLACK TICK, OTHERS AN OUTLINED NUMBER
    final Widget mark;
    if (isDone) {
      mark = Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: AppColors.inkPrimary,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 16,
          color: AppColors.surface,
        ),
      );
    } else {
      mark = Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.lineStrong, width: 1.5),
        ),
        child: Text('$number', style: AppText.caption),
      );
    }

    // 2 - THE ROW, WITH A CHEVRON WHEN IT CAN BE TAPPED
    final titleStyle = isDone
        ? AppText.bodyM.copyWith(color: AppColors.inkSecondary)
        : AppText.bodyStrong;
    return InkWell(
      onTap: isDone ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            mark,
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: titleStyle)),
            if (!isDone && onTap != null)
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.inkTertiary,
              ),
          ],
        ),
      ),
    );
  }
}
