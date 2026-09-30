import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../format.dart';
import '../storage.dart';
import 'i18n_runtime.dart';
import 'strings.g.dart';

/// The active app language. Defaults to az, restored from secure storage on
/// start and persisted on change (same key as the RN app: hf_locale).
class LocaleController extends Notifier<AppLocale> {
  @override
  AppLocale build() {
    _apply(kDefaultLocale);
    return kDefaultLocale;
  }

  Future<void> restore() async {
    final stored = AppLocale.tryParse(await SecureStore.instance.get(StoreKeys.locale));
    if (stored != null) set(stored, persist: false);
  }

  void set(AppLocale next, {bool persist = true}) {
    _apply(next);
    state = next;
    if (persist) SecureStore.instance.set(StoreKeys.locale, next.name);
  }

  /// Keep the non-widget formatters and the X-Locale header in sync.
  void _apply(AppLocale l) {
    ApiSession.locale = l.name;
    Fmt.locale = l;
  }
}

final localeProvider = NotifierProvider<LocaleController, AppLocale>(LocaleController.new);

/// Azerbaijani nouns stay singular after a number ("5 lot"), so one form.
String _azPlural(num n, {String? zero, String? one, String? two, String? few, String? many, String? other}) =>
    other ?? one ?? '';

Translations translationsFor(AppLocale l) => SlangLocale.values
    .byName(l.name)
    .buildSync(cardinalResolver: l == AppLocale.az ? _azPlural : null);

final stringsProvider = Provider<Translations>((ref) => translationsFor(ref.watch(localeProvider)));

/// Puts the current [Translations] in the widget tree so any widget can say
/// `context.t.auth.login` without being a Consumer.
class L10nScope extends InheritedWidget {
  const L10nScope({super.key, required this.strings, required this.locale, required super.child});

  final Translations strings;
  final AppLocale locale;

  static L10nScope of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<L10nScope>()!;

  @override
  bool updateShouldNotify(L10nScope old) => old.locale != locale;
}

extension L10nContext on BuildContext {
  Translations get t => L10nScope.of(this).strings;
  AppLocale get locale => L10nScope.of(this).locale;
}

/// The label for a spec row: a key the dictionaries don't name falls back to
/// title case rather than surfacing a dotted key.
String attributeLabel(Translations t, String key) {
  final k = 'attribute.$key';
  return t.has(k) ? t.tr(k) : titleCase(key);
}

/// Keys built at runtime (a status, a grade, a tour step). Prefer the typed
/// accessors; these are for the few lookups that are data-driven.
extension DynamicKeys on Translations {
  bool has(String key) => this[key] != null;

  /// The text for [key] with `{name}` placeholders filled from [vars]; the
  /// key itself when the dictionaries don't have it.
  String tr(String key, [Map<String, Object?> vars = const {}]) {
    final v = this[key];
    if (v is String) return v;
    if (v is Function) {
      try {
        return Function.apply(v, const [], {for (final e in vars.entries) Symbol(e.key): e.value ?? ''}) as String;
      } catch (_) {
        return key;
      }
    }
    return key;
  }
}
