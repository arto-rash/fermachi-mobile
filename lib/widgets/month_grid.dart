import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../core/format.dart';
import '../core/theme/tokens.dart';
import 'ui.dart';

/// How a day reads in a [MonthGrid]: picked (filled), inside a picked range
/// (tinted), or plain.
enum DayMark { none, picked, inRange }

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// One month, Monday first: the month name with ‹ › arrows, the weekdays and
/// the days. Shared by [WhenPicker] and the date-range sheet; the caller
/// decides which days are disabled or marked and what a tap does.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.year,
    required this.month,
    required this.onMonth,
    required this.isDisabled,
    required this.markOf,
    required this.onTap,
    this.navSize = const Size(34, 32),
    this.prevLabel,
    this.nextLabel,
  });

  final int year, month;

  /// Called with the first day of the month to show (‹ or ›).
  final ValueChanged<DateTime> onMonth;
  final bool Function(DateTime day) isDisabled;
  final DayMark Function(DateTime day) markOf;
  final ValueChanged<DateTime> onTap;

  /// The arrow buttons' size; the range sheet uses 44 × 44 tap targets.
  final Size navSize;
  final String? prevLabel, nextLabel;

  Widget _navBtn(BuildContext context, IconData icon, String? label, VoidCallback onTap) => Pressable(
    onPressed: onTap,
    semanticLabel: label,
    child: Container(
      width: navSize.width,
      height: navSize.height,
      decoration: BoxDecoration(
        color: context.c.card,
        border: Border.all(color: context.c.border),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Icon(icon, size: 18, color: context.c.primary),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final firstWeekday = (DateTime(year, month, 1).weekday + 6) % 7; // Monday-first
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final cells = <int?>[...List.filled(firstWeekday, null), for (var d = 1; d <= daysInMonth; d++) d];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    final today = DateTime.now();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                fmtMonthYear(DateTime(year, month, 1)),
                style: TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: context.c.foreground),
              ),
            ),
            _navBtn(context, Ionicons.chevronBack, prevLabel, () => onMonth(DateTime(year, month - 1, 1))),
            const SizedBox(width: AppSpacing.sm),
            _navBtn(context, Ionicons.chevronForward, nextLabel, () => onMonth(DateTime(year, month + 1, 1))),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            for (final w in weekdayLabels())
              Expanded(
                child: Text(
                  w,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: AppFont.xs, color: context.c.mutedSoft),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var i = 0; i < cells.length; i += 7)
          Row(
            children: [
              for (final day in cells.sublist(i, i + 7))
                Expanded(
                  child: AspectRatio(aspectRatio: 1, child: day == null ? const SizedBox() : _day(context, DateTime(year, month, day), today)),
                ),
            ],
          ),
      ],
    );
  }

  Widget _day(BuildContext context, DateTime d, DateTime today) {
    final disabled = isDisabled(d);
    final mark = markOf(d);
    final picked = mark == DayMark.picked;
    final inRange = mark == DayMark.inRange;
    final isToday = sameDay(d, today);
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Pressable(
        onPressed: disabled ? null : () => onTap(d),
        selected: picked,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: picked
                ? context.c.primary
                : inRange
                ? context.c.primarySoft
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: !picked && isToday ? Border.all(color: context.c.primary, width: 1.5) : null,
          ),
          child: Text(
            '${d.day}',
            style: TextStyle(
              fontSize: AppFont.sm,
              fontWeight: picked || isToday || inRange ? FontWeight.w700 : FontWeight.w500,
              color: picked
                  ? context.c.primaryForeground
                  : disabled
                  ? context.c.borderSoft
                  : isToday || inRange
                  ? context.c.primary
                  : context.c.foreground,
            ),
          ),
        ),
      ),
    );
  }
}
