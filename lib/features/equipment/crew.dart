// A company's operators (FLOWS.md "Traktor işi" → Şirkət operatorları): the
// company assigns drivers to its tractors; a driver sees those tractors in
// Traktorlarım, takes jobs with them, and can leave one.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import '../../core/api/api_error.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/phone_field.dart';
import '../../widgets/ui.dart';

/// Only an approved company owner manages operators: worth asking GET /crew
/// (403 otherwise). The sign-in answer has no owner profile, so a missing one
/// still asks.
bool mayHaveCrew(User? u) =>
    u?.isTractorOwner == true && u?.ownerStatus == 'approved' && (u?.ownerProfile == null || u?.ownerProfile?.kind == 'company');

void _refresh() {
  queryClient.invalidate(Qk.crew);
  queryClient.invalidate(Qk.equipment);
}

String _err(BuildContext context, Object e) =>
    e is ApiError ? (e.errors?.entries.where((x) => x.key != 'code').firstOrNull?.value.firstOrNull ?? e.message) : context.t.common.failed;

/// "+994 50 100 00 04", or the number as given.
String _phoneText(String p) {
  try {
    final n = PhoneNumber.parse(p);
    return '+${n.countryCode} ${n.formatNsn()}';
  } catch (_) {
    return p;
  }
}

bool _coversAll(Iterable<int> ids, List<PersonRef> tractors) => tractors.isNotEmpty && tractors.every((t) => ids.contains(t.id));

/// Opens the add / edit sheet. [tractorId] pre-sets a new operator to one tractor.
Future<void> openCrewSheet(BuildContext context, {CrewMember? member, int? tractorId}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: QueryBuilder<Crew>(
          queryKey: Qk.crew,
          fetch: CrewApi.list,
          builder: (context, q) => q.data == null
              ? SizedBox(height: 200, child: q.error != null ? ErrorView(message: q.errorMessage, onRetry: q.refetch) : const LoadingView())
              : _CrewSheet(tractors: q.data!.tractors, member: member, tractorId: tractorId),
        ),
      ),
    );

/// "Operatorlar" on the company's Traktorlarım: who drives, and how many tractors.
class CrewCard extends StatelessWidget {
  const CrewCard({super.key, required this.crew});
  final Crew crew;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(Ionicons.peopleOutline, size: 18, color: c.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(t.crew.title, style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w700, color: c.foreground))),
          ]),
          const SizedBox(height: AppSpacing.sm),
          if (crew.members.isEmpty) MutedText(t.crew.empty),
          for (final m in crew.members)
            Pressable(
              onPressed: () => unawaited(openCrewSheet(context, member: m)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Row(children: [
                  Avatar(name: m.name, uri: m.avatarUrl, size: 40),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(m.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: c.foreground)),
                      MutedText([
                        if (m.phone != null) _phoneText(m.phone!),
                        _coversAll(m.equipmentIds, crew.tractors) ? t.crew.allTractors : t.crew.tractors(n: m.equipmentIds.length),
                      ].join(' · ')),
                    ]),
                  ),
                  Icon(Ionicons.chevronForward, size: 18, color: c.muted),
                ]),
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(t.crew.add, icon: Ionicons.add, variant: ButtonVariant.outline, full: true,
              onPressed: () => unawaited(openCrewSheet(context))),
        ]),
      ),
    );
  }
}

/// One sheet to add or edit: phone (looked up), name for a new account, and
/// the tractors they drive.
class _CrewSheet extends StatefulWidget {
  const _CrewSheet({required this.tractors, this.member, this.tractorId});
  final List<PersonRef> tractors;
  final CrewMember? member;
  final int? tractorId;
  @override
  State<_CrewSheet> createState() => _CrewSheetState();
}

class _CrewSheetState extends State<_CrewSheet> {
  String _phone = '';
  final _name = TextEditingController();
  final _surname = TextEditingController();
  String get _fullName => '${_name.text.trim()} ${_surname.text.trim()}'.trim();
  late final Set<int> _picked = widget.member != null
      ? widget.member!.equipmentIds.toSet()
      : widget.tractorId != null
          ? {widget.tractorId!}
          : widget.tractors.map((e) => e.id).toSet();
  CrewLookup? _found;
  Timer? _debounce;
  int _seq = 0;
  bool _saving = false;
  Map<String, String> _errors = {};

  bool get _editing => widget.member != null;
  bool get _all => _coversAll(_picked, widget.tractors);
  String get _digits => _phone.replaceAll(RegExp(r'\D'), '');

  /// An Azerbaijani mobile is 994 + 9 digits; elsewhere, wait for 10.
  bool get _complete => _digits.startsWith('994') ? _digits.length == 12 : _digits.length >= 10;

  @override
  void dispose() {
    _debounce?.cancel();
    _name.dispose();
    _surname.dispose();
    super.dispose();
  }

  void _onPhone(String v) {
    _phone = v;
    _debounce?.cancel();
    final seq = ++_seq;
    setState(() {
      _found = null;
      _errors = {..._errors}..remove('phone');
    });
    if (!_complete) return;
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        final r = await CrewApi.lookup(_phone);
        if (mounted && seq == _seq) setState(() => _found = r);
      } catch (_) {
        // The lookup only helps (e.g. throttled): ask for a name, saving still checks the number.
        if (mounted && seq == _seq) setState(() => _found = const CrewLookup(exists: false));
      }
    });
  }

  bool get _canSave {
    if (_picked.isEmpty || _saving) return false;
    if (_editing) return true;
    return _complete && _found != null && (_found!.exists || (_name.text.trim().isNotEmpty && _surname.text.trim().isNotEmpty));
  }

  Json get _assignment => _all ? {'all': true} : {'equipment_ids': _picked.toList()};

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _errors = {};
    });
    try {
      if (_editing) {
        await CrewApi.update(widget.member!.id, _assignment);
      } else {
        await CrewApi.add({'phone': _phone, if (_found?.exists != true) 'name': _fullName, ..._assignment});
      }
      _refresh();
      if (!mounted) return;
      final nav = Navigator.of(context);
      nav.pop();
      showToast(nav.context, context.t.crew.saved);
    } catch (e) {
      if (!mounted) return;
      final fields = e is ApiError ? {for (final x in (e.errors ?? const <String, List<String>>{}).entries) if (x.value.isNotEmpty) x.key: x.value.first} : <String, String>{};
      // Field errors show on their fields; anything else below the button.
      setState(() => _errors = fields.keys.any(const ['phone', 'name', 'equipment_ids'].contains) ? fields : {'_': _err(context, e)});
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove() async {
    final t = context.t;
    final m = widget.member!;
    final ok = await showConfirm(context, title: t.crew.removeTitle, message: t.crew.removeBody(name: m.name), confirmLabel: t.crew.remove, destructive: true);
    if (!ok || !mounted) return;
    setState(() => _saving = true);
    try {
      await CrewApi.remove(m.id);
      _refresh();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _errors = {'_': _err(context, e)});
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _toggle(int id, bool on) => setState(() => on ? _picked.add(id) : _picked.remove(id));

  Widget _check(String label, bool value, ValueChanged<bool> onChanged, {bool bold = false}) => Pressable(
        onPressed: () => onChanged(!value),
        child: SizedBox(
          height: 48,
          child: Row(children: [
            Checkbox.adaptive(value: value, activeColor: context.c.primary, onChanged: (v) => onChanged(v ?? false)),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w500, color: context.c.foreground)),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = context.c;
    final m = widget.member;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(m?.name ?? t.crew.add, style: context.tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: AppSpacing.md),
        if (m != null)
          Row(children: [
            Avatar(name: m.name, uri: m.avatarUrl, size: 40),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: MutedText(m.phone == null ? '' : _phoneText(m.phone!))),
          ])
        else ...[
          PhoneField(label: t.auth.phone, value: _phone, onChangeE164: _onPhone, error: _errors['phone']),
          if (_found != null) ...[
            const SizedBox(height: AppSpacing.md),
            if (_found!.exists)
              Row(children: [
                Expanded(child: Text(_found!.name ?? '', style: TextStyle(fontWeight: FontWeight.w700, color: c.foreground))),
                AppBadge(t.crew.hasAccount, tone: StatusTone.green),
              ])
            else ...[
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: AppField(
                    label: t.crew.name,
                    placeholder: t.auth.firstNamePlaceholder,
                    controller: _name,
                    error: _errors['name'],
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppField(
                    label: t.crew.surname,
                    placeholder: t.auth.lastNamePlaceholder,
                    controller: _surname,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ]),
              const SizedBox(height: AppSpacing.xs),
              MutedText('${t.auth.nameHint} ${t.crew.newAccount}'),
            ],
          ],
        ],
        const SizedBox(height: AppSpacing.lg),
        FieldLabel(t.crew.tractorsLabel),
        _check(t.crew.assignAll, _all, (on) => setState(() => on ? _picked.addAll(widget.tractors.map((e) => e.id)) : _picked.clear()), bold: true),
        const AppDivider(),
        for (final tr in widget.tractors) _check(tr.name, _picked.contains(tr.id), (on) => _toggle(tr.id, on)),
        if (_errors['equipment_ids'] case final e?) Text(e, style: TextStyle(color: c.danger, fontSize: AppFont.sm)),
        if (_errors['_'] case final e?) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(e, style: TextStyle(color: c.danger, fontSize: AppFont.sm)),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppButton(t.common.save, full: true, loading: _saving, onPressed: _canSave ? _save : null),
        if (m != null) ...[
          const SizedBox(height: AppSpacing.sm),
          AppButton(t.crew.remove, full: true, variant: ButtonVariant.ghost, onPressed: _saving ? null : _remove),
        ],
      ]),
    );
  }
}

/// A company tractor I drive: leave it (with a confirm).
class LeaveTractorButton extends StatefulWidget {
  const LeaveTractorButton({super.key, required this.item});
  final Equipment item;
  @override
  State<LeaveTractorButton> createState() => _LeaveTractorButtonState();
}

class _LeaveTractorButtonState extends State<LeaveTractorButton> {
  bool _busy = false;

  Future<void> _leave() async {
    final t = context.t;
    final ok = await showConfirm(context, title: t.crew.leaveTitle, message: t.crew.leaveBody, confirmLabel: t.crew.leave, destructive: true);
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await EquipmentApi.leave(widget.item.id);
      _refresh();
    } catch (e) {
      if (mounted) showToast(context, _err(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      AppButton(context.t.crew.leave, small: true, variant: ButtonVariant.outline, loading: _busy, onPressed: _busy ? null : _leave);
}
