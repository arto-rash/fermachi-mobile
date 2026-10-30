// Create / edit a piece of machinery.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../../widgets/mdi_icons.g.dart';

import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/icons.dart';
import '../../widgets/stepper.dart';
import '../../widgets/chips.dart';
import '../../widgets/map_picker.dart';
import '../../widgets/ui.dart';
import '../tractor/document_picker.dart';

/// Which service functions each equipment type can perform (by category slug).
/// Types absent here (and "Other") accept any service. Kept in sync with the
/// backend `EquipmentController::TYPE_FUNCTIONS`.
const _functionSlugs = <String, List<String>>{
  // The tractor works themselves come from the tractor catalog (with prices);
  // these are the other jobs a tractor does.
  'tractor': ['plowing', 'harrowing', 'planting', 'spraying', 'baling', 'transport', 'soil-cultivation'],
  'harvester': ['harvesting'],
  'drone': ['spraying'],
  'sprayer-rig': ['spraying'],
  'irrigation': [],
};

final _typeIcons = <String, IconData>{
  'tractor': MdiIcons.tractor,
  'harvester': MdiIcons.tractorVariant,
  'drone': MdiIcons.quadcopter,
  'sprayer-rig': MdiIcons.spray,
  'irrigation': MdiIcons.water,
};

IconData _iconFor(Category c) => c.icon != null ? mdi(c.icon, MdiIcons.cog) : (_typeIcons[c.slug] ?? MdiIcons.cog);

List<String>? _allowedFor(String? typeSlug) {
  if (typeSlug == null || typeSlug == 'other') return null;
  return _functionSlugs[typeSlug];
}

const _other = -1; // sentinel for the "Other" type choice

class EquipmentFormScreen extends StatelessWidget {
  const EquipmentFormScreen({super.key, this.id});
  final int? id;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final title = id == null ? t.equipment.navNew : t.equipment.navEdit;
    Widget withData(Equipment? existing) => QueryBuilder<List<Category>>(
      queryKey: Qk.categories('rental'),
      fetch: () => CatalogApi.categories('rental'),
      builder: (context, types) => QueryBuilder<List<Category>>(
        queryKey: Qk.categories('service'),
        fetch: () => CatalogApi.categories('service'),
        builder: (context, fns) => QueryBuilder<TractorCatalog>(
          queryKey: const ['tractor-catalog'],
          fetch: TractorApi.catalog,
          staleTime: const Duration(minutes: 30),
          builder: (context, cat) => _EquipmentForm(
            existing: existing,
            types: types.data ?? const [],
            functions: fns.data ?? const [],
            works: cat.data?.services ?? const [],
          ),
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: id == null
          ? withData(null)
          : QueryBuilder<Equipment>(
              queryKey: Qk.equipmentItem(id!),
              fetch: () => EquipmentApi.get(id!),
              builder: (context, q) => q.loading
                  ? const LoadingView()
                  : q.data == null
                  ? ErrorView(message: q.error != null ? q.errorMessage : t.common.notFound, onRetry: q.refetch)
                  : withData(q.data),
            ),
    );
  }
}

class _EquipmentForm extends StatefulWidget {
  const _EquipmentForm({this.existing, required this.types, required this.functions, this.works = const []});
  final Equipment? existing;
  final List<Category> types, functions;

  /// The tractor works with reference prices (tractor type only).
  final List<TractorService> works;
  @override
  State<_EquipmentForm> createState() => _EquipmentFormState();
}

class _EquipmentFormState extends State<_EquipmentForm> {
  Equipment? get e => widget.existing;
  bool get editing => e != null;

  int _step = 1;
  late int? _type = e?.categoryId ?? (e?.typeOther != null ? _other : null);
  late final _typeOther = TextEditingController(text: e?.typeOther ?? '');
  late final _name = TextEditingController(text: e?.name ?? '');
  late final _serial = TextEditingController(text: e?.serialNumber ?? '');
  late final _notes = TextEditingController(text: e?.notes ?? '');
  late List<int> _fnIds = [...?e?.functionIds];
  Map<String, String> _errors = {};
  bool _saving = false, _deleting = false;

  // Tractor details (FLOWS.md "Traktor işi").
  late final _make = TextEditingController(text: e?.make ?? '');
  late final _model = TextEditingController(text: e?.model ?? '');
  late final _year = TextEditingController(text: e?.year?.toString() ?? '');
  late final _hp = TextEditingController(text: e?.horsepower?.toString() ?? '');
  late final _plate = TextEditingController(text: e?.plateNumber ?? '');
  late final _radius = TextEditingController(text: (e?.serviceRadiusKm ?? 50).toString());
  late PointResult? _base = e?.baseLat != null && e?.baseLng != null ? PointResult(e!.baseLat!, e!.baseLng!) : null;

  /// The texpasport's front and back, private paths once picked (both required for a new tractor).
  String? _texpasport, _texpasportBack;

  /// Chosen works: category id → its price/ha and ha/day fields.
  late final Map<int, (TextEditingController, TextEditingController)> _works = {
    for (final s in e?.services ?? const <EquipmentService>[])
      if (widget.works.any((w) => w.categoryId == s.categoryId))
        s.categoryId: (TextEditingController(text: _num(s.pricePerHa)), TextEditingController(text: _num(s.haPerDay))),
  };

  static String _num(double? v) => v == null ? '' : (v == v.roundToDouble() ? v.round().toString() : v.toString());
  static double? _parse(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));

  bool get _isTractor => _slugOf(_type) == 'tractor';

  /// A tractor needs its texpasport on file (the server checks it on create).
  bool get _needsTexpasport => _isTractor && _texpasport == null && !(e?.hasTexpasport ?? false) && !editing;
  bool get _needsTexpasportBack => _isTractor && _texpasportBack == null && !(e?.hasTexpasportBack ?? false) && !editing;
  int get _total => _isTractor ? 4 : 3;

  @override
  void dispose() {
    for (final c in [_typeOther, _name, _serial, _notes, _make, _model, _year, _hp, _plate, _radius]) {
      c.dispose();
    }
    for (final (a, b) in _works.values) {
      a.dispose();
      b.dispose();
    }
    super.dispose();
  }

  void _toggleWork(TractorService w) => setState(() {
        final cur = _works.remove(w.categoryId);
        if (cur != null) {
          cur.$1.dispose();
          cur.$2.dispose();
        } else {
          _works[w.categoryId] = (TextEditingController(text: _num(w.referencePricePerHa)), TextEditingController());
        }
      });

  Category? get _selectedType => _type == null || _type == _other ? null : widget.types.where((c) => c.id == _type).firstOrNull;

  String? _slugOf(int? choice) {
    if (choice == null) return null;
    if (choice == _other) return 'other';
    return widget.types.where((c) => c.id == choice).firstOrNull?.slug;
  }

  void _pickType(int choice) {
    final allowed = _allowedFor(_slugOf(choice));
    setState(() {
      _type = choice;
      _errors = {};
      // Drop selected functions the new type can't perform.
      if (allowed != null) {
        _fnIds = _fnIds.where((fid) {
          final s = widget.functions.where((c) => c.id == fid).firstOrNull?.slug;
          return s != null && allowed.contains(s);
        }).toList();
      }
      // "Other" waits so the free-text name can be filled in place first.
      if (choice != _other) _step = 2;
    });
  }

  Future<void> _save() async {
    final t = context.t;
    final body = {
      'name': _name.text.trim(),
      'serial_number': _serial.text.trim().isEmpty ? null : _serial.text.trim(),
      'category_id': _type != null && _type != _other ? _type : null,
      'type_other': _type == _other && _typeOther.text.trim().isNotEmpty ? _typeOther.text.trim() : null,
      'function_ids': _fnIds,
      'notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      if (_isTractor) ...{
        'make': _opt(_make),
        'model': _opt(_model),
        'year': int.tryParse(_year.text.trim()),
        'horsepower': int.tryParse(_hp.text.trim()),
        'plate_number': _opt(_plate),
        'texpasport': ?_texpasport,
        'texpasport_back': ?_texpasportBack,
        'service_radius_km': int.tryParse(_radius.text.trim()) ?? 50,
        if (_base != null) 'base_lat': _base!.lat,
        if (_base != null) 'base_lng': _base!.lng,
        // The works with their rates, plus the tractor's other jobs (no rate).
        'services': [
          for (final en in _works.entries) {'category_id': en.key, 'price_per_ha': _parse(en.value.$1), 'ha_per_day': _parse(en.value.$2)},
          for (final id in _fnIds)
            if (!_works.containsKey(id)) {'category_id': id},
        ],
      },
    };
    setState(() => _saving = true);
    try {
      final saved = editing ? await EquipmentApi.update(e!.id, body) : await EquipmentApi.create(body);
      queryClient.invalidate(Qk.equipment);
      if (!mounted) return;
      // A new or changed tractor waits for the admin's check.
      final checking = _isTractor && (!editing || saved.approvalStatus == 'pending');
      final nav = Navigator.of(context);
      context.pop();
      if (checking) showToast(nav.context, t.equipment.checking);
    } on ApiError catch (err) {
      setState(() {
        if (err.errors != null) {
          _errors = {for (final en in err.errors!.entries) en.key: en.value.first};
          if (_errors.containsKey('name') || _errors.containsKey('texpasport') || _errors.containsKey('texpasport_back')) _step = 2;
        } else {
          _step = 2;
          _errors = {'name': err.message};
        }
      });
    } catch (_) {
      setState(() {
        _step = 2;
        _errors = {'name': t.equipment.saveFailed};
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  static String? _opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _delete() async {
    final t = context.t;
    if (!await showConfirm(context, title: t.equipment.remove, message: t.equipment.deleteConfirm, confirmLabel: t.common.delete, destructive: true)) return;
    setState(() => _deleting = true);
    try {
      await EquipmentApi.remove(e!.id);
      queryClient.invalidate(Qk.equipment);
      if (mounted) context.pop();
    } catch (err) {
      if (mounted) unawaited(showAlert(context, t.common.error, err is ApiError ? err.message : t.common.failed));
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  void _next() {
    final t = context.t;
    setState(() => _errors = {});
    if (_step == 1) {
      if (_type == null) return setState(() => _errors = {'type': t.equipment.pickType});
      if (_type == _other && _typeOther.text.trim().isEmpty) return setState(() => _errors = {'type_other': t.common.required});
      return setState(() => _step = 2);
    }
    if (_step == 2) {
      if (_name.text.trim().isEmpty) return setState(() => _errors = {'name': t.equipment.nameRequired});
      if (_needsTexpasport) return setState(() => _errors = {'texpasport': t.equipment.texpasportRequired});
      if (_needsTexpasportBack) return setState(() => _errors = {'texpasport_back': t.equipment.texpasportBackRequired});
      return setState(() => _step = 3);
    }
    if (_step < _total) return setState(() => _step++);
    if (_type == null) {
      return setState(() {
        _step = 1;
        _errors = {'type': t.equipment.pickType};
      });
    }
    if (_name.text.trim().isEmpty) {
      return setState(() {
        _step = 2;
        _errors = {'name': t.equipment.nameRequired};
      });
    }
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final allowed = _allowedFor(_slugOf(_type));
    final visibleFns = widget.functions.where((c) => allowed == null || allowed.contains(c.slug)).toList();
    final sel = _selectedType;
    final typeSummary = _type == _other
        ? (_typeOther.text.trim().isEmpty ? t.equipment.typeOther : _typeOther.text.trim())
        : sel != null
        ? categoryName(sel.name, sel.slug)
        : '–';

    final Widget pane;
    if (_step == 1) {
      pane = StepPane(
        children: [
          StepTitle(t.equipment.typeStepTitle),
          LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - AppSpacing.sm) / 2;
              return Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  // Tractor first: it's what owners add.
                  for (final c in [...widget.types.where((c) => c.slug == 'tractor'), ...widget.types.where((c) => c.slug != 'tractor')])
                    SizedBox(
                      width: w,
                      child: _TypeCard(label: categoryName(c.name, c.slug), icon: _iconFor(c), active: _type == c.id, onPressed: () => _pickType(c.id)),
                    ),
                  SizedBox(
                    width: w,
                    child: _TypeCard(label: t.equipment.typeOther, icon: MdiIcons.dotsHorizontal, active: _type == _other, onPressed: () => _pickType(_other)),
                  ),
                ],
              );
            },
          ),
          if (_type == _other)
            AppField(
              label: t.equipment.otherTypeLabel,
              placeholder: t.equipment.otherTypePlaceholder,
              controller: _typeOther,
              error: _errors['type_other'],
              autofocus: true,
            ),
          if (_errors['type'] != null)
            Text(
              _errors['type']!,
              style: TextStyle(color: context.c.danger, fontSize: AppFont.xs),
            ),
        ],
      );
    } else if (_step == 2) {
      pane = StepPane(
        children: [
          StepTitle(t.equipment.detailsStepTitle),
          AppCard(
            child: Column(
              children: [
                AppField(label: t.equipment.nameLabel, placeholder: t.equipment.namePlaceholder, controller: _name, error: _errors['name'], required: true),
                const SizedBox(height: AppSpacing.md),
                AppField(
                  label: t.equipment.serialLabel,
                  placeholder: t.equipment.serialPlaceholder,
                  controller: _serial,
                  textCapitalization: TextCapitalization.characters,
                ),
                const SizedBox(height: AppSpacing.md),
                AppField(label: t.equipment.notesLabel, placeholder: t.equipment.notesPlaceholder, controller: _notes, minLines: 2, maxLines: 5),
              ],
            ),
          ),
          if (_isTractor)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(t.tractorForm.details),
                  Row(children: [
                    Expanded(child: AppField(label: t.tractorForm.make, placeholder: 'Belarus', controller: _make)),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: AppField(label: t.tractorForm.model, placeholder: '82.1', controller: _model)),
                  ]),
                  const SizedBox(height: AppSpacing.md),
                  Row(children: [
                    Expanded(child: AppField(label: t.tractorForm.year, placeholder: '2019', controller: _year, keyboardType: TextInputType.number)),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: AppField(label: t.tractorForm.horsepower, placeholder: '81', controller: _hp, keyboardType: TextInputType.number)),
                  ]),
                  const SizedBox(height: AppSpacing.md),
                  AppField(label: t.tractorForm.plate, placeholder: '10-AB-123', controller: _plate, textCapitalization: TextCapitalization.characters),
                  const SizedBox(height: AppSpacing.md),
                  Text('${t.equipment.texpasport}${editing ? '' : ' *'}', style: context.tt.labelLarge),
                  const SizedBox(height: 2),
                  MutedText(t.equipment.bothSides),
                  const SizedBox(height: AppSpacing.sm),
                  // Both sides next to each other: tap a tile for the camera.
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: DocumentTile(
                        title: t.equipment.front,
                        hasFile: e?.hasTexpasport ?? false,
                        onFile: (p) => setState(() {
                          _texpasport = p;
                          _errors.remove('texpasport');
                        }),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: DocumentTile(
                        title: t.equipment.back,
                        hasFile: e?.hasTexpasportBack ?? false,
                        onFile: (p) => setState(() {
                          _texpasportBack = p;
                          _errors.remove('texpasport_back');
                        }),
                      ),
                    ),
                  ]),
                  if ((_errors['texpasport'] ?? _errors['texpasport_back']) != null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Text((_errors['texpasport'] ?? _errors['texpasport_back'])!, style: TextStyle(color: context.c.danger, fontSize: AppFont.xs)),
                    ),
                ],
              ),
            ),
          if (visibleFns.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(t.equipment.functionsLabel),
                MutedText(t.equipment.functionsHint),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final c in visibleFns)
                      Pill(
                        categoryName(c.name, c.slug),
                        active: _fnIds.contains(c.id),
                        onPressed: () => setState(() => _fnIds.contains(c.id) ? _fnIds.remove(c.id) : _fnIds.add(c.id)),
                      ),
                  ],
                ),
              ],
            ),
        ],
      );
    } else if (_isTractor && _step == 3) {
      pane = StepPane(
        children: [
          StepTitle(t.tractorForm.works),
          MutedText(t.tractorForm.worksHint),
          for (final w in widget.works) _WorkRow(work: w, fields: _works[w.categoryId], onToggle: () => _toggleWork(w)),
          SectionHeader(t.tractorForm.base),
          MutedText(t.tractorForm.baseHint),
          MapPicker(
            mode: MapMode.point,
            centerLat: _base?.lat ?? 40.4,
            centerLng: _base?.lng ?? 47.7,
            zoom: _base == null ? 6.5 : 10,
            initialPoint: _base,
            height: 260,
            onPoint: (p) => setState(() => _base = p),
          ),
          AppField(label: t.tractorForm.radius, controller: _radius, keyboardType: TextInputType.number),
        ],
      );
    } else {
      pane = StepPane(
        children: [
          StepTitle(t.book.stepConfirm),
          AppCard(
            child: Column(
              children: [
                SummaryRow(icon: Ionicons.construct, label: t.equipment.typeLabel, value: typeSummary),
                SummaryRow(icon: Ionicons.pricetag, label: t.equipment.nameLabel, value: _name.text.isEmpty ? '–' : _name.text),
                if (_isTractor && _works.isNotEmpty)
                  SummaryRow(icon: Ionicons.leaf, label: t.tractorForm.works, value: t.tractorForm.worksCount(n: _works.length)),
                if (_fnIds.isNotEmpty)
                  SummaryRow(
                    icon: Ionicons.build,
                    label: t.equipment.functionsLabel,
                    value: t.equipment.functionsCount(count: _fnIds.length),
                  ),
                if (_serial.text.trim().isNotEmpty) SummaryRow(icon: Ionicons.barcode, label: t.equipment.serialLabel, value: _serial.text.trim()),
              ],
            ),
          ),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Ionicons.navigateCircleOutline, size: 18, color: context.c.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        t.equipment.trackingLabel,
                        style: TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: context.c.foreground),
                      ),
                    ),
                    AppBadge(t.equipment.trackingComingSoon, tone: StatusTone.amber),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                MutedText(t.equipment.trackingNote),
              ],
            ),
          ),
          if (editing)
            AppButton(t.equipment.remove, icon: Ionicons.trashOutline, variant: ButtonVariant.danger, full: true, loading: _deleting, onPressed: _delete),
        ],
      );
    }

    return Column(
      children: [
        StepDots(step: _step, total: _total, onJump: editing ? (s) => setState(() => _step = s) : null),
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
          nextLabel: _step < _total ? t.common.kContinue : t.equipment.save,
          nextIcon: _step < _total ? Ionicons.chevronForward : Ionicons.checkmark,
          nextDisabled: _step == 1 && _type == null,
          nextLoading: _saving,
          onNext: _next,
        ),
      ],
    );
  }
}

/// Illustrated type card (same visual language as the register sector picker).
class _TypeCard extends StatelessWidget {
  const _TypeCard({required this.label, required this.icon, required this.active, required this.onPressed});
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Pressable(
    selected: active,
    onPressed: onPressed,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: context.c.card,
        border: Border.all(color: active ? context.c.primary : context.c.border, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: active ? AppShadow.card : null,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(color: active ? context.c.primary : context.c.primarySoft, shape: BoxShape.circle),
                child: Icon(icon, size: 28, color: active ? context.c.primaryForeground : context.c.primary),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: context.c.foreground),
              ),
            ],
          ),
          if (active)
            Positioned(
              top: -8,
              right: -4,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(color: context.c.primary, shape: BoxShape.circle),
                child: Icon(Ionicons.checkmark, size: 14, color: context.c.primaryForeground),
              ),
            ),
        ],
      ),
    ),
  );
}

/// One tractor work: tap to pick it, then its price (prefilled with the
/// reference) and optional daily pace.
class _WorkRow extends StatelessWidget {
  const _WorkRow({required this.work, required this.fields, required this.onToggle});
  final TractorService work;
  final (TextEditingController, TextEditingController)? fields;
  final VoidCallback onToggle;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final on = fields != null;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Pressable(
          onPressed: onToggle,
          selected: on,
          semanticLabel: categoryName(work.name, work.slug),
          child: Row(children: [
            Icon(on ? Ionicons.checkmarkCircle : Ionicons.ellipseOutline, color: on ? context.c.primary : context.c.muted),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(categoryName(work.name, work.slug), style: TextStyle(fontWeight: FontWeight.w600, color: context.c.foreground)),
            ),
            MutedText(t.tractorForm.reference(price: _EquipmentFormState._num(work.referencePricePerHa))),
          ]),
        ),
        if (on) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(children: [
            Expanded(
              child: AppField(label: t.tractorForm.pricePerHa, controller: fields!.$1, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: AppField(label: t.tractorForm.haPerDay, controller: fields!.$2, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            ),
          ]),
        ],
      ]),
    );
  }
}
