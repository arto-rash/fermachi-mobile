// Admin corrections (FLOWS.md "Admin"): an account with its owner and
// operator details, one tractor, and a tractor job's status. Each is logged
// server-side; these sheets only collect the fields.

import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/chips.dart';
import '../../widgets/city_picker.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';
import '../tractor/tractor_order_screen.dart' show trimNum;
import 'admin_common.dart';

Future<void> _sheet(BuildContext context, Widget child) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => Padding(padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom), child: child),
    );

String? _opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
num? _num(TextEditingController c) => num.tryParse(c.text.trim().replaceAll(',', '.'));

/// The first server message for [key] (also nested keys like owner.voen).
Map<String, String> _fieldErrors(ApiError e) => {for (final en in (e.errors ?? const <String, List<String>>{}).entries) en.key: en.value.first};

Widget _gap() => const SizedBox(height: AppSpacing.md);

Widget _errorText(BuildContext context, String? e) => e == null
    ? const SizedBox.shrink()
    : Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Text(e, style: TextStyle(color: context.c.danger, fontSize: AppFont.sm)),
      );

// ---------------------------------------------------------------- Account

/// Name, phone, email, rayon, the three account types, and the owner and
/// operator details ([account] carries them; null when there are none yet).
Future<void> showAdminUserEdit(BuildContext context, User user, TractorAccount? account) =>
    _sheet(context, _UserEdit(user: user, account: account));

class _UserEdit extends StatefulWidget {
  const _UserEdit({required this.user, this.account});
  final User user;
  final TractorAccount? account;
  @override
  State<_UserEdit> createState() => _UserEditState();
}

class _UserEditState extends State<_UserEdit> {
  User get u => widget.user;
  TractorAccountOwner? get o => widget.account?.owner;
  OperatorProfile? get op => widget.account?.operator?.profile;

  late final _name = TextEditingController(text: u.name);
  late final _phone = TextEditingController(text: u.phone ?? '');
  late final _email = TextEditingController(text: u.email ?? '');
  late String? _region = u.region;
  late bool _farmer = u.isFarmer ?? false, _owner = u.isTractorOwner ?? false, _operator = u.isOperator ?? false;

  late String _kind = o?.kind ?? 'person';
  late final _business = TextEditingController(text: o?.businessName ?? '');
  late final _voen = TextEditingController(text: o?.voen ?? '');
  late final _fin = TextEditingController(text: o?.fin ?? '');
  late bool _drives = o?.drivesSelf ?? false;

  late final _licence = TextEditingController(text: op?.licenceNumber ?? '');
  late final _experience = TextEditingController(text: op?.experienceYears?.toString() ?? '');
  late final _radius = TextEditingController(text: op?.radiusKm.toString() ?? '');
  late final _minRate = TextEditingController(text: op?.minRatePerHa == null ? '' : trimNum(op!.minRatePerHa!));
  late final Set<int> _machines = {...?op?.machineTypeIds, ...?op?.machineTypes?.map((c) => c.id)};

  Map<String, String> _errors = {};
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _business, _voen, _fin, _licence, _experience, _radius, _minRate]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final t = context.t;
    setState(() {
      _saving = true;
      _errors = {};
      _error = null;
    });
    try {
      await AdminApi.updateUser(u.id, {
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'email': _opt(_email),
        'region': _region,
        'is_farmer': _farmer,
        'is_tractor_owner': _owner,
        'is_operator': _operator,
        if (_owner)
          'owner': {
            'kind': _kind,
            'business_name': _kind == 'company' ? _opt(_business) : null,
            'voen': _kind == 'company' ? _opt(_voen) : null,
            'fin': _kind == 'person' ? _opt(_fin) : null,
            'drives_self': _drives,
          },
        if (_operator)
          'operator': {
            'licence_number': _opt(_licence),
            'experience_years': _num(_experience)?.toInt(),
            'radius_km': _num(_radius)?.toInt(),
            'min_rate_per_ha': _num(_minRate),
            'machine_type_ids': _machines.toList(),
          },
      });
      queryClient.invalidate(const ['admin']);
      if (!mounted) return;
      final nav = Navigator.of(context);
      nav.pop();
      showToast(nav.context, t.admin.user.saved);
    } on ApiError catch (e) {
      setState(() {
        _errors = _fieldErrors(e);
        _error = _errors.isEmpty ? e.message : _errors.values.first;
      });
    } catch (e) {
      setState(() => _error = adminErr(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final ut = t.admin.user;
    final a = t.adminTractor;
    final os = t.ownerSetup;
    Widget toggle(String label, bool v, ValueChanged<bool> on) =>
        SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: Text(label), value: v, onChanged: (x) => setState(() => on(x)));
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(ut.editTitle, style: context.tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        _gap(),
        AppField(label: ut.name, controller: _name, error: _errors['name'], required: true),
        _gap(),
        AppField(label: ut.phone, controller: _phone, error: _errors['phone'], keyboardType: TextInputType.phone, required: true),
        _gap(),
        AppField(label: ut.email, controller: _email, error: _errors['email'], keyboardType: TextInputType.emailAddress),
        _gap(),
        CityPicker(label: ut.region, hint: t.kiss.regionPick, value: _region, error: _errors['region'], onChange: (c) => setState(() => _region = c.slug)),
        _gap(),
        SectionHeader(ut.types),
        toggle(ut.farmer, _farmer, (v) => _farmer = v),
        toggle(a.owner, _owner, (v) => _owner = v),
        toggle(a.operator, _operator, (v) => _operator = v),
        if (_errors['is_farmer'] != null) _errorText(context, _errors['is_farmer']),
        if (_owner) ...[
          _gap(),
          SectionHeader(a.owner),
          SegmentedPills<String>(
            options: [
              (value: 'person', label: os.kindPerson, icon: Ionicons.personOutline),
              (value: 'company', label: os.kindCompany, icon: Ionicons.businessOutline),
            ],
            value: _kind,
            onChanged: (v) => setState(() => _kind = v),
          ),
          _gap(),
          if (_kind == 'company') ...[
            AppField(label: os.businessName, controller: _business, error: _errors['owner.business_name']),
            _gap(),
            AppField(label: os.voen, controller: _voen, error: _errors['owner.voen'], keyboardType: TextInputType.number, maxLength: 10),
          ] else
            AppField(label: os.fin, controller: _fin, error: _errors['owner.fin'], maxLength: 7, textCapitalization: TextCapitalization.characters),
          toggle(os.drivesSelf, _drives, (v) => _drives = v),
        ],
        if (_operator) ...[
          _gap(),
          SectionHeader(a.operator),
          AppField(label: a.licenceNumber, controller: _licence, error: _errors['operator.licence_number']),
          _gap(),
          Row(children: [
            Expanded(
              child: AppField(label: ut.experienceYears, controller: _experience, error: _errors['operator.experience_years'], keyboardType: TextInputType.number),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: AppField(label: ut.radiusKm, controller: _radius, error: _errors['operator.radius_km'], keyboardType: TextInputType.number)),
          ]),
          _gap(),
          AppField(
            label: ut.minRate,
            controller: _minRate,
            error: _errors['operator.min_rate_per_ha'],
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          _gap(),
          Text(a.machines, style: context.tt.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          QueryBuilder<List<Category>>(
            queryKey: Qk.categories('rental'),
            fetch: () => CatalogApi.categories('rental'),
            builder: (context, q) => Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
              for (final c in q.data ?? const <Category>[])
                Pill(
                  categoryName(c.name, c.slug),
                  active: _machines.contains(c.id),
                  onPressed: () => setState(() => _machines.contains(c.id) ? _machines.remove(c.id) : _machines.add(c.id)),
                ),
            ]),
          ),
        ],
        _errorText(context, _error),
        const SizedBox(height: AppSpacing.lg),
        AppButton(t.common.save, icon: Ionicons.checkmark, full: true, large: true, loading: _saving, onPressed: _saving ? null : _save),
      ]),
    );
  }
}

// ---------------------------------------------------------------- One tractor

/// The tractor's own fields as the owner entered them. The texpasport stays
/// the owner's; an admin's edit keeps the approval as it is.
Future<void> showAdminTractorEdit(BuildContext context, Equipment e) => _sheet(context, _TractorEdit(e: e));

class _TractorEdit extends StatefulWidget {
  const _TractorEdit({required this.e});
  final Equipment e;
  @override
  State<_TractorEdit> createState() => _TractorEditState();
}

class _TractorEditState extends State<_TractorEdit> {
  Equipment get e => widget.e;
  late final _name = TextEditingController(text: e.name);
  late final _make = TextEditingController(text: e.make ?? '');
  late final _model = TextEditingController(text: e.model ?? '');
  late final _year = TextEditingController(text: e.year?.toString() ?? '');
  late final _hp = TextEditingController(text: e.horsepower?.toString() ?? '');
  late final _plate = TextEditingController(text: e.plateNumber ?? '');
  late final _radius = TextEditingController(text: e.serviceRadiusKm?.toString() ?? '');
  late bool _active = e.isActive;
  Map<String, String> _errors = {};
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _make, _model, _year, _hp, _plate, _radius]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final t = context.t;
    if (_name.text.trim().isEmpty) return setState(() => _errors = {'name': t.equipment.nameRequired});
    setState(() {
      _saving = true;
      _errors = {};
      _error = null;
    });
    try {
      await AdminApi.updateEquipment(e.id, {
        'name': _name.text.trim(),
        'make': _opt(_make),
        'model': _opt(_model),
        'year': _num(_year)?.toInt(),
        'horsepower': _num(_hp)?.toInt(),
        'plate_number': _opt(_plate),
        'service_radius_km': _num(_radius)?.toInt(),
        'is_active': _active,
      });
      queryClient.invalidate(const ['admin']);
      if (!mounted) return;
      final nav = Navigator.of(context);
      nav.pop();
      showToast(nav.context, t.adminTractor.saved);
    } on ApiError catch (err) {
      setState(() {
        _errors = _fieldErrors(err);
        _error = _errors.isEmpty ? err.message : _errors.values.first;
      });
    } catch (err) {
      setState(() => _error = adminErr(context, err));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final f = t.tractorForm;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.adminTractor.editTractor, style: context.tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        _gap(),
        AppField(label: t.equipment.nameLabel, controller: _name, error: _errors['name'], required: true),
        _gap(),
        Row(children: [
          Expanded(child: AppField(label: f.make, controller: _make, error: _errors['make'])),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: AppField(label: f.model, controller: _model, error: _errors['model'])),
        ]),
        _gap(),
        Row(children: [
          Expanded(child: AppField(label: f.year, controller: _year, error: _errors['year'], keyboardType: TextInputType.number)),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: AppField(label: f.horsepower, controller: _hp, error: _errors['horsepower'], keyboardType: TextInputType.number)),
        ]),
        _gap(),
        AppField(label: f.plate, controller: _plate, error: _errors['plate_number'], textCapitalization: TextCapitalization.characters),
        _gap(),
        AppField(label: f.radius, controller: _radius, error: _errors['service_radius_km'], keyboardType: TextInputType.number),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(t.adminTractor.active),
          value: _active,
          onChanged: (v) => setState(() => _active = v),
        ),
        _errorText(context, _error),
        const SizedBox(height: AppSpacing.lg),
        AppButton(t.common.save, icon: Ionicons.checkmark, full: true, large: true, loading: _saving, onPressed: _saving ? null : _save),
      ]),
    );
  }
}

// ---------------------------------------------------------------- A job's status

/// The stages an admin can move a tractor job to.
const adminJobTargets = ['open', 'ready', 'in_progress', 'completed', 'cancelled'];

/// Move a tractor job to another stage with a note both sides see.
Future<void> showAdminStatusSheet(BuildContext context, Booking b) => _sheet(context, _StatusSheet(b: b));

class _StatusSheet extends StatefulWidget {
  const _StatusSheet({required this.b});
  final Booking b;
  @override
  State<_StatusSheet> createState() => _StatusSheetState();
}

class _StatusSheetState extends State<_StatusSheet> {
  String? _to;
  final _note = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final bt = context.t.admin.booking;
    if (_note.text.trim().isEmpty) return setState(() => _error = bt.noteRequired);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await AdminApi.setBookingStatus(widget.b.id, _to!, _note.text.trim());
      queryClient.invalidate(const ['admin']);
      queryClient.invalidate(Qk.booking(widget.b.id));
      if (!mounted) return;
      final nav = Navigator.of(context);
      nav.pop();
      showToast(nav.context, bt.statusChanged);
    } on ApiError catch (e) {
      setState(() => _error = e.errors?.values.first.first ?? e.message);
    } catch (e) {
      setState(() => _error = adminErr(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final bt = t.admin.booking;
    final now = widget.b.stage;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(bt.changeStatus, style: context.tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        if (now != null) MutedText('${bt.stage}: ${t.tractorJob.stage[now] ?? now}'),
        _gap(),
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
          for (final s in adminJobTargets)
            if (s != now)
              Pill(
                bt.target[s] ?? s,
                active: _to == s,
                onPressed: () => setState(() {
                  _to = s;
                  _error = null;
                }),
              ),
        ]),
        _gap(),
        AppField(label: bt.note, placeholder: bt.notePlaceholder, controller: _note, required: true, minLines: 2, maxLines: 4, maxLength: 500),
        _errorText(context, _error),
        const SizedBox(height: AppSpacing.lg),
        AppButton(bt.changeStatus, icon: Ionicons.swapHorizontal, full: true, large: true, loading: _saving, onPressed: _saving || _to == null ? null : _save),
      ]),
    );
  }
}

/// Confirm a bank transfer reached our account; the job becomes ready.
Future<bool> confirmPaymentReceived(BuildContext context, Payment p) async {
  final bt = context.t.admin.booking;
  final ok = await showConfirm(
    context,
    title: bt.receivedTitle,
    message: '${fmtMoney(p.amount, p.currency)} · ${bt.receivedBody}',
    confirmLabel: bt.received,
  );
  if (!ok || !context.mounted) return false;
  try {
    await AdminApi.paymentReceived(p.id);
    queryClient.invalidate(const ['admin']);
    if (p.bookingId > 0) queryClient.invalidate(Qk.booking(p.bookingId));
    if (context.mounted) showToast(context, bt.received);
    return true;
  } catch (e) {
    if (context.mounted) showToast(context, adminErr(context, e));
    return false;
  }
}

/// A payment waiting for "Ödəniş alındı".
bool isPendingBankTransfer(Payment p) => p.provider == 'bank' && p.status == 'pending';
