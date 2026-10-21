import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../core/format.dart';
import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import 'month_grid.dart';
import 'ui.dart';

const _minuteStep = 5;
const _quickHours = [8, 10, 12, 14, 16];

String _p(int n) => n.toString().padLeft(2, '0');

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
              color: context.c.card,
              border: Border.all(color: _open ? context.c.primary : context.c.border, width: 1.5),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(children: [
              Icon(Ionicons.calendarOutline, size: 20, color: context.c.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(fmtWhenSummary(widget.value),
                    style: TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: context.c.foreground)),
              ),
              Icon(_open ? Ionicons.chevronUp : Ionicons.chevronDown, size: 18, color: context.c.muted),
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
  final _min = dateOnly(DateTime.now());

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
            color: context.c.card,
            border: Border.all(color: context.c.border),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, size: 18, color: context.c.primary),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final v = widget.value;
    final timeNum = TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: context.c.foreground);

    BoxDecoration box() => BoxDecoration(
          color: context.c.card,
          border: Border.all(color: context.c.border),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: box(),
        child: MonthGrid(
          year: _y,
          month: _m,
          onMonth: (d) => setState(() {
            _y = d.year;
            _m = d.month;
          }),
          isDisabled: (d) => d.isBefore(_min) || (widget.max != null && d.isAfter(dateOnly(widget.max!))),
          markOf: (d) => sameDay(d, v) ? DayMark.picked : DayMark.none,
          onTap: (d) => widget.onChange(DateTime(d.year, d.month, d.day, v.hour, v.minute)),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: box(),
        child: Column(children: [
          Row(children: [
            Expanded(
              child: Text(azUpper(t.book.time),
                  style: TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w600, color: context.c.muted, letterSpacing: 0.5)),
            ),
            Text('${_p(v.hour)}:${_p(v.minute)}',
                style: TextStyle(fontSize: AppFont.xxl, fontWeight: FontWeight.w800, color: context.c.foreground, letterSpacing: 1)),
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
                        color: active ? context.c.primary : context.c.card,
                        border: active ? null : Border.all(color: context.c.border),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text('${_p(h)}:00',
                          style: TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w600, color: active ? context.c.primaryForeground : context.c.foreground)),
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
            Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text(':', style: timeNum)),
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
