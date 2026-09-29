enum AppLocale {
  az('AZ'),
  en('EN'),
  ru('RU');

  const AppLocale(this.label);
  final String label;

  static AppLocale? tryParse(String? v) {
    for (final l in AppLocale.values) {
      if (l.name == v) return l;
    }
    return null;
  }
}

const AppLocale kDefaultLocale = AppLocale.az;

final RegExp _placeholder = RegExp(r'\{(\w+)\}');

/// Replaces `{name}` with vars[name]; unknown placeholders are left as-is,
/// exactly like the RN translator.
String interpolate(String s, Map<String, Object?> vars) {
  if (vars.isEmpty) return s;
  return s.replaceAllMapped(_placeholder, (m) {
    final name = m.group(1)!;
    return vars.containsKey(name) ? '${vars[name]}' : m.group(0)!;
  });
}
