// "Traktorum var": one form, one review. A company gives its name and VÖEN, a
// person their FIN and ID card; whoever drives their own tractor adds the
// licence here too, so the operator side comes with it.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/routes.dart';
import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/role.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';
import 'document_picker.dart';
import 'leave_setup.dart';

class OwnerSetupScreen extends StatelessWidget {
  const OwnerSetupScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.t.ownerSetup.title)),
      // Whether a licence is on file already (an edit, or a former operator).
      body: QueryBuilder<OperatorProfile?>(
        queryKey: const ['operator-profile'],
        fetch: TractorApi.operatorProfile,
        builder: (context, q) {
          if (q.loading && q.data == null) return const LoadingView();
          final p = q.data;
          return _OwnerForm(hasLicence: (p?.hasLicenceDocument ?? false) || (p?.licencePhotoUrl ?? '').isNotEmpty, licenceNumber: p?.licenceNumber ?? '');
        },
      ),
    );
  }
}

class _OwnerForm extends ConsumerStatefulWidget {
  const _OwnerForm({required this.hasLicence, required this.licenceNumber});
  final bool hasLicence;
  final String licenceNumber;
  @override
  ConsumerState<_OwnerForm> createState() => _OwnerFormState();
}

class _OwnerFormState extends ConsumerState<_OwnerForm> {
  OwnerProfile? get _p => ref.read(authProvider).user?.ownerProfile;
  late String _kind = _p?.kind ?? 'person';
  late final _name = TextEditingController(text: _p?.businessName ?? '');
  late final _voen = TextEditingController(text: _p?.voen ?? '');
  // The FIN comes back masked; an edit leaves it empty to keep it.
  final _fin = TextEditingController();
  // A person usually drives their own tractor, a company has drivers. A saved
  // answer (or the one given at sign-up) wins, as does a tick by hand.
  late bool _drives = _p?.drivesSelf ?? ownerDrivesSelfHint ?? _kind != 'company';
  late bool _drivesChosen = _p?.drivesSelf != null || ownerDrivesSelfHint != null;
  String? _idDoc, _licence;
  late final _licenceNumber = TextEditingController(text: widget.licenceNumber);
  Map<String, String> _errors = {};
  String? _error;
  bool _saving = false, _sent = false;

  @override
  void dispose() {
    _name.dispose();
    _voen.dispose();
    _fin.dispose();
    _licenceNumber.dispose();
    super.dispose();
  }

  bool get _keepFin => _kind == 'person' && _p?.kind == 'person' && (_p?.fin ?? '').isNotEmpty;

  Future<void> _submit() async {
    final o = context.t.ownerSetup;
    final hasId = _p?.hasIdDocument ?? false;
    if (_kind == 'person' && _idDoc == null && !hasId) return setState(() => _error = o.needId);
    if (_drives && _licence == null && !widget.hasLicence) return setState(() => _error = o.needLicence);
    if (_drives && _licenceNumber.text.trim().isEmpty) return setState(() => _error = context.t.operatorSetup.needLicenceNumber);
    setState(() {
      _saving = true;
      _errors = {};
      _error = null;
    });
    try {
      final fin = _fin.text.trim().toUpperCase();
      final u = await TractorApi.submitOwner(
        kind: _kind,
        businessName: _kind == 'company' ? _name.text.trim() : null,
        voen: _kind == 'company' ? _voen.text.trim() : null,
        fin: _kind == 'person' && fin.isNotEmpty ? fin : null,
        idDocument: _idDoc,
        drivesSelf: _drives,
        licenceDocument: _drives ? _licence : null,
        licenceNumber: _drives ? _licenceNumber.text.trim() : null,
      );
      ref.read(authProvider.notifier).setUser(u);
      queryClient.invalidate(const ['operator-profile']);
      setState(() => _sent = true);
    } on ApiError catch (e) {
      setState(() => _errors = {for (final en in (e.errors ?? {}).entries) en.key: en.value.first});
      if (e.errors == null && mounted) showToast(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final o = t.ownerSetup;
    final c = context.c;
    final u = ref.watch(authProvider).user;
    final status = u?.ownerStatus ?? 'none';

    if (_sent) {
      return ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
        AppCard(
          child: Column(children: [
            Icon(Ionicons.checkmarkCircle, size: 56, color: c.primary),
            const SizedBox(height: AppSpacing.sm),
            Text(o.sentTitle, style: context.tt.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            MutedText(o.sentBody, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            AppButton(o.addTractor, icon: Ionicons.add, full: true, onPressed: () => context.go(Routes.newEquipment)),
            const SizedBox(height: AppSpacing.sm),
            AppButton(o.later, variant: ButtonVariant.ghost, full: true, onPressed: () => leaveSetup(context, ref)),
          ]),
        ),
      ]);
    }

    final ready = _kind == 'company' ? _name.text.trim().isNotEmpty && _voen.text.trim().isNotEmpty : _fin.text.trim().isNotEmpty || _keepFin;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        MutedText(o.intro),
        if (status == 'rejected' && (u?.ownerRejectionReason ?? '').isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          _Note(text: t.accountTypes.reason(reason: u!.ownerRejectionReason!), danger: true),
        ] else if (status == 'pending') ...[
          const SizedBox(height: AppSpacing.md),
          _Note(text: o.sent),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(o.kindLabel, style: context.tt.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            SegmentedPills<String>(
              options: [
                (value: 'person', label: o.kindPerson, icon: Ionicons.personOutline),
                (value: 'company', label: o.kindCompany, icon: Ionicons.businessOutline),
              ],
              value: _kind,
              onChanged: (v) => setState(() {
                _kind = v;
                if (!_drivesChosen) _drives = v != 'company';
              }),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_kind == 'company') ...[
              AppField(
                label: o.businessName,
                placeholder: o.businessNamePlaceholder,
                controller: _name,
                error: _errors['business_name'],
                required: true,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.md),
              AppField(
                label: o.voen,
                placeholder: '1234567890',
                controller: _voen,
                error: _errors['voen'],
                keyboardType: TextInputType.number,
                maxLength: 10,
                required: true,
                onChanged: (_) => setState(() {}),
              ),
            ] else ...[
              AppField(
                label: o.fin,
                placeholder: _keepFin ? _p!.fin! : '5HK2L7P',
                hint: o.finHint,
                controller: _fin,
                error: _errors['fin'],
                maxLength: 7,
                textCapitalization: TextCapitalization.characters,
                required: !_keepFin,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.md),
              DocumentPicker(label: o.idPhoto, hasFile: _p?.hasIdDocument ?? false, onFile: (p) => _idDoc = p),
              if (_errors['id_document'] != null) _ErrorText(_errors['id_document']!),
            ],
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(o.drivesSelf),
              subtitle: Text(o.drivesSelfHint),
              value: _drives,
              onChanged: (v) => setState(() {
                _drives = v;
                _drivesChosen = true;
              }),
            ),
            if (_drives) ...[
              const SizedBox(height: AppSpacing.sm),
              DocumentPicker(label: o.licencePhoto, hasFile: widget.hasLicence, onFile: (p) => _licence = p),
              if (_errors['licence_document'] != null) _ErrorText(_errors['licence_document']!),
              const SizedBox(height: AppSpacing.md),
              LicenceNumberField(controller: _licenceNumber, error: _errors['licence_number']),
            ],
          ]),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(children: [
          Icon(Ionicons.lockClosedOutline, size: 14, color: c.muted),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: Text(o.privacy, style: TextStyle(color: c.muted, fontSize: AppFont.xs))),
        ]),
        if (_error != null) _ErrorText(_error!),
        const SizedBox(height: AppSpacing.lg),
        AppButton(o.submit, icon: Ionicons.paperPlaneOutline, full: true, loading: _saving, onPressed: _saving || !ready ? null : _submit),
        const SizedBox(height: AppSpacing.sm),
        AppButton(o.later, variant: ButtonVariant.ghost, full: true, onPressed: () => leaveSetup(context, ref)),
      ],
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Text(text, style: TextStyle(color: context.c.danger, fontSize: AppFont.sm)),
      );
}

class _Note extends StatelessWidget {
  const _Note({required this.text, this.danger = false});
  final String text;
  final bool danger;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: danger ? context.c.dangerSoft : context.c.amberSoft,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Text(text, style: TextStyle(color: danger ? context.c.danger : context.c.amber, fontSize: AppFont.sm)),
      );
}
