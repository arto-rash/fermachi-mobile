import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import 'month_grid.dart';
import 'ui.dart';

/// Our own from–to calendar in a bottom sheet (in place of the system
/// `showDateRangePicker`). Two taps: the first day, then the last; tapping
/// before the first starts over, tapping the same day twice picks one day.
/// Days before [first], after [last], or past [maxSpanDays] from the first
/// day are disabled. Returns null when dismissed.
Future<DateTimeRange?> showDateRangeSheet(
  BuildContext context, {
  DateTimeRange? initial,
  required DateTime first,
  required DateTime last,
  int? maxSpanDays,
}) => showModalBottomSheet<DateTimeRange>(
  context: context,
  showDragHandle: true,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (_) => DateRangeSheet(initial: initial, first: first, last: last, maxSpanDays: maxSpanDays),
);

String _iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class DateRangeSheet extends StatefulWidget {
  const DateRangeSheet({super.key, this.initial, required this.first, required this.last, this.maxSpanDays});
  final DateTimeRange? initial;
  final DateTime first, last;
  final int? maxSpanDays;
  @override
  State<DateRangeSheet> createState() => _DateRangeSheetState();
}

class _DateRangeSheetState extends State<DateRangeSheet> {
  late DateTime? _start = widget.initial == null ? null : dateOnly(widget.initial!.start);
  late DateTime? _end = widget.initial == null ? null : dateOnly(widget.initial!.end);
  late DateTime _month = DateTime((_start ?? widget.first).year, (_start ?? widget.first).month, 1);

  DateTime get _first => dateOnly(widget.first);
  DateTime get _last => dateOnly(widget.last);

  /// The last day the end may be: [last], or the span cap from the first day.
  DateTime? get _capEnd {
    final s = _start;
    final n = widget.maxSpanDays;
    if (s == null || _end != null || n == null) return null;
    final cap = DateTime(s.year, s.month, s.day + n - 1);
    return cap.isBefore(_last) ? cap : _last;
  }

  bool _disabled(DateTime d) {
    if (d.isBefore(_first) || d.isAfter(_last)) return true;
    final cap = _capEnd;
    return cap != null && d.isAfter(cap);
  }

  DayMark _mark(DateTime d) {
    final s = _start, e = _end;
    if (s == null) return DayMark.none;
    if (sameDay(d, s) || (e != null && sameDay(d, e))) return DayMark.picked;
    if (e != null && d.isAfter(s) && d.isBefore(e)) return DayMark.inRange;
    return DayMark.none;
  }

  void _tap(DateTime d) => setState(() {
    final s = _start;
    if (s == null || _end != null || d.isBefore(s)) {
      // A new range: this is its first day.
      _start = d;
      _end = null;
    } else {
      _end = d;
    }
  });

  @override
  Widget build(BuildContext context) {
    final k = context.t.kiss;
    final s = _start, e = _end;
    final title = s == null
        ? k.rangeStart
        : e == null
        ? '${fmtDayMonth(_iso(s))} · ${k.rangeEnd}'
        : fmtShortRange(_iso(s), _iso(e));
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(k.when, style: context.tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: context.c.primary),
            ),
            if (widget.maxSpanDays != null)
              Text(
                k.rangeMax(n: widget.maxSpanDays!),
                style: TextStyle(fontSize: AppFont.sm, color: context.c.muted),
              ),
            const SizedBox(height: AppSpacing.md),
            MonthGrid(
              year: _month.year,
              month: _month.month,
              onMonth: (d) => setState(() => _month = d),
              isDisabled: _disabled,
              markOf: _mark,
              onTap: _tap,
              navSize: const Size(44, 44),
              prevLabel: k.prevMonth,
              nextLabel: k.nextMonth,
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              k.choose,
              full: true,
              onPressed: s != null && e != null ? () => Navigator.of(context).pop(DateTimeRange(start: s, end: e)) : null,
            ),
          ],
        ),
      ),
    );
  }
}
