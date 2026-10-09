// Becoming a Texnika sahibi: the company behind the fleet. An admin checks the
// VÖEN before the owner can make offers on jobs.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/routes.dart';
import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/i18n/locale.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';

class OwnerSetupScreen extends ConsumerStatefulWidget {
  const OwnerSetupScreen({super.key});
  @override
  ConsumerState<OwnerSetupScreen> createState() => _OwnerSetupScreenState();
}

class _OwnerSetupScreenState extends ConsumerState<OwnerSetupScreen> {
  late final _name = TextEditingController(text: ref.read(authProvider).user?.sellerProfile?.businessName ?? '');
  late final _voen = TextEditingController(text: ref.read(authProvider).user?.sellerProfile?.voen ?? '');
  Map<String, String> _errors = {};
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _voen.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = context.t;
    setState(() {
      _saving = true;
      _errors = {};
    });
    try {
      final u = await TractorApi.submitOwner(businessName: _name.text.trim(), voen: _voen.text.trim());
      ref.read(authProvider.notifier).setUser(u);
      if (mounted) showToast(context, t.ownerSetup.sent);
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
    final u = ref.watch(authProvider).user;
    final status = u?.ownerStatus ?? 'none';
    return Scaffold(
      appBar: AppBar(title: Text(t.ownerSetup.title)),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          MutedText(t.ownerSetup.intro),
          if (status == 'rejected' && (u?.ownerRejectionReason ?? '').isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _Note(text: t.accountTypes.reason(reason: u!.ownerRejectionReason!), danger: true),
          ] else if (status == 'pending') ...[
            const SizedBox(height: AppSpacing.md),
            _Note(text: t.ownerSetup.sent),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(children: [
              AppField(
                label: t.ownerSetup.businessName,
                placeholder: t.ownerSetup.businessNamePlaceholder,
                controller: _name,
                error: _errors['business_name'],
                required: true,
              ),
              const SizedBox(height: AppSpacing.md),
              AppField(
                label: t.ownerSetup.voen,
                placeholder: '1234567890',
                controller: _voen,
                error: _errors['voen'],
                keyboardType: TextInputType.number,
                required: true,
              ),
            ]),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(t.ownerSetup.submit, icon: Ionicons.paperPlaneOutline, full: true, loading: _saving, onPressed: _saving ? null : _submit),
          const SizedBox(height: AppSpacing.sm),
          AppButton(t.ownerSetup.myTractors,
              icon: Ionicons.construct, variant: ButtonVariant.outline, full: true, onPressed: () => context.push(Routes.equipment)),
        ],
      ),
    );
  }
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
