import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/i18n/locale.dart';
import '../../core/theme/tokens.dart';
import '../../widgets/phone_field.dart';
import '../../widgets/ui.dart';
import 'auth_hero.dart';
import '../../app/routes.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  String _phone = '';
  final _password = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = context.t;
    setState(() => _error = null);
    if (_phone.isEmpty || _password.text.isEmpty) {
      setState(() => _error = t.auth.enterCredentials);
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref.read(authProvider.notifier).signIn(_phone, _password.text);
      // The router's gate redirects on the auth change.
    } on ApiError catch (e) {
      setState(() => _error = e.fieldError('phone') ?? e.message);
    } catch (_) {
      setState(() => _error = t.auth.couldNotSignIn);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        child: Column(children: [
          AuthHero(subtitle: t.auth.intro),
          Transform.translate(
            offset: const Offset(0, -44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: FadeInDown(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    boxShadow: AppShadow.raised,
                  ),
                  child: AutofillGroup(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text(t.auth.signIn,
                          style: const TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: AppColors.foreground)),
                      const SizedBox(height: AppSpacing.lg),
                      PhoneField(label: t.auth.phone, value: _phone, onChangeE164: (v) => _phone = v),
                      const SizedBox(height: AppSpacing.lg),
                      AppField(
                        label: t.auth.password,
                        placeholder: '••••••••',
                        obscure: true,
                        controller: _password,
                        textInputAction: TextInputAction.go,
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => _submit(),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: AppSpacing.lg),
                        Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: AppFont.sm)),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(t.auth.signIn, onPressed: _submit, loading: _submitting, full: true),
                      const SizedBox(height: AppSpacing.sm),
                      TextLink(t.auth.forgotPassword, bold: false, onPressed: () => context.push(Routes.forgotPassword)),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        MutedText(t.auth.newHere),
                        const SizedBox(width: 4),
                        TextLink(t.auth.createAccount, onPressed: () => context.go(Routes.register)),
                      ]),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
