import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/freshness_rules.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/chunky_button.dart';

// WHAT THE CALENDAR SHEET SENDS BACK
class ExpiryChoice {
  const ExpiryChoice({required this.date, required this.noDate});

  final DateTime? date;
  final bool noDate; // "No expiry date" SWITCHED ON
}

// 15 EXPIRY DATE: OPENS FROM THE DATE BUTTON ON THE FORM
// RETURNS NULL WHEN THE SHEET IS CLOSED WITHOUT SETTING ANYTHING
Future<ExpiryChoice?> showExpiryCalendarSheet(
  BuildContext context, {
  required DateTime? date,
  required bool noDate,
}) {
  return showModalBottomSheet<ExpiryChoice>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      return ExpiryCalendarSheet(startDate: date, startNoDate: noDate);
    },
  );
}

class ExpiryCalendarSheet extends StatefulWidget {
  const ExpiryCalendarSheet({
    super.key,
    required this.startDate,
    required this.startNoDate,
  });

  final DateTime? startDate;
  final bool startNoDate;

  @override
  State<ExpiryCalendarSheet> createState() => _ExpiryCalendarSheetState();
}

class _ExpiryCalendarSheetState extends State<ExpiryCalendarSheet> {
  late DateTime _today;
  late DateTime _shownMonth; // THE FIRST DAY OF THE MONTH ON SCREEN
  DateTime? _date;
  late bool _noDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    _date = widget.startDate;
    _noDate = widget.startNoDate;
    final firstShown = _date ?? _today;
    _shownMonth = DateTime(firstShown.year, firstShown.month);
  }

  // ← AND → CHANGE THE MONTH (NOT BEFORE THIS MONTH)
  void _changeMonth(int change) {
    setState(() {
      _shownMonth = DateTime(_shownMonth.year, _shownMonth.month + change);
    });
  }

  @override
  Widget build(BuildContext context) {
    final date = _date;
    final canGoBack = _shownMonth.isAfter(DateTime(_today.year, _today.month));

    // 1 - THE BUTTON SAYS WHAT WILL BE SET
    var buttonLabel = 'Pick a date';
    VoidCallback? onSet;
    if (_noDate) {
      buttonLabel = 'Save with no date';
      onSet = () => Navigator.of(
        context,
      ).pop(const ExpiryChoice(date: null, noDate: true));
    } else if (date != null) {
      buttonLabel = 'Set ${DateFormat('EEE, MMM d').format(date)}';
      onSet = () =>
          Navigator.of(context).pop(ExpiryChoice(date: date, noDate: false));
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Expiry date', style: AppText.titleM),
            const SizedBox(height: 16),

            // 2 - THE CALENDAR (FADED WHILE "No expiry date" IS ON)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: _noDate ? 0.35 : 1,
              child: IgnorePointer(
                ignoring: _noDate,
                child: Column(
                  children: [
                    // MONTH AND ARROWS
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            DateFormat('MMMM y').format(_shownMonth),
                            style: AppText.bodyStrong,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Previous month',
                          onPressed: canGoBack ? () => _changeMonth(-1) : null,
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        IconButton(
                          tooltip: 'Next month',
                          onPressed: () => _changeMonth(1),
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _MonthGrid(
                      month: _shownMonth,
                      today: _today,
                      selected: date,
                      onPicked: (day) => setState(() => _date = day),
                    ),
                    const SizedBox(height: 12),

                    // LEGEND FOR THE AMBER BAND
                    if (date != null)
                      Row(
                        children: [
                          Container(
                            width: 22,
                            height: 12,
                            decoration: BoxDecoration(
                              color: AppColors.freshSoonSoft,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: AppColors.freshSoon,
                                width: 1.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Use-soon reminders start '
                              '${DateFormat('EEE, MMM d').format(FreshnessRules.reminderStart(date))}',
                              style: AppText.caption,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3 - "No expiry date" SWITCH
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.inkPrimary, width: 2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('No expiry date', style: AppText.bodyStrong),
                        Text(
                          'For things like rice or salt',
                          style: AppText.caption,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _noDate,
                    activeTrackColor: AppColors.brandPrimary,
                    onChanged: (value) => setState(() => _noDate = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 4 - SET
            ChunkyButton(label: buttonLabel, fullWidth: true, onPressed: onSet),
          ],
        ),
      ),
    );
  }
}

// S M T W T F S AND THE DAYS OF ONE MONTH
class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.today,
    required this.selected,
    required this.onPicked,
  });

  final DateTime month;
  final DateTime today;
  final DateTime? selected;
  final ValueChanged<DateTime> onPicked;

  @override
  Widget build(BuildContext context) {
    // 1 - START ON THE SUNDAY ON OR BEFORE THE 1ST (DateTime: SUNDAY = 7)
    final firstDay = DateTime(month.year, month.month, 1);
    final daysBefore = firstDay.weekday % 7;
    final gridStart = DateTime(month.year, month.month, 1 - daysBefore);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final weekCount = ((daysBefore + daysInMonth) / 7).ceil();

    // 2 - THE AMBER BAND: THE 3 DAYS BEFORE THE CHOSEN DATE
    final chosen = selected;
    DateTime? bandStart;
    if (chosen != null) {
      bandStart = FreshnessRules.reminderStart(chosen);
    }

    // 3 - WEEKDAY LETTERS, THEN ONE ROW PER WEEK
    final rows = <Widget>[
      Row(
        children: [
          for (final letter in ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
            Expanded(
              child: Center(
                child: Text(
                  letter,
                  style: AppText.caption.copyWith(color: AppColors.inkTertiary),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 6),
    ];
    for (var week = 0; week < weekCount; week++) {
      final cells = <Widget>[];
      for (var column = 0; column < 7; column++) {
        final day = DateTime(
          gridStart.year,
          gridStart.month,
          gridStart.day + week * 7 + column,
        );
        cells.add(
          Expanded(
            child: _DayCell(
              day: day,
              column: column,
              inThisMonth: day.month == month.month,
              isPast: day.isBefore(today),
              isToday: day == today,
              isSelected: day == chosen,
              bandStart: bandStart,
              chosen: chosen,
              onPicked: onPicked,
            ),
          ),
        );
      }
      rows.add(Row(children: cells));
    }
    return Column(children: rows);
  }
}

// ONE DAY: A NUMBER, A BLUE CIRCLE WHEN CHOSEN, A RING FOR TODAY,
// AND AN AMBER BAND BEHIND THE 3 REMINDER DAYS
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.column,
    required this.inThisMonth,
    required this.isPast,
    required this.isToday,
    required this.isSelected,
    required this.bandStart,
    required this.chosen,
    required this.onPicked,
  });

  final DateTime day;
  final int column; // 0 = SUNDAY, 6 = SATURDAY
  final bool inThisMonth;
  final bool isPast;
  final bool isToday;
  final bool isSelected;
  final DateTime? bandStart;
  final DateTime? chosen;
  final ValueChanged<DateTime> onPicked;

  @override
  Widget build(BuildContext context) {
    // 1 - IS THIS DAY INSIDE THE BAND?
    final start = bandStart;
    final end = chosen;
    var inBand = false;
    if (start != null && end != null) {
      inBand = !day.isBefore(start) && day.isBefore(end);
    }
    final canPick = inThisMonth && !isPast;

    // 2 - THE BAND BEHIND THE NUMBER, ROUNDED AT ITS ENDS AND AT WEEK EDGES
    Widget band = const SizedBox.expand();
    if (inBand) {
      final roundLeft = day == start || column == 0;
      final roundRight = column == 6;
      band = Container(
        decoration: BoxDecoration(
          color: AppColors.freshSoonSoft,
          borderRadius: BorderRadius.horizontal(
            left: Radius.circular(roundLeft ? 20 : 0),
            right: Radius.circular(roundRight ? 20 : 0),
          ),
        ),
      );
    } else if (isSelected && start != null && column != 0) {
      // THE BAND RUNS INTO THE LEFT HALF OF THE CHOSEN DAY
      band = Row(
        children: [
          Expanded(child: Container(color: AppColors.freshSoonSoft)),
          const Expanded(child: SizedBox()),
        ],
      );
    }

    // 3 - THE NUMBER'S COLOR
    var textColor = AppColors.inkPrimary;
    if (!canPick) {
      textColor = AppColors.lineStrong;
    }
    if (inBand && canPick) {
      textColor = AppColors.freshSoonInk;
    }
    if (isSelected) {
      textColor = AppColors.surface;
    }

    // 4 - THE CIRCLE: FILLED WHEN CHOSEN, A RING FOR TODAY
    BoxDecoration? circle;
    if (isSelected) {
      circle = const BoxDecoration(
        color: AppColors.brandPrimary,
        shape: BoxShape.circle,
      );
    } else if (isToday) {
      circle = BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.brandPrimary, width: 2),
      );
    }

    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(top: 3, bottom: 3, child: band),
          InkWell(
            onTap: canPick ? () => onPicked(day) : null,
            customBorder: const CircleBorder(),
            child: Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: circle,
              child: Text(
                '${day.day}',
                style: AppText.bodyStrong.copyWith(color: textColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
