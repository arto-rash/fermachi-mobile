import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/i18n/i18n_runtime.dart';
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
      backgroundColor: context.c.background,
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        child: Column(children: [
          // The language menu sits on the photo, top right (as on the web).
          Stack(
            children: [
              AuthHero(subtitle: t.auth.intro),
              Positioned(
                top: MediaQuery.paddingOf(context).top + AppSpacing.sm,
                right: AppSpacing.lg,
                child: const _LanguageMenu(),
              ),
            ],
          ),
          Transform.translate(
            offset: const Offset(0, -44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: FadeInDown(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: context.c.card,
                    border: Border.all(color: context.c.border),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    boxShadow: AppShadow.raised,
                  ),
                  child: AutofillGroup(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text(t.auth.signIn,
                          style: TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: context.c.foreground)),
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
                        Text(_error!, style: TextStyle(color: context.c.danger, fontSize: AppFont.sm)),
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
          // The terms, small and quiet under the card.
          Transform.translate(
            offset: const Offset(0, -28),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl + AppSpacing.md),
              child: const _TermsLine(),
            ),
          ),
        ]),
      ),
    );
  }
}

/// "AZ ▾": the app's language, before signing in.
class _LanguageMenu extends ConsumerWidget {
  const _LanguageMenu();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return PopupMenuButton<AppLocale>(
      tooltip: context.t.profile.language,
      onSelected: ref.read(localeProvider.notifier).set,
      itemBuilder: (_) => [
        for (final l in AppLocale.values)
          PopupMenuItem(
            value: l,
            child: Row(children: [
              Expanded(child: Text(l.label)),
              if (l == locale) Icon(Ionicons.checkmark, size: 16, color: context.c.primary),
            ]),
          ),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: context.c.card, borderRadius: BorderRadius.circular(AppRadius.pill)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(locale.label, style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w800, color: context.c.foreground)),
          const SizedBox(width: 4),
          Icon(Ionicons.chevronDown, size: 14, color: context.c.foreground),
        ]),
      ),
    );
  }
}

/// "Davam etməklə İstifadə şərtləri və Məxfilik siyasəti ilə razılaşırsınız."
class _TermsLine extends StatelessWidget {
  const _TermsLine();
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final base = TextStyle(fontSize: AppFont.xs, color: context.c.muted, height: 1.5);
    final link = base.copyWith(decoration: TextDecoration.underline);
    Widget linkTo(String text, String route) => Semantics(
          link: true,
          child: GestureDetector(onTap: () => context.push(route), child: Text(text, style: link)),
        );
    return Text.rich(
      textAlign: TextAlign.center,
      TextSpan(style: base, children: [
        TextSpan(text: '${t.legal.agreePrefix} '),
        WidgetSpan(alignment: PlaceholderAlignment.baseline, baseline: TextBaseline.alphabetic, child: linkTo(t.legal.terms, Routes.legalTerms)),
        TextSpan(text: ' ${t.legal.agreeAnd} '),
        WidgetSpan(alignment: PlaceholderAlignment.baseline, baseline: TextBaseline.alphabetic, child: linkTo(t.legal.privacy, Routes.legalPrivacy)),
        TextSpan(text: t.legal.agreeSuffix),
      ]),
    );
  }
}
