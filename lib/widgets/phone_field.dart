import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ionicons/ionicons.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import '../core/countries.g.dart';
import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import 'ui.dart';

/// Regional-indicator flag emoji for an ISO alpha-2 code ("AZ" → 🇦🇿).
String flagEmoji(String code) {
  final up = code.toUpperCase();
  if (!RegExp(r'^[A-Z]{2}$').hasMatch(up)) return '';
  return String.fromCharCodes(up.codeUnits.map((c) => 127397 + c));
}

IsoCode? _iso(String code) {
  for (final c in IsoCode.values) {
    if (c.name == code) return c;
  }
  return null;
}

/// National number grouped the international way ("50 123 45 67").
String _formatNational(String raw, String country) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return '';
  final iso = _iso(country);
  if (iso == null) return digits;
  try {
    return PhoneNumber(isoCode: iso, nsn: digits).formatNsn();
  } catch (_) {
    return digits;
  }
}

({String country, String national}) _parseInitial(String value, String fallback) {
  if (value.trim().isEmpty) return (country: fallback, national: '');
  try {
    final p = PhoneNumber.parse(value.trim());
    return (country: p.isoCode.name, national: _formatNational(p.nsn, p.isoCode.name));
  } catch (_) {
    return (country: fallback, national: '');
  }
}

/// International phone input: a country button (flag + dial code) opening a
/// searchable picker, and a national field formatted as-you-type. Emits the
/// E.164 string via [onChangeE164].
class PhoneField extends StatefulWidget {
  const PhoneField({super.key, this.label, required this.value, required this.onChangeE164, this.error, this.defaultCountry = 'AZ'});
  final String? label;
  final String value;
  final ValueChanged<String> onChangeE164;
  final String? error;
  final String defaultCountry;

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  late String _country;
  late final TextEditingController _ctl;
  String _lastEmitted = '';

  @override
  void initState() {
    super.initState();
    final init = _parseInitial(widget.value, widget.defaultCountry);
    _country = init.country;
    _ctl = TextEditingController(text: init.national);
    _lastEmitted = widget.value;
  }

  @override
  void didUpdateWidget(covariant PhoneField old) {
    super.didUpdateWidget(old);
    // A value that isn't our own echo came from the parent (demo chip, reset).
    if (widget.value != _lastEmitted) {
      final next = _parseInitial(widget.value, widget.defaultCountry);
      _country = next.country;
      _ctl.text = next.national;
      _lastEmitted = widget.value;
    }
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  String get _dial => kPhoneCountries[_country]?.dial ?? '';

  void _emit(String national, String country) {
    final digits = national.replaceAll(RegExp(r'\D'), '');
    var next = '';
    if (digits.isNotEmpty) {
      final iso = _iso(country);
      try {
        next = iso == null ? '+${kPhoneCountries[country]?.dial}$digits' : PhoneNumber.parse(digits, callerCountry: iso).international;
      } catch (_) {
        next = '+${kPhoneCountries[country]?.dial ?? ''}$digits';
      }
    }
    _lastEmitted = next;
    widget.onChangeE164(next);
  }

  void _onType(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final max = kPhoneCountries[_country]?.maxDigits ?? 15;
    if (digits.length > max) {
      // Undo the extra keystroke: cap at the country's maximum.
      final capped = _formatNational(digits.substring(0, max), _country);
      _ctl.value = TextEditingValue(text: capped, selection: TextSelection.collapsed(offset: capped.length));
      return;
    }
    final formatted = _formatNational(raw, _country);
    if (formatted != raw) {
      _ctl.value = TextEditingValue(text: formatted, selection: TextSelection.collapsed(offset: formatted.length));
    }
    _emit(formatted, _country);
  }

  Future<void> _pick() async {
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CountrySheet(selected: _country),
    );
    if (code == null || !mounted) return;
    setState(() => _country = code);
    final re = _formatNational(_ctl.text, code);
    _ctl.text = re;
    _emit(re, code);
  }

  @override
  Widget build(BuildContext context) {
    final err = widget.error != null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      if (widget.label != null) ...[FieldLabel(widget.label!), const SizedBox(height: 6)],
      IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Pressable(
            onPressed: _pick,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: err ? AppColors.danger : AppColors.border),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(children: [
                Text(flagEmoji(_country), style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 5),
                Text('+$_dial',
                    style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: AppColors.foreground)),
                const SizedBox(width: 5),
                const Icon(Ionicons.chevronDown, size: 14, color: AppColors.muted),
              ]),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              controller: _ctl,
              onChanged: _onType,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d ]'))],
              autofillHints: const [AutofillHints.telephoneNumberNational],
              style: const TextStyle(fontSize: AppFont.base, color: AppColors.foreground),
              decoration: fieldDecoration(hint: '50 123 45 67', error: err),
            ),
          ),
        ]),
      ),
      if (err) ...[
        const SizedBox(height: 6),
        Text(widget.error!, style: const TextStyle(fontSize: AppFont.xs, color: AppColors.danger)),
      ],
    ]);
  }
}

String _foldName(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[àáâãäå]'), 'a')
    .replaceAll(RegExp('[èéêë]'), 'e')
    .replaceAll(RegExp('[ìíîï]'), 'i')
    .replaceAll(RegExp('[òóôõö]'), 'o')
    .replaceAll(RegExp('[ùúûü]'), 'u')
    .replaceAll('ç', 'c')
    .replaceAll('ş', 's')
    .replaceAll('ğ', 'g')
    .replaceAll('ə', 'e')
    .replaceAll('ı', 'i');

class _CountrySheet extends StatefulWidget {
  const _CountrySheet({required this.selected});
  final String selected;
  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final mq = MediaQuery.of(context);
    final all = kCountriesByLocale[context.locale]!.where((c) => kPhoneCountries.containsKey(c.code));
    final q = _foldName(_q.trim().replaceFirst(RegExp(r'^\+'), ''));
    final list = q.isEmpty
        ? all.toList()
        : all.where((c) => _foldName(c.name).contains(q) || kPhoneCountries[c.code]!.dial.contains(q)).toList();
    return Padding(
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: mq.size.height * 0.78),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        padding: EdgeInsets.only(top: AppSpacing.md, bottom: mq.padding.bottom + AppSpacing.md),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
            child: Row(children: [
              Expanded(
                child: Text(t.auth.phoneCountry,
                    style: const TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: AppColors.foreground)),
              ),
              Pressable(
                onPressed: () => Navigator.pop(context),
                semanticLabel: context.t.common.close,
                child: const Icon(Ionicons.close, size: 24, color: AppColors.muted),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
            child: TextField(
              autofocus: true,
              onChanged: (v) => setState(() => _q = v),
              style: const TextStyle(fontSize: AppFont.base),
              decoration: fieldDecoration(hint: t.auth.phoneSearch),
            ),
          ),
          Flexible(
            child: ListView.builder(
              itemCount: list.length,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
              itemBuilder: (_, i) {
                final c = list[i];
                final on = c.code == widget.selected;
                return Pressable(
                  onPressed: () => Navigator.pop(context, c.code),
                  child: Container(
                    color: on ? AppColors.primarySoft : Colors.transparent,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                    child: Row(children: [
                      Text(flagEmoji(c.code), style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(c.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: AppFont.base, color: AppColors.foreground)),
                      ),
                      Text('+${kPhoneCountries[c.code]!.dial}',
                          style: const TextStyle(fontSize: AppFont.base, color: AppColors.muted, fontWeight: FontWeight.w600)),
                      if (on) ...[const SizedBox(width: AppSpacing.md), const Icon(Ionicons.checkmark, size: 18, color: AppColors.primary)],
                    ]),
                  ),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
