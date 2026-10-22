// Fermer → "Traktor çağır" (FLOWS.md "Traktor işi"), on one screen: one work,
// the farm (or a pin), the area and when. The price is the work's usual one,
// shown on the send button: the first tractor owner to take the job works
// for it (first come, first served).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/routes.dart';
import '../../core/api/api_error.dart';
import '../../core/cities.dart';
import '../../core/format.dart';
import '../../core/geo.dart';
import '../../core/photos.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/chips.dart';
import '../../widgets/date_range_sheet.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/header_actions.dart';
import '../../widgets/map_picker.dart';
import '../../widgets/photo_header.dart';
import '../../widgets/ui.dart';

String isoDate(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
String trimNum(num v) => v == v.roundToDouble()
    ? v.round().toString()
    : v.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');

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
      appBar: AppBar(title: Text(t.kiss.orderCta), actions: tabHeaderActions()),
      body: QueryBuilder<TractorCatalog>(
        queryKey: const ['tractor-catalog'],
        fetch: TractorApi.catalog,
        builder: (context, cat) {
          final c = cat.data;
          if (c == null) {
            return cat.loading ? const LoadingView() : ErrorView(message: cat.errorMessage, onRetry: cat.refetch);
          }
          if (!c.enabled) return EmptyState(icon: Ionicons.timeOutline, title: t.tractorJob.notOpen);
          return QueryBuilder<List<Category>>(
            queryKey: Qk.categories(),
            fetch: () => CatalogApi.categories(),
            builder: (context, cats) => QueryBuilder<List<Farm>>(
              queryKey: Qk.farms,
              fetch: FarmApi.list,
              builder: (context, farms) {
                // The form starts from the farm: wait for it, or it opens on the map.
                if (farms.data == null && farms.loading) return const LoadingView();
                final initial = c.services.where((s) => s.categoryId == work).firstOrNull;
                final group = initial == null
                    ? (cats.data ?? const <Category>[]).where((x) => x.id == work).firstOrNull?.slug
                    : null;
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

/// When: today (İndi), this week, next week, or picked dates.
enum _When { now, thisWeek, nextWeek, pick }

/// One screen (KISS): what, how much land, when, then send at the usual
/// price, shown on the button.
class _OrderFormState extends State<_OrderForm> {
  late TractorService? _work = widget.initialWork ?? _firstOf(widget.group) ?? widget.works.firstOrNull;
  late String? _group = _work?.parentSlug;
  late int? _farmId = widget.farms.firstOrNull?.id;
  // "Yeni yer": a place for this order only (not saved as a farm), a pin
  // and, if drawn, its field.
  late bool _onMap = widget.farms.isEmpty;
  PointResult? _pin;
  PolygonResult? _field;
  bool _drawing = false;
  String _adHocHa = '';
  late final _ha = TextEditingController(text: _farmHa(widget.farms.firstOrNull));
  _When _when = _When.thisWeek;
  DateTimeRange? _picked;
  final _notes = TextEditingController();
  String? _error;
  bool _saving = false;

  static String _farmHa(Farm? f) => f?.sizeHectares == null ? '' : trimNum(f!.sizeHectares!);

  /// A group's first work (from a link that names a group).
  TractorService? _firstOf(String? group) =>
      group == null ? null : widget.works.where((s) => s.parentSlug == group).firstOrNull;

  @override
  void dispose() {
    _ha.dispose();
    _notes.dispose();
    super.dispose();
  }

  Farm? get _farm => _onMap ? null : widget.farms.where((f) => f.id == _farmId).firstOrNull;
  double? get _hectares => double.tryParse(_ha.text.trim().replaceAll(',', '.'));

  /// The groups in catalogue order ("Şumlama", "Malalama", …).
  List<(String, String)> get _groups {
    final seen = <String>{};
    return [
      for (final s in widget.works)
        if (s.parentSlug != null && seen.add(s.parentSlug!))
          (s.parentSlug!, categoryName(s.parentName ?? s.parentSlug, s.parentSlug)),
    ];
  }

  void _pickWork(TractorService w) => setState(() {
    _work = w;
    _group = w.parentSlug;
  });

  void _stepHa(double d) {
    final v = ((_hectares ?? 0) + d).clamp(0, 100000).toDouble();
    setState(() => _ha.text = trimNum(v));
  }

  static DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  /// The window to send: today only, today..+6, next Monday..Sunday, or the
  /// picked one. A job for today may run on into the next days.
  DateTimeRange? get _window => switch (_when) {
    _When.now => DateTimeRange(start: _today, end: _today),
    _When.thisWeek => DateTimeRange(start: _today, end: _today.add(const Duration(days: 6))),
    _When.nextWeek => () {
      final monday = _today.add(Duration(days: 8 - _today.weekday));
      return DateTimeRange(start: monday, end: monday.add(const Duration(days: 6)));
    }(),
    _When.pick => _picked,
  };

  Future<void> _pickWindow() async {
    // At most 60 days, as the server allows; the sheet greys out the rest.
    final r = await showDateRangeSheet(
      context,
      first: _today,
      last: DateTime(_today.year + 1, _today.month, _today.day),
      initial: _picked,
      maxSpanDays: 60,
    );
    if (r == null || !mounted) return;
    final end = r.end.difference(r.start).inDays >= 60 ? r.start.add(const Duration(days: 59)) : r.end;
    setState(() {
      _picked = DateTimeRange(start: r.start, end: end);
      _when = _When.pick;
    });
  }

  void _pickFarm(Farm f) => setState(() {
    if (_onMap) _adHocHa = _ha.text;
    _onMap = false;
    _farmId = f.id;
    _ha.text = _farmHa(f);
  });

  void _pickNewPlace() => setState(() {
    if (_onMap) return;
    _onMap = true;
    _ha.text = _adHocHa;
  });

  /// A drawn field moves the pin to its middle and fills the area.
  void _onField(PolygonResult? p) => setState(() {
    _field = p;
    if (p != null) {
      _pin = PointResult(p.centroidLat, p.centroidLng);
      _ha.text = trimNum((p.areaHectares * 10).round() / 10);
    }
  });

  Future<void> _submit() async {
    final j = context.t.tractorJob;
    final w = _window;
    setState(() => _error = null);
    if (_work == null) return;
    if (_farm == null && _pin == null) return setState(() => _error = j.needFarmOrPin);
    if ((_hectares ?? 0) <= 0) return setState(() => _error = j.needHectares);
    if (w == null) return setState(() => _error = j.needWindow);
    setState(() => _saving = true);
    final lang = context.locale.name;
    final fallback = context.t.kiss.pinnedPlace;
    try {
      // A place that isn't a farm gets a readable name for the owner.
      final address = _farm == null ? await reverseGeocodePlace(_pin!.lat, _pin!.lng, lang) ?? fallback : null;
      final job = await TractorApi.createJob({
        'category_id': _work!.categoryId,
        if (_farm != null)
          'farm_id': _farm!.id
        else ...{
          'location_lat': _pin!.lat,
          'location_lng': _pin!.lng,
          'location_address': address,
          if (_field != null) 'location_boundary': _field!.boundary,
        },
        'hectares': _hectares,
        'window_start': isoDate(w.start),
        'window_end': isoDate(w.end),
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

  // Big display headings, as on the web.
  Widget _label(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.lg + 4, bottom: AppSpacing.md),
    child: Text(text, style: displayStyle(size: 28, color: context.c.foreground)),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final j = t.tractorJob;
    final k = t.kiss;
    final c = context.c;
    final inGroup = widget.works.where((s) => s.parentSlug == _group).toList();
    final w = _window;
    final ha = _hectares ?? 0;
    final ref = _work?.referencePricePerHa;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg + 4, 0, AppSpacing.lg + 4, AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // What.
                _label(context, k.whatNeeded),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    children: [
                      for (final g in _groups)
                        Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: Pill(
                            g.$2,
                            active: _group == g.$1,
                            onPressed: () {
                              final first = widget.works.where((s) => s.parentSlug == g.$1).firstOrNull;
                              if (first != null) _pickWork(first);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // The group's works as photo tiles, two a row (as on the web).
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 1.45,
                  children: [
                    for (final s in inGroup) _WorkTile(work: s, selected: s.id == _work?.id, onPressed: () => _pickWork(s)),
                  ],
                ),

                // Where and how much.
                _label(context, k.where),
                // The farms as chips, plus a new place for this order only.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    children: [
                      for (final f in widget.farms)
                        Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: Pill(
                            f.name,
                            icon: !_onMap && f.id == _farmId ? Ionicons.checkmark : null,
                            active: !_onMap && f.id == _farmId,
                            onPressed: () => _pickFarm(f),
                          ),
                        ),
                      Pill(k.newPlace, icon: Ionicons.add, active: _onMap, onPressed: _pickNewPlace),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (!_onMap && _farm != null)
                  _FarmMap(farm: _farm!)
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          k.drawField,
                          style: TextStyle(fontSize: AppFont.sm, color: c.muted),
                        ),
                      ),
                      Switch.adaptive(
                        value: _drawing,
                        activeTrackColor: c.primary,
                        onChanged: (v) => setState(() {
                          _drawing = v;
                          if (!v) _field = null;
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  MapPicker(
                    // A new mode is a new map (the picker reads its props once).
                    key: ValueKey(_drawing ? 'place-field' : 'place-pin'),
                    mode: _drawing ? MapMode.polygon : MapMode.point,
                    centerLat: _pin?.lat ?? widget.farms.firstOrNull?.latitude ?? 40.4,
                    centerLng: _pin?.lng ?? widget.farms.firstOrNull?.longitude ?? 47.7,
                    zoom: _pin != null
                        ? 15
                        : widget.farms.isNotEmpty
                        ? 12
                        : 6.5,
                    initialPoint: _pin,
                    initialBoundary: _field?.boundary,
                    height: 260,
                    onPoint: (p) => setState(() => _pin = p),
                    onPolygon: _onField,
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                // Where it is and how big, in words.
                Consumer(
                  builder: (context, ref, _) {
                    final cities = ref.watch(citiesProvider).value ?? const <City>[];
                    final near = _onMap && _pin != null ? nearestCity(cities, _pin!.lat, _pin!.lng) : null;
                    final place = _onMap
                        ? (near == null ? null : cityName(near, context.locale))
                        : (_farm?.regionLabel ?? _farm?.region);
                    final line = [?place, if (ha > 0) '${trimNum(ha)} ${t.common.ha}'].join(' · ');
                    return line.isEmpty ? const SizedBox.shrink() : MutedText(line);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                // The area: a big number with − / + (or type it).
                AppCard(
                  padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              j.area,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.muted),
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                IntrinsicWidth(
                                  child: TextField(
                                    controller: _ha,
                                    onChanged: (_) => setState(() {}),
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    style: displayStyle(size: 26, color: c.foreground),
                                    decoration: const InputDecoration.collapsed(hintText: '0'),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(t.common.ha, style: displayStyle(size: 26, color: c.foreground)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      AppIconButton(
                        Ionicons.remove,
                        label: '−1 ${t.common.ha}',
                        onPressed: ha > 1 ? () => _stepHa(-1) : null,
                      ),
                      const SizedBox(width: 8),
                      AppIconButton(
                        Ionicons.add,
                        label: '+1 ${t.common.ha}',
                        tone: IconTone.primary,
                        onPressed: () => _stepHa(1),
                      ),
                    ],
                  ),
                ),

                // When.
                _label(context, k.when),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    Pill(k.now, active: _when == _When.now, onPressed: () => setState(() => _when = _When.now)),
                    Pill(
                      k.thisWeek,
                      active: _when == _When.thisWeek,
                      onPressed: () => setState(() => _when = _When.thisWeek),
                    ),
                    Pill(
                      k.nextWeek,
                      active: _when == _When.nextWeek,
                      onPressed: () => setState(() => _when = _When.nextWeek),
                    ),
                    Pill(
                      _when == _When.pick && _picked != null
                          ? dateRange(isoDate(_picked!.start), isoDate(_picked!.end))
                          : k.pickDates,
                      icon: Ionicons.calendarOutline,
                      active: _when == _When.pick,
                      onPressed: _pickWindow,
                    ),
                  ],
                ),
                if (w != null && _when != _When.pick && _when != _When.now)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: MutedText(dateRange(isoDate(w.start), isoDate(w.end))),
                  ),

                // The usual price: the one the job is sent at.
                if (ref != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(color: c.surface2, borderRadius: BorderRadius.circular(18)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          k.usualPrice(p: trimNum(ref), total: ha > 0 ? trimNum((ref * ha).roundToDouble()) : '–'),
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: c.foreground),
                        ),
                        const SizedBox(height: 2),
                        Text(k.priceInfo, style: TextStyle(fontSize: 13, color: c.subtle)),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AppField(label: j.notes, placeholder: j.notesPlaceholder, controller: _notes, minLines: 1, maxLines: 4),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Text(
                      _error!,
                      style: TextStyle(color: c.danger, fontSize: AppFont.sm),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg + 4, AppSpacing.sm, AppSpacing.lg + 4, AppSpacing.sm),
            // The price inside the button: what the farmer agrees to by sending.
            child: AppButton(
              ref != null && ha > 0 ? k.sendTotal(total: fmtMoney(ref * ha)) : k.send,
              icon: Ionicons.paperPlane,
              large: true,
              full: true,
              loading: _saving,
              onPressed: _saving || _work == null ? null : _submit,
            ),
          ),
        ),
      ],
    );
  }
}

/// One work as a photo tile: its name, the usual price, a wheat tick when chosen.
class _WorkTile extends StatelessWidget {
  const _WorkTile({required this.work, required this.selected, required this.onPressed});
  final TractorService work;
  final bool selected;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final k = context.c;
    return Pressable(
      onPressed: onPressed,
      semanticLabel: categoryName(work.name, work.slug),
      child: Container(
        padding: EdgeInsets.all(selected ? 2 : 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: selected ? Border.all(color: k.primary, width: 3) : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(selected ? 15 : 18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PhotoFill(url: work.imageUrl, asset: servicePhotoAsset(work.parentSlug), topFade: 0, bottomFade: 0.7),
              if (selected)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(color: k.accent, shape: BoxShape.circle),
                    child: Icon(Ionicons.checkmark, size: 15, color: k.onAccent),
                  ),
                ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      categoryName(work.name, work.slug),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: displayStyle(size: 17, color: k.onPhoto),
                    ),
                    Text(
                        context.t.home.avgPerHa(price: trimNum(work.referencePricePerHa)),
                        style: TextStyle(fontSize: 12, color: k.onPhoto.withValues(alpha: 0.92)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A saved farm on the map, zoomed in: its field when drawn, else its pin.
class _FarmMap extends StatelessWidget {
  const _FarmMap({required this.farm});
  final Farm farm;
  @override
  Widget build(BuildContext context) {
    final field = farm.boundary?.toJson();
    return MapPicker(
      key: ValueKey('farm-${farm.id}'),
      mode: field != null ? MapMode.polygon : MapMode.point,
      readOnly: true,
      showArea: false,
      centerLat: farm.latitude,
      centerLng: farm.longitude,
      zoom: 15,
      initialPoint: PointResult(farm.latitude, farm.longitude),
      initialBoundary: field,
      height: 220,
    );
  }
}
