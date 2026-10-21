// Create / edit a farm. The map is the
// source of truth for location: a point at the device's position by default,
// or a traced field boundary when "draw boundary" is on.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/api/api_error.dart';
import '../../core/cities.dart';
import '../../core/geo.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/city_picker.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/map_picker.dart';
import '../../widgets/stepper.dart';
import '../../widgets/ui.dart';

/// Loads the farm for editing, or opens a blank form.
class FarmFormScreen extends StatelessWidget {
  const FarmFormScreen({super.key, this.id});
  final int? id;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.nav.addFarm)),
        body: const _FarmForm(),
      );
    }
    return QueryBuilder<Farm>(
      queryKey: Qk.farm(id!),
      fetch: () => FarmApi.get(id!),
      builder: (context, q) => Scaffold(
        appBar: AppBar(title: Text(t.nav.editFarm)),
        body: q.loading
            ? const LoadingView()
            : q.data == null
            ? ErrorView(message: q.error != null ? q.errorMessage : t.common.notFound, onRetry: q.refetch)
            : _FarmForm(farm: q.data),
      ),
    );
  }
}

class _FarmForm extends StatefulWidget {
  const _FarmForm({this.farm});
  final Farm? farm;
  @override
  State<_FarmForm> createState() => _FarmFormState();
}

class _FarmFormState extends State<_FarmForm> {
  Farm? get farm => widget.farm;
  bool get editing => farm != null;

  int _step = 1;
  late final _name = TextEditingController(text: farm?.name ?? '');
  late final _crop = TextEditingController(text: farm?.primaryCrop ?? '');
  late final _soil = TextEditingController(text: farm?.soilType ?? '');
  late final _notes = TextEditingController(text: farm?.notes ?? '');
  late final _size = TextEditingController(text: farm?.sizeHectares != null ? _n(farm!.sizeHectares!) : '');
  // One of Azerbaijan's places (a /cities slug): the nearest to the pin,
  // changeable from the list.
  late String? _region = farm?.region;
  late bool _drawing = farm?.boundary != null;
  PolygonResult? _poly;
  late PointResult? _point = farm != null ? PointResult(farm!.latitude, farm!.longitude) : null;
  late double _centerLat = farm?.latitude ?? kDefaultLat, _centerLng = farm?.longitude ?? kDefaultLng;
  late bool _locating = !editing;
  Map<String, String> _errors = {};
  bool _saving = false, _deleting = false;
  String _lastGeocoded = '';

  static String _n(num n) => n == n.roundToDouble() ? n.round().toString() : n.toString();

  @override
  void initState() {
    super.initState();
    if (!editing) _locate();
  }

  @override
  void dispose() {
    for (final c in [_name, _crop, _soil, _notes, _size]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _locate() async {
    final loc = await getCurrentLocation();
    if (!mounted) return;
    setState(() {
      _centerLat = loc.lat;
      _centerLng = loc.lng;
      if (loc.fromDevice) _point = PointResult(loc.lat, loc.lng);
      _locating = false;
    });
    unawaited(_geocode());
  }

  ({double lat, double lng})? get _coords {
    if (_drawing && _poly != null) return (lat: _poly!.centroidLat, lng: _poly!.centroidLng);
    if (_point != null) return (lat: _point!.lat, lng: _point!.lng);
    return null;
  }

  /// The region nearest the point, from our own list; a moved point picks
  /// again (the list stays one tap away to correct it).
  Future<void> _geocode() async {
    final c = _coords;
    if (c == null) return;
    final key = '${c.lat.toStringAsFixed(4)},${c.lng.toStringAsFixed(4)}';
    if (key == _lastGeocoded) return;
    _lastGeocoded = key;
    try {
      final list = await ProviderScope.containerOf(context, listen: false).read(citiesProvider.future);
      final near = nearestCity(list, c.lat, c.lng);
      if (mounted && near != null && key == _lastGeocoded) setState(() => _region = near.slug);
    } catch (_) {
      // Offline: the member picks from the list.
    }
  }

  /// Toggle on without redrawing keeps an edited farm's existing boundary.
  bool get _keepExistingBoundary => _drawing && _poly == null && editing && farm?.boundary != null;

  Map<String, String> _validateLocation() {
    final t = context.t;
    final e = <String, String>{};
    if (_name.text.trim().isEmpty) e['name'] = t.common.required;
    if (_drawing) {
      if (_poly == null && !_keepExistingBoundary) e['boundary'] = t.farms.drawBoundaryFirst;
    } else if (_point == null) {
      e['location'] = t.farms.pickLocationFirst;
    }
    return e;
  }

  Future<void> _save() async {
    final t = context.t;
    double lat, lng;
    Map<String, dynamic>? boundary;
    double? size;
    if (_drawing && _poly != null) {
      lat = _poly!.centroidLat;
      lng = _poly!.centroidLng;
      boundary = _poly!.boundary;
      size = _poly!.areaHectares; // polygon area wins
    } else if (_keepExistingBoundary) {
      lat = farm!.latitude;
      lng = farm!.longitude;
      boundary = farm!.boundary!.toJson();
      size = farm!.sizeHectares;
    } else {
      lat = _point!.lat;
      lng = _point!.lng;
      size = double.tryParse(_size.text.trim().replaceAll(',', '.'));
    }
    final body = {
      'name': _name.text.trim(),
      'latitude': lat,
      'longitude': lng,
      'size_hectares': size != null && size.isFinite ? size : null,
      'region': _region,
      'primary_crop': _crop.text.trim().isEmpty ? null : _crop.text.trim(),
      'soil_type': _soil.text.trim().isEmpty ? null : _soil.text.trim(),
      'notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      'boundary': boundary,
    };
    setState(() => _saving = true);
    try {
      if (editing) {
        await FarmApi.update(farm!.id, body);
      } else {
        await FarmApi.create(body);
      }
      queryClient.invalidate(Qk.farms);
      if (editing) queryClient.invalidate(Qk.farm(farm!.id));
      if (mounted) context.pop();
    } on ApiError catch (e) {
      setState(() => _errors = e.errors != null ? {for (final en in e.errors!.entries) en.key: en.value.first} : {'name': e.message});
    } catch (_) {
      setState(() => _errors = {'name': t.common.failed});
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final t = context.t;
    if (!await showConfirm(context, title: t.farms.deleteFarm, message: t.farms.deleteFarmConfirm, confirmLabel: t.common.delete, destructive: true)) return;
    setState(() => _deleting = true);
    try {
      await FarmApi.remove(farm!.id);
      queryClient.invalidate(Qk.farms);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) unawaited(showAlert(context, t.farms.couldNotDelete, e is ApiError ? e.message : t.common.error));
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  void _next() {
    setState(() => _errors = {});
    if (_step == 1) {
      final e = _validateLocation();
      if (e.isNotEmpty) return setState(() => _errors = e);
      return setState(() => _step = 2);
    }
    if (_step == 2) return setState(() => _step = 3);
    final e = _validateLocation();
    if (e.isNotEmpty) {
      return setState(() {
        _step = 1;
        _errors = e;
      });
    }
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final String locationSummary;
    if (_drawing) {
      locationSummary = _poly != null ? '${_poly!.areaHectares.toStringAsFixed(2)} ${t.common.ha}' : (_keepExistingBoundary ? t.farms.boundary : '–');
    } else {
      locationSummary = _point != null ? '${_point!.lat.toStringAsFixed(4)}, ${_point!.lng.toStringAsFixed(4)}' : '–';
    }

    final Widget pane;
    if (_step == 1) {
      pane = StepPane(
        children: [
          StepTitle(t.farms.stepLocationTitle),
          AppField(label: t.farms.farmName, placeholder: t.farms.farmNamePlaceholder, controller: _name, error: _errors['name'], required: true),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: FieldLabel(_drawing ? t.farms.boundary : t.common.location)),
                  Text(
                    t.farms.drawFieldBoundary,
                    style: TextStyle(fontSize: AppFont.sm, color: context.c.muted),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Switch.adaptive(value: _drawing, activeTrackColor: context.c.primary, onChanged: (v) => setState(() => _drawing = v)),
                ],
              ),
              MutedText(_drawing ? t.farms.boundaryHint : t.farms.pointHint),
              if (!_locating && !editing && _point == null) MutedText(t.farms.locationUnavailable),
              const SizedBox(height: AppSpacing.sm),
              if (_drawing)
                MapPicker(
                  key: const ValueKey('poly'),
                  mode: MapMode.polygon,
                  centerLat: _centerLat,
                  centerLng: _centerLng,
                  initialBoundary: farm?.boundary?.toJson(),
                  height: 340,
                  onPolygon: (p) {
                    setState(() => _poly = p);
                    _geocode();
                  },
                )
              else
                MapPicker(
                  key: const ValueKey('point'),
                  mode: MapMode.point,
                  centerLat: _centerLat,
                  centerLng: _centerLng,
                  initialPoint: _point,
                  height: 340,
                  onPoint: (p) {
                    setState(() => _point = p);
                    _geocode();
                  },
                ),
              const SizedBox(height: AppSpacing.sm),
              if (_drawing && _poly != null)
                MutedText(
                  '${t.farms.drawnArea}: ${_poly!.areaHectares.toStringAsFixed(2)} ${t.common.ha} · ${t.farms.coordinates}: ${_poly!.centroidLat.toStringAsFixed(4)}, ${_poly!.centroidLng.toStringAsFixed(4)}',
                )
              else if (!_drawing && _point != null)
                MutedText('${t.map.locationSelected}: ${_point!.lat.toStringAsFixed(4)}, ${_point!.lng.toStringAsFixed(4)}'),
              const SizedBox(height: AppSpacing.sm),
              CityPicker(
                label: t.farms.region,
                hint: t.kiss.regionPick,
                value: _region,
                error: _errors['region'],
                onChange: (c) => setState(() => _region = c.slug),
              ),
              if (_errors['boundary'] != null || _errors['location'] != null)
                Text(
                  _errors['boundary'] ?? _errors['location']!,
                  style: TextStyle(fontSize: AppFont.xs, color: context.c.danger),
                ),
            ],
          ),
        ],
      );
    } else if (_step == 2) {
      pane = StepPane(
        children: [
          StepTitle(t.farms.stepDetailsTitle),
          // Manual size only without a drawn boundary, and optional.
          if (!_drawing)
            AppField(
              label: '${t.farms.sizeHectares} ${t.common.optional}',
              placeholder: t.farms.sizePlaceholder,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              controller: _size,
              error: _errors['size_hectares'],
            ),
          AppField(label: t.farms.primaryCrop, placeholder: t.farms.cropPlaceholder, controller: _crop, error: _errors['primary_crop']),
          AppField(label: t.farms.soilType, placeholder: t.farms.soilTypePlaceholder, controller: _soil, error: _errors['soil_type']),
          AppField(label: t.farms.notes, placeholder: t.farms.notesPlaceholder, controller: _notes, error: _errors['notes'], maxLines: 5, minLines: 3),
        ],
      );
    } else {
      pane = StepPane(
        children: [
          StepTitle(t.book.stepConfirm),
          AppCard(
            child: Column(
              children: [
                SummaryRow(icon: Ionicons.leaf, label: t.farms.farmName, value: _name.text.isEmpty ? '–' : _name.text),
                SummaryRow(icon: Ionicons.location, label: t.common.location, value: locationSummary),
                if (_region != null)
                  Consumer(builder: (context, ref, _) {
                    final city = (ref.watch(citiesProvider).value ?? const <City>[]).where((c) => c.slug == _region).firstOrNull;
                    return SummaryRow(icon: Ionicons.map, label: t.farms.region, value: city == null ? _region! : cityName(city, context.locale));
                  }),
                if (_crop.text.trim().isNotEmpty) SummaryRow(icon: Ionicons.nutrition, label: t.farms.primaryCrop, value: _crop.text.trim()),
              ],
            ),
          ),
          if (editing)
            AppButton(t.farms.deleteFarm, icon: Ionicons.trashOutline, variant: ButtonVariant.danger, full: true, loading: _deleting, onPressed: _delete),
        ],
      );
    }

    return Column(
      children: [
        StepDots(step: _step, total: 3, onJump: editing ? (s) => setState(() => _step = s) : null),
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
            child: KeyedSubtree(key: ValueKey(_step), child: pane),
          ),
        ),
        WizardBar(
          onBack: _step > 1
              ? () => setState(() {
                  _errors = {};
                  _step--;
                })
              : null,
          nextLabel: _step < 3 ? t.common.kContinue : (editing ? t.farms.saveChanges : t.farms.saveFarm),
          nextIcon: _step < 3 ? Ionicons.chevronForward : Ionicons.checkmark,
          nextLoading: _saving,
          onNext: _next,
        ),
      ],
    );
  }
}
