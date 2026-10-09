// Fermer → "Traktor sifariş et" (FLOWS.md "Traktor işi"): one work on one farm,
// the area, a date window up to a year ahead and a price range per hectare.
// Nearby owners then send offers; the farmer picks one on the job screen.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/routes.dart';
import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/map_picker.dart';
import '../../widgets/stepper.dart';
import '../../widgets/ui.dart';

String isoDate(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
String trimNum(num v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');

/// "John Deere 6R 150 hp", else the tractor's name.
String tractorLabel(String name, String? make, String? model, int? hp) {
  final s = [make, model, if (hp != null) '$hp hp'].whereType<String>().where((x) => x.trim().isNotEmpty).join(' ');
  return s.isEmpty ? name : s;
}

/// "12 May – 18 May" (one date when they're the same day).
String dateRange(String? a, String? b) {
  if (a == null) return '–';
  if (b == null || a == b) return fmtDate(a);
  return '${fmtDate(a)} – ${fmtDate(b)}';
}

class TractorOrderScreen extends StatelessWidget {
  const TractorOrderScreen({super.key, this.work});

  /// From the request form: a work (preselected) or a group's root (its works only).
  final int? work;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.tractorJob.orderTitle)),
      body: QueryBuilder<TractorCatalog>(
        queryKey: const ['tractor-catalog'],
        fetch: TractorApi.catalog,
        builder: (context, cat) {
          final c = cat.data;
          if (c == null) return cat.loading ? const LoadingView() : ErrorView(message: cat.errorMessage, onRetry: cat.refetch);
          if (!c.enabled) return EmptyState(icon: Ionicons.timeOutline, title: t.tractorJob.notOpen);
          return QueryBuilder<List<Category>>(
            queryKey: Qk.categories(),
            fetch: () => CatalogApi.categories(),
            builder: (context, cats) => QueryBuilder<List<Farm>>(
              queryKey: Qk.farms,
              fetch: FarmApi.list,
              builder: (context, farms) {
                final initial = c.services.where((s) => s.categoryId == work).firstOrNull;
                final group = initial == null ? (cats.data ?? const <Category>[]).where((x) => x.id == work).firstOrNull?.slug : null;
                return _OrderForm(works: c.services, farms: farms.data ?? const [], initialWork: initial, group: group);
              },
            ),
          );
        },
      ),
    );
  }
}

class _OrderForm extends StatefulWidget {
  const _OrderForm({required this.works, required this.farms, this.initialWork, this.group});
  final List<TractorService> works;
  final List<Farm> farms;
  final TractorService? initialWork;
  final String? group;
  @override
  State<_OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends State<_OrderForm> {
  late int _step = widget.initialWork != null ? 2 : 1;
  late TractorService? _work = widget.initialWork;
  bool _showAll = false;
  late int? _farmId = widget.farms.firstOrNull?.id;
  PointResult? _pin;
  late final _ha = TextEditingController(text: _farmHa(widget.farms.firstOrNull));
  DateTimeRange? _window;
  late final _min = TextEditingController(text: _range(0.85));
  late final _max = TextEditingController(text: _range(1.15));

  String _range(double f) => widget.initialWork == null ? '' : trimNum((widget.initialWork!.referencePricePerHa * f).roundToDouble());
  final _notes = TextEditingController();
  String? _error;
  bool _saving = false;

  static String _farmHa(Farm? f) => f?.sizeHectares == null ? '' : trimNum(f!.sizeHectares!);

  @override
  void dispose() {
    for (final c in [_ha, _min, _max, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Farm? get _farm => widget.farms.where((f) => f.id == _farmId).firstOrNull;
  double? get _hectares => double.tryParse(_ha.text.trim().replaceAll(',', '.'));

  void _pickWork(TractorService w) => setState(() {
        _work = w;
        // The range starts around the typical price.
        final ref = w.referencePricePerHa;
        _min.text = trimNum((ref * 0.85).roundToDouble());
        _max.text = trimNum((ref * 1.15).roundToDouble());
        _step = 2;
      });

  Future<void> _pickWindow() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final r = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: DateTime(today.year + 1, today.month, today.day),
      initialDateRange: _window,
      helpText: context.t.tractorJob.window,
    );
    if (r == null) return;
    // At most 60 days, as the server allows.
    final end = r.end.difference(r.start).inDays >= 60 ? r.start.add(const Duration(days: 59)) : r.end;
    setState(() => _window = DateTimeRange(start: r.start, end: end));
  }

  void _next() {
    final t = context.t.tractorJob;
    setState(() => _error = null);
    switch (_step) {
      case 1:
        if (_work == null) return;
      case 2:
        if (_farm == null && _pin == null) return setState(() => _error = t.needFarmOrPin);
        if ((_hectares ?? 0) <= 0) return setState(() => _error = t.needHectares);
      case 3:
        if (_window == null) return setState(() => _error = t.needWindow);
      case 5:
        unawaited(_submit());
        return;
    }
    setState(() => _step++);
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      final job = await TractorApi.createJob({
        'category_id': _work!.categoryId,
        if (_farm != null) 'farm_id': _farm!.id else ...{'location_lat': _pin!.lat, 'location_lng': _pin!.lng},
        'hectares': _hectares,
        'window_start': isoDate(_window!.start),
        'window_end': isoDate(_window!.end),
        'price_min_per_ha': double.tryParse(_min.text.trim().replaceAll(',', '.')),
        'price_max_per_ha': double.tryParse(_max.text.trim().replaceAll(',', '.')),
        'notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      });
      queryClient.invalidate(const ['bookings']);
      if (!mounted) return;
      showToast(context, context.t.tractorJob.posted);
      context.pushReplacement(Routes.booking(job.id));
    } on ApiError catch (e) {
      setState(() => _error = e.errors?.values.first.first ?? e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final j = t.tractorJob;
    final grouped = widget.group != null && !_showAll ? widget.works.where((s) => s.parentSlug == widget.group).toList() : const <TractorService>[];
    final works = grouped.isNotEmpty ? grouped : widget.works;
    final Widget pane = switch (_step) {
      1 => StepPane(children: [
          StepTitle(j.stepWork),
          LayoutBuilder(builder: (context, c) {
            final w = (c.maxWidth - AppSpacing.sm) / 2;
            return Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
              for (final s in works)
                SizedBox(
                  width: w,
                  child: AppCard(
                    onPressed: () => _pickWork(s),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    color: _work?.id == s.id ? context.c.primarySoft : null,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(categoryName(s.name, s.slug), style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
                      const SizedBox(height: 2),
                      MutedText(j.referencePrice(price: trimNum(s.referencePricePerHa))),
                    ]),
                  ),
                ),
            ]);
          }),
          if (grouped.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: () => setState(() => _showAll = true), child: Text(j.allWorks)),
            ),
        ]),
      2 => StepPane(children: [
          StepTitle(j.stepWhere),
          for (final f in widget.farms)
            AppCard(
              onPressed: () => setState(() {
                _farmId = f.id;
                _pin = null;
                _ha.text = _farmHa(f);
              }),
              padding: const EdgeInsets.all(AppSpacing.md),
              color: _farmId == f.id ? context.c.primarySoft : null,
              child: Row(children: [
                Icon(Ionicons.mapOutline, color: context.c.primary),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(f.name, style: TextStyle(fontWeight: FontWeight.w600, color: context.c.foreground))),
                if (f.sizeHectares != null) MutedText('${trimNum(f.sizeHectares!)} ${context.t.common.ha}'),
              ]),
            ),
          if (widget.farms.isNotEmpty) MutedText(j.orPickOnMap) else MutedText(j.pickOnMap),
          MapPicker(
            mode: MapMode.point,
            centerLat: _farm?.latitude ?? _pin?.lat ?? 40.4,
            centerLng: _farm?.longitude ?? _pin?.lng ?? 47.7,
            zoom: _farm != null || _pin != null ? 11 : 6.5,
            initialPoint: _pin,
            height: 240,
            onPoint: (p) => setState(() {
              _pin = p;
              if (p != null) _farmId = null;
            }),
          ),
          AppField(label: j.hectares, controller: _ha, keyboardType: const TextInputType.numberWithOptions(decimal: true), required: true),
          if (_farm?.sizeHectares != null) MutedText(j.hectaresHint),
        ]),
      3 => StepPane(children: [
          StepTitle(j.stepWhen),
          MutedText(j.windowHint),
          AppButton(
            _window == null ? j.pickDates : dateRange(isoDate(_window!.start), isoDate(_window!.end)),
            icon: Ionicons.calendarOutline,
            variant: ButtonVariant.outline,
            full: true,
            onPressed: _pickWindow,
          ),
        ]),
      4 => StepPane(children: [
          StepTitle(j.stepPrice),
          MutedText(j.referencePrice(price: trimNum(_work!.referencePricePerHa))),
          AppCard(
            child: Column(children: [
              Text(j.priceRange, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
              const SizedBox(height: AppSpacing.sm),
              Row(children: [
                Expanded(child: AppField(label: j.priceMin, controller: _min, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: AppField(label: j.priceMax, controller: _max, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
              ]),
              const SizedBox(height: AppSpacing.xs),
              MutedText(j.priceHint),
            ]),
          ),
        ]),
      _ => StepPane(children: [
          StepTitle(j.stepReview),
          AppCard(
            child: Column(children: [
              SummaryRow(icon: Ionicons.leaf, label: j.stepWork, value: categoryName(_work!.name, _work!.slug)),
              SummaryRow(icon: Ionicons.map, label: j.farm, value: _farm?.name ?? j.pickOnMap),
              SummaryRow(icon: Ionicons.resize, label: j.area, value: '${_ha.text.trim()} ${context.t.common.ha}'),
              SummaryRow(icon: Ionicons.calendar, label: j.window, value: dateRange(isoDate(_window!.start), isoDate(_window!.end))),
              SummaryRow(icon: Ionicons.cash, label: j.priceRange, value: '${_min.text.trim()}–${_max.text.trim()} ₼/${context.t.common.ha}'),
            ]),
          ),
          AppField(label: j.notes, placeholder: j.notesPlaceholder, controller: _notes, minLines: 2, maxLines: 5),
        ]),
    };

    return Column(children: [
      StepDots(step: _step, total: 5),
      Expanded(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            KeyedSubtree(key: ValueKey(_step), child: pane),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: Text(_error!, style: TextStyle(color: context.c.danger, fontSize: AppFont.sm)),
              ),
          ]),
        ),
      ),
      WizardBar(
        onBack: _step > 1 ? () => setState(() => _step--) : null,
        nextLabel: _step < 5 ? t.common.kContinue : j.submit,
        nextIcon: _step < 5 ? Ionicons.chevronForward : Ionicons.paperPlane,
        nextDisabled: _step == 1 && _work == null,
        nextLoading: _saving,
        onNext: _next,
      ),
    ]);
  }
}
