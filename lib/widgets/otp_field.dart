import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import 'ui.dart';

/// The 6-digit SMS code. The boxes are painted from the value; one real
/// (transparent) TextField covers the row so paste, iOS one-time-code
/// suggestions and Android SMS autofill all work. Port of OtpField.tsx.
class OtpField extends StatefulWidget {
  const OtpField({super.key, required this.value, required this.onChange, this.length = 6, this.error, this.onComplete, this.autofocus = true});
  final String value;
  final ValueChanged<String> onChange;
  final int length;
  final String? error;

  /// Fired once the last digit lands, so the member need not press Continue.
  final ValueChanged<String>? onComplete;
  final bool autofocus;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  late final TextEditingController _ctl = TextEditingController(text: widget.value);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant OtpField old) {
    super.didUpdateWidget(old);
    if (widget.value != _ctl.text) _ctl.text = widget.value;
  }

  @override
  void dispose() {
    _ctl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed(String v) {
    // No maxLength: it would truncate a pasted SMS body before digits are
    // extracted. Strip, then slice.
    final digits = v.replaceAll(RegExp(r'\D'), '');
    final next = digits.length > widget.length ? digits.substring(0, widget.length) : digits;
    if (next != v) _ctl.value = TextEditingValue(text: next, selection: TextSelection.collapsed(offset: next.length));
    widget.onChange(next);
    if (next.length == widget.length) widget.onComplete?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.value;
    final err = widget.error != null;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Stack(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < widget.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            Builder(builder: (_) {
              final active = _focus.hasFocus && (i == v.length || (i == widget.length - 1 && v.length == widget.length));
              return Container(
                width: 46,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    width: active ? 2 : 1,
                    color: err ? AppColors.danger : (active ? AppColors.primary : AppColors.border),
                  ),
                ),
                child: Text(i < v.length ? v[i] : '',
                    style: const TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: AppColors.foreground)),
              );
            }),
          ],
        ]),
        Positioned.fill(
          child: TextField(
            controller: _ctl,
            focusNode: _focus,
            autofocus: widget.autofocus,
            onChanged: _changed,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            showCursor: false,
            enableInteractiveSelection: true,
            style: const TextStyle(color: Colors.transparent, fontSize: 1),
            decoration: const InputDecoration(border: InputBorder.none, counterText: ''),
          ),
        ),
      ]),
      if (err) ...[
        const SizedBox(height: 6),
        Text(widget.error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.danger, fontSize: AppFont.sm)),
      ],
    ]);
  }
}

/// "Resend in 42 s" / "Resend".
class ResendTimer extends StatefulWidget {
  const ResendTimer({super.key, required this.seconds, required this.onResend});
  final int seconds;
  final VoidCallback onResend;
  @override
  State<ResendTimer> createState() => _ResendTimerState();
}

class _ResendTimerState extends State<ResendTimer> {
  late int _left = widget.seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _tick();
  }

  @override
  void didUpdateWidget(covariant ResendTimer old) {
    super.didUpdateWidget(old);
    if (old.seconds != widget.seconds) {
      _left = widget.seconds;
      _tick();
    }
  }

  void _tick() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left <= 0) return t.cancel();
      setState(() => _left--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    if (_left > 0) {
      return Text(t.auth.otpResendIn(seconds: '$_left'),
          textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: AppFont.sm));
    }
    return TextLink(t.auth.otpResend, onPressed: () {
      widget.onResend();
    });
  }
}
