// Display formatters.
//
// Plain helpers (not widgets), so the active locale lives in [Fmt.locale]; the
// locale controller keeps it in sync. Month/weekday names come from our own
// tables because platform `az` data is incomplete (the RN app hit the same).

import 'dart:math' as math;

import 'format_tables.g.dart';
import 'i18n/i18n_runtime.dart';

abstract final class Fmt {
  static AppLocale locale = AppLocale.az;
}

const String kDefaultCurrency = 'AZN';

const _currencySymbols = {'AZN': '₼', 'USD': r'$', 'EUR': '€', 'RUB': '₽', 'TRY': '₺'};

/// Localize a backend category name (stored in Azerbaijani) by its slug.
String categoryName(String? name, String? slug) {
  if (name == null || name.isEmpty) return '';
  if (slug == null) return name;
  return kCategoryNames[Fmt.locale]?[slug] ?? name;
}

/// "Gübrə › Kaliumlu gübrələr › Kalium sulfat", each segment localized.
String categoryPathLabel(Iterable<({String name, String slug})>? path) {
  if (path == null || path.isEmpty) return '';
  return path.map((n) => categoryName(n.name, n.slug)).join(' › ');
}

String sectorName(String? name, String? slug) {
  if (name == null || name.isEmpty) return '';
  if (slug == null) return name;
  return kSectorNames[Fmt.locale]?[slug] ?? name;
}

/// "80 ₼", "837,5 ₼", "1 200 ₼": the same in every locale and on the web
/// (comma for cents, a space between thousands). Unknown currencies put the
/// ISO code first ("GBP 80").
String fmtMoney(num? amount, [String? currency = kDefaultCurrency]) {
  if (amount == null) return '–';
  final ccy = (currency == null || currency.isEmpty ? kDefaultCurrency : currency).toUpperCase();
  final n = fmtAmount(amount);
  final sym = _currencySymbols[ccy];
  return sym != null ? '$n $sym' : '$ccy $n';
}

/// 837.5 → "837,5", 1200 → "1 200", 12.345 → "12,35".
String fmtAmount(num amount) {
  final cents = (amount * 100).round();
  final neg = cents < 0;
  final whole = (cents.abs() ~/ 100).toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ');
  var frac = (cents.abs() % 100).toString().padLeft(2, '0');
  if (frac == '00') {
    frac = '';
  } else if (frac.endsWith('0')) {
    frac = frac.substring(0, 1);
  }
  return '${neg ? '-' : ''}$whole${frac.isEmpty ? '' : ',$frac'}';
}

String fmtCompactMoney(num? amount, [String? currency = kDefaultCurrency]) {
  if (amount == null) return '–';
  final ccy = (currency == null || currency.isEmpty ? kDefaultCurrency : currency).toUpperCase();
  final sym = ccy == 'AZN' ? '₼' : '$ccy ';
  if (amount >= 1000000) return '${(amount / 1000000).toStringAsFixed(1)}M $sym';
  if (amount >= 1000) return '${(amount / 1000).toStringAsFixed(1)}K $sym';
  return '${_trimNum(amount)} $sym';
}

String _trimNum(num n) => n == n.roundToDouble() ? n.round().toString() : n.toString();

String _pad2(int n) => n.toString().padLeft(2, '0');

/// Parses an API timestamp into local time (null-safe).
DateTime? parseIso(String? iso) {
  if (iso == null || iso.isEmpty) return null;
  return DateTime.tryParse(iso)?.toLocal();
}

String _monthShort(DateTime d) => kMonthsShort[Fmt.locale]![d.month - 1];
String _monthLong(DateTime d) => kMonthsLong[Fmt.locale]![d.month - 1];
String _hhmm(DateTime d) => '${_pad2(d.hour)}:${_pad2(d.minute)}';

String fmtDate(String? iso) {
  final d = parseIso(iso);
  if (d == null) return '–';
  return '${_pad2(d.day)} ${_monthShort(d)} ${d.year}';
}

/// "12 Okt" (no year), for headlines and tags.
String fmtDayMonth(String? iso) {
  final d = parseIso(iso);
  if (d == null) return '–';
  return '${d.day} ${_monthShort(d)}';
}

/// A short span for tags: "3–4 Noy" in one month, "31 Okt – 1 Noy" across two.
String fmtShortRange(String? a, String? b) {
  final x = parseIso(a), y = parseIso(b);
  if (x == null) return '–';
  if (y == null || (y.year == x.year && y.month == x.month && y.day == x.day)) return fmtDayMonth(a);
  if (y.year == x.year && y.month == x.month) return '${x.day}–${y.day} ${_monthShort(y)}';
  return '${fmtDayMonth(a)} – ${fmtDayMonth(b)}';
}

/// "İyun 2026".
String fmtMonthYear(DateTime d) => '${_monthLong(d)} ${d.year}';

/// Monday-first short weekday labels.
List<String> weekdayLabels() {
  final w = kWeekdaysShort[Fmt.locale]!;
  return [w[1], w[2], w[3], w[4], w[5], w[6], w[0]];
}

/// "26 İyun, 14:30".
String fmtWhenSummary(DateTime d) => '${d.day} ${_monthLong(d)}, ${_hhmm(d)}';

String fmtDateTime(String? iso) {
  final d = parseIso(iso);
  if (d == null) return '–';
  return '${_pad2(d.day)} ${_monthShort(d)}, ${_hhmm(d)}';
}

String fmtTime(String? iso) {
  final d = parseIso(iso);
  return d == null ? '–' : _hhmm(d);
}

/// "2026-06-26" — local calendar day for grouping chat messages.
String dayKey(String? iso) {
  final d = parseIso(iso);
  if (d == null) return '';
  return '${d.year}-${_pad2(d.month)}-${_pad2(d.day)}';
}

const _relStrings = {
  AppLocale.az: (just: 'indicə', past: '{s} əvvəl', future: '{s} sonra'),
  AppLocale.en: (just: 'just now', past: '{s} ago', future: 'in {s}'),
  AppLocale.ru: (just: 'только что', past: '{s} назад', future: 'через {s}'),
};
const _relUnits = {
  AppLocale.az: (sep: ' ', m: 'dəq', h: 'saat', d: 'gün'),
  AppLocale.en: (sep: '', m: 'm', h: 'h', d: 'd'),
  AppLocale.ru: (sep: ' ', m: 'мин', h: 'ч', d: 'дн'),
};

/// "21 saat əvvəl" / "21h ago" / "21 ч назад".
String relative(String? iso) {
  final d = parseIso(iso);
  if (d == null) return '–';
  final diff = d.difference(DateTime.now()).inMilliseconds;
  final abs = diff.abs();
  final mins = (abs / 60000).round();
  final hrs = (abs / 3600000).round();
  final days = (abs / 86400000).round();
  final past = diff < 0;
  final r = _relStrings[Fmt.locale]!;
  final u = _relUnits[Fmt.locale]!;
  String fmt(int n, String unit) => (past ? r.past : r.future).replaceFirst('{s}', '$n${u.sep}$unit');
  if (mins < 1) return r.just;
  if (mins < 60) return fmt(mins, u.m);
  if (hrs < 24) return fmt(hrs, u.h);
  return fmt(days, u.d);
}

/// Azerbaijani-aware uppercase: "sil" → "SİL", "ışıq" → "IŞIQ".
String azUpper(String s) => s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

String initials(String? name) {
  if (name == null || name.trim().isEmpty) return '?';
  final parts = name.trim().split(RegExp(r'\s+'));
  return azUpper(parts.take(2).map((p) => p.isEmpty ? '' : p[0]).join());
}

/// "soil_type" → "Soil Type".
String titleCase(String? s) {
  if (s == null || s.isEmpty) return '';
  return s.replaceAllMapped(RegExp(r'(^|[-_\s])(\w)'), (m) => '${m.group(1)!.isEmpty ? '' : ' '}${azUpper(m.group(2)!)}');
}

String statusLabel(String? status) {
  if (status == null || status.isEmpty) return '–';
  return kStatusLabels[Fmt.locale]?[status] ??
      kStatusLabels[AppLocale.az]![status] ??
      titleCase(status.replaceAll('_', ' '));
}

/// "/ha", "/saat".
String priceUnitLabel(String? unit) {
  if (unit == null || unit.isEmpty) return '';
  return kPriceUnitLabels[Fmt.locale]?[unit] ?? kPriceUnitLabels[AppLocale.az]![unit] ?? '';
}

double haversineKm(double aLat, double aLng, double bLat, double bLng) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(bLat - aLat);
  final dLng = rad(bLng - aLng);
  final h = math.pow(math.sin(dLat / 2), 2) + math.cos(rad(aLat)) * math.cos(rad(bLat)) * math.pow(math.sin(dLng / 2), 2);
  return r * 2 * math.asin(math.sqrt(h));
}
