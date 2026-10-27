// An operator's working profile: what they drive, how far they go, whether
// they're taking work. The licence photo is what an admin checks before owners
// can invite them.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/chips.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';
import 'document_picker.dart';
import 'leave_setup.dart';

class OperatorSetupScreen extends StatelessWidget {
  const OperatorSetupScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.operatorSetup.title)),
      body: QueryBuilder<OperatorProfile?>(
        queryKey: const ['operator-profile'],
        fetch: TractorApi.operatorProfile,
        builder: (context, q) {
          if (q.loading && q.data == null) return const LoadingView();
          return QueryBuilder<List<Category>>(
            queryKey: Qk.categories('rental'),
            fetch: () => CatalogApi.categories('rental'),
            builder: (context, types) => _OperatorForm(profile: q.data, types: types.data ?? const []),
          );
        },
      ),
    );
  }
}

class _OperatorForm extends ConsumerStatefulWidget {
  const _OperatorForm({this.profile, required this.types});
  final OperatorProfile? profile;
  final List<Category> types;
  @override
  ConsumerState<_OperatorForm> createState() => _OperatorFormState();
}

class _OperatorFormState extends ConsumerState<_OperatorForm> {
  OperatorProfile? get p => widget.profile;
  late final _experience = TextEditingController(text: p?.experienceYears?.toString() ?? '');
  late final _licence = TextEditingController(text: p?.licenceNumber ?? '');
  late final _radius = TextEditingController(text: (p?.radiusKm ?? 50).toString());
  late final _minRate = TextEditingController(text: p?.minRatePerHa == null ? '' : _trim(p!.minRatePerHa!));
  late final _bio = TextEditingController(text: p?.bio ?? '');
  // A new licence goes to private storage; one already on file counts.
  String? _licenceDoc;
  bool get _hasLicence => (p?.hasLicenceDocument ?? false) || (p?.licencePhotoUrl ?? '').isNotEmpty;
  late bool _available = p?.isAvailable ?? true;
  late final Set<int> _machines = {...?p?.machineTypeIds};
  bool _saving = false;
  String? _error;

  static String _trim(double v) => v == v.roundToDouble() ? v.round().toString() : v.toString();

  @override
  void dispose() {
    for (final c in [_experience, _licence, _radius, _minRate, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final t = context.t;
    if (_machines.isEmpty) return setState(() => _error = t.operatorSetup.needMachine);
    if (_licenceDoc == null && !_hasLicence) return setState(() => _error = t.operatorSetup.needPhoto);
    if (_licence.text.trim().isEmpty) return setState(() => _error = t.operatorSetup.needLicenceNumber);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final (_, user) = await TractorApi.saveOperator({
        'experience_years': int.tryParse(_experience.text.trim()),
        'licence_number': _licence.text.trim(),
        'licence_document': _licenceDoc,
        'radius_km': int.tryParse(_radius.text.trim()) ?? 50,
        'is_available': _available,
        'min_rate_per_ha': double.tryParse(_minRate.text.trim().replaceAll(',', '.')),
        'bio': _bio.text.trim().isEmpty ? null : _bio.text.trim(),
        'machine_type_ids': _machines.toList(),
      });
      ref.read(authProvider.notifier).setUser(user);
      queryClient.invalidate(const ['operator-profile']);
      if (mounted) showToast(context, t.operatorSetup.saved);
    } on ApiError catch (e) {
      setState(() => _error = e.errors?.values.first.first ?? e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final o = t.operatorSetup;
    final u = ref.watch(authProvider).user;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        MutedText(o.intro),
        if (u?.operatorStatus == 'rejected' && (u?.operatorRejectionReason ?? '').isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(t.accountTypes.reason(reason: u!.operatorRejectionReason!), style: TextStyle(color: context.c.danger, fontSize: AppFont.sm)),
        ],
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(o.machines),
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
          for (final c in widget.types)
            Pill(categoryName(c.name, c.slug),
                active: _machines.contains(c.id), onPressed: () => setState(() => _machines.contains(c.id) ? _machines.remove(c.id) : _machines.add(c.id))),
        ]),
        const SizedBox(height: AppSpacing.lg),
        DocumentPicker(label: o.licencePhoto, hasFile: _hasLicence, onFile: (p) => _licenceDoc = p),
        const SizedBox(height: AppSpacing.md),
        LicenceNumberField(controller: _licence),
        const SizedBox(height: AppSpacing.xs),
        MutedText(t.ownerSetup.privacy),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          child: Column(children: [
            AppField(label: o.experience, controller: _experience, keyboardType: TextInputType.number),
            const SizedBox(height: AppSpacing.md),
            AppField(label: o.radius, controller: _radius, keyboardType: TextInputType.number),
            const SizedBox(height: AppSpacing.md),
            AppField(label: o.minRate, controller: _minRate, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: AppSpacing.md),
            AppField(label: o.bio, controller: _bio, minLines: 2, maxLines: 5),
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(o.available),
              value: _available,
              onChanged: (v) => setState(() => _available = v),
            ),
          ]),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(_error!, style: TextStyle(color: context.c.danger, fontSize: AppFont.sm)),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppButton(o.save, icon: Ionicons.checkmark, full: true, loading: _saving, onPressed: _saving ? null : _save),
        const SizedBox(height: AppSpacing.sm),
        AppButton(o.later, variant: ButtonVariant.ghost, full: true, onPressed: () => leaveSetup(context, ref)),
      ],
    );
  }
}
