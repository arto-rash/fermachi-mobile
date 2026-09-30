import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../core/format.dart';
import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import 'ui.dart';

const _minuteStep = 5;
const _quickHours = [8, 10, 12, 14, 16];

String _p(int n) => n.toString().padLeft(2, '0');
bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Tap-to-expand date + time picker: an inline month calendar (past days
/// disabled) and a custom time row.
class WhenPicker extends StatefulWidget {
  const WhenPicker({super.key, required this.value, required this.onChange, this.max});
  final DateTime value;
  final ValueChanged<DateTime> onChange;

  /// Last selectable day, if any (e.g. an auction can start at most 30 days out).
  final DateTime? max;
  @override
  State<WhenPicker> createState() => _WhenPickerState();
}

class _WhenPickerState extends State<WhenPicker> {
  bool _open = false;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Pressable(
          onPressed: () => setState(() => _open = !_open),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.card,
              border: Border.all(color: _open ? AppColors.primary : AppColors.border, width: 1.5),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(children: [
              const Icon(Ionicons.calendarOutline, size: 20, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(fmtWhenSummary(widget.value),
                    style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: AppColors.foreground)),
              ),
              Icon(_open ? Ionicons.chevronUp : Ionicons.chevronDown, size: 18, color: AppColors.muted),
            ]),
          ),
        ),
        if (_open) ...[
          const SizedBox(height: AppSpacing.sm),
          _Body(value: widget.value, onChange: widget.onChange, max: widget.max),
        ],
      ]);
}

class _Body extends StatefulWidget {
  const _Body({required this.value, required this.onChange, this.max});
  final DateTime value;
  final ValueChanged<DateTime> onChange;
  final DateTime? max;
  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  late int _y = widget.value.year, _m = widget.value.month;
  final _min = _dateOnly(DateTime.now());

  void _setTime(int h, int m) {
    final v = widget.value;
    widget.onChange(DateTime(v.year, v.month, v.day, h, m));
  }

  Widget _navBtn(IconData icon, VoidCallback onTap) => Pressable(
        onPressed: onTap,
        child: Container(
          width: 34,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.card,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final v = widget.value;
    final firstWeekday = (DateTime(_y, _m, 1).weekday + 6) % 7; // Monday-first
    final daysInMonth = DateTime(_y, _m + 1, 0).day;
    final cells = <int?>[...List.filled(firstWeekday, null), for (var d = 1; d <= daysInMonth; d++) d];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    final today = DateTime.now();
    const timeNum = TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: AppColors.foreground);

    BoxDecoration box() => BoxDecoration(
          color: AppColors.card,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: box(),
        child: Column(children: [
          Row(children: [
            Expanded(
              child: Text(fmtMonthYear(DateTime(_y, _m, 1)),
                  style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: AppColors.foreground)),
            ),
            _navBtn(Ionicons.chevronBack, () => setState(() {
                  final d = DateTime(_y, _m - 1, 1);
                  _y = d.year;
                  _m = d.month;
                })),
            const SizedBox(width: AppSpacing.sm),
            _navBtn(Ionicons.chevronForward, () => setState(() {
                  final d = DateTime(_y, _m + 1, 1);
                  _y = d.year;
                  _m = d.month;
                })),
          ]),
          const SizedBox(height: AppSpacing.sm),
          Row(children: [
            for (final w in weekdayLabels())
              Expanded(child: Text(w, textAlign: TextAlign.center, style: const TextStyle(fontSize: AppFont.xs, color: AppColors.mutedSoft))),
          ]),
          const SizedBox(height: 4),
          for (var i = 0; i < cells.length; i += 7)
            Row(children: [
              for (final day in cells.sublist(i, i + 7))
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: day == null
                        ? const SizedBox()
                        : Builder(builder: (_) {
                            final d = DateTime(_y, _m, day);
                            final disabled = _dateOnly(d).isBefore(_min) || (widget.max != null && _dateOnly(d).isAfter(_dateOnly(widget.max!)));
                            final sel = _sameDay(d, v);
                            final isToday = _sameDay(d, today);
                            return Padding(
                              padding: const EdgeInsets.all(2),
                              child: Pressable(
                                onPressed: disabled ? null : () => widget.onChange(DateTime(_y, _m, day, v.hour, v.minute)),
                                child: Container(
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: sel ? AppColors.primary : Colors.transparent,
                                    borderRadius: BorderRadius.circular(AppRadius.sm),
                                    border: !sel && isToday ? Border.all(color: AppColors.primary, width: 1.5) : null,
                                  ),
                                  child: Text('$day',
                                      style: TextStyle(
                                        fontSize: AppFont.sm,
                                        fontWeight: sel || isToday ? FontWeight.w700 : FontWeight.w500,
                                        color: sel
                                            ? Colors.white
                                            : disabled
                                                ? AppColors.borderSoft
                                                : isToday
                                                    ? AppColors.primary
                                                    : AppColors.foreground,
                                      )),
                                ),
                              ),
                            );
                          }),
                  ),
                ),
            ]),
        ]),
      ),
      const SizedBox(height: AppSpacing.md),
      Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: box(),
        child: Column(children: [
          Row(children: [
            Expanded(
              child: Text(azUpper(t.book.time),
                  style: const TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w600, color: AppColors.muted, letterSpacing: 0.5)),
            ),
            Text('${_p(v.hour)}:${_p(v.minute)}',
                style: const TextStyle(fontSize: AppFont.xxl, fontWeight: FontWeight.w800, color: AppColors.foreground, letterSpacing: 1)),
          ]),
          const SizedBox(height: AppSpacing.sm),
          Row(children: [
            for (var i = 0; i < _quickHours.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Builder(builder: (_) {
                  final h = _quickHours[i];
                  final active = v.hour == h && v.minute == 0;
                  return Pressable(
                    onPressed: () => _setTime(h, 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? AppColors.primary : AppColors.card,
                        border: active ? null : Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text('${_p(h)}:00',
                          style: TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w600, color: active ? Colors.white : AppColors.foreground)),
                    ),
                  );
                }),
              ),
            ],
          ]),
          const SizedBox(height: AppSpacing.sm),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _navBtn(Ionicons.remove, () => _setTime((v.hour + 23) % 24, v.minute)),
            SizedBox(width: 36, child: Text(_p(v.hour), textAlign: TextAlign.center, style: timeNum)),
            _navBtn(Ionicons.add, () => _setTime((v.hour + 1) % 24, v.minute)),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text(':', style: timeNum)),
            _navBtn(Ionicons.remove, () => _setTime(v.hour, (v.minute - _minuteStep + 60) % 60)),
            SizedBox(width: 36, child: Text(_p(v.minute), textAlign: TextAlign.center, style: timeNum)),
            _navBtn(Ionicons.add, () => _setTime(v.hour, (v.minute + _minuteStep) % 60)),
          ]),
        ]),
      ),
      Center(
        child: TextLink(t.book.today, onPressed: () {
          final now = DateTime.now();
          setState(() {
            _y = now.year;
            _m = now.month;
          });
          widget.onChange(DateTime(now.year, now.month, now.day, v.hour, v.minute));
        }),
      ),
    ]);
  }
}
