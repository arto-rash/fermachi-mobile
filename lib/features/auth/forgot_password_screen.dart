import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_error.dart';
import '../../core/i18n/locale.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../widgets/otp_field.dart';
import '../../widgets/phone_field.dart';
import '../../widgets/ui.dart';
import 'auth_hero.dart';
import '../../app/routes.dart';

enum _Pane { phone, code, password }

/// Forgotten password over SMS: number → code → new password. The number
/// pane always advances (the API answers the same for unknown numbers).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  _Pane _pane = _Pane.phone;
  String _phone = '';
  String _code = '';
  String? _token;
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  int _resendIn = 60;
  bool _busy = false;
  String? _error, _codeError;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<bool> _sendCode() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await AuthApi.requestOtp(_phone, 'password_reset');
      setState(() => _resendIn = r.resendIn);
      return true;
    } on ApiError catch (e) {
      setState(() => _error = e.fieldError('phone') ?? e.message);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verify(String entered) async {
    setState(() {
      _busy = true;
      _codeError = null;
    });
    try {
      final token = await AuthApi.verifyOtp(_phone, entered, 'password_reset');
      setState(() {
        _token = token;
        _pane = _Pane.password;
      });
    } on ApiError catch (e) {
      setState(() {
        _code = '';
        _codeError = e.fieldError('code') ?? e.message;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitPassword() async {
    final t = context.t;
    if (_password.text.length < 8) return setState(() => _error = t.auth.minPassword);
    if (_password.text != _confirm.text) return setState(() => _error = t.auth.passwordsDontMatch);
    if (_token == null) return setState(() => _pane = _Pane.code);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AuthApi.resetPassword({
        'phone': _phone,
        'otp_token': _token,
        'password': _password.text,
        'password_confirmation': _confirm.text,
      });
      // Every session was revoked server-side: sign in with the new password.
      if (mounted) context.go(Routes.login);
    } on ApiError catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final gap = const SizedBox(height: AppSpacing.lg);
    final children = <Widget>[
      Text(t.auth.resetTitle, style: const TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: AppColors.foreground)),
      gap,
      if (_pane == _Pane.phone) ...[
        PhoneField(label: t.auth.phone, value: _phone, onChangeE164: (v) => _phone = v),
        gap,
        AppButton(t.common.kContinue, loading: _busy, full: true, onPressed: () async {
          if (_phone.isEmpty) return setState(() => _error = t.common.required);
          if (await _sendCode()) setState(() => _pane = _Pane.code);
        }),
      ],
      if (_pane == _Pane.code) ...[
        Text(t.auth.otpSentTo(phone: _phone), textAlign: TextAlign.center, style: const TextStyle(fontSize: AppFont.sm, color: AppColors.muted)),
        gap,
        OtpField(value: _code, onChange: (v) => setState(() => _code = v), error: _codeError, onComplete: _verify),
        gap,
        ResendTimer(seconds: _resendIn, onResend: () async {
          setState(() {
            _code = '';
            _codeError = null;
          });
          await _sendCode();
        }),
      ],
      if (_pane == _Pane.password) ...[
        AppField(label: t.auth.resetNewPassword, placeholder: '••••••••', obscure: true, controller: _password),
        gap,
        AppField(
          label: t.auth.confirmPassword,
          placeholder: '••••••••',
          obscure: true,
          controller: _confirm,
          textInputAction: TextInputAction.go,
          onSubmitted: (_) => _submitPassword(),
        ),
        gap,
        AppButton(t.auth.resetSubmit, loading: _busy, full: true, onPressed: _submitPassword),
      ],
      if (_error != null) ...[gap, Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: AppFont.sm))],
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          child: Column(children: [
            AuthHero(subtitle: t.auth.resetIntro),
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
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                  ),
                ),
              ),
            ),
          ]),
        ),
        // The RN screen had a back header over the hero; keep a way out.
        SafeArea(child: BackButton(color: Colors.white, onPressed: () => context.pop())),
      ]),
    );
  }
}
