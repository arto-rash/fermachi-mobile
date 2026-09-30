import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keys shared with the RN app (lib/tokenStore.ts), so nothing is renamed.
abstract final class StoreKeys {
  static const token = 'hf_token';
  static const locale = 'hf_locale';
  static const onboarded = 'fermachi_onboarded';
  static const tourDone = 'fermachi_tour_done';
  static const visitorId = 'fermachi_visitor_id';
  static const nearMe = 'fermachi_near_me';
}

/// Plain app preferences (language, onboarding, tour, near-me, visitor id):
/// loaded once before the first frame, then read synchronously. Secrets go
/// to [SecureStore] instead.
abstract final class Prefs {
  static SharedPreferencesWithCache? _p;
  static const _installed = 'fermachi_installed';

  /// Keys older builds kept in the Keychain; moved here once.
  static const _moved = [StoreKeys.locale, StoreKeys.onboarded, StoreKeys.tourDone, StoreKeys.visitorId, StoreKeys.nearMe];

  static Future<void> init() async {
    try {
      final p = _p = await SharedPreferencesWithCache.create(cacheOptions: const SharedPreferencesWithCacheOptions());
      if (p.getBool(_installed) == true) return;
      // First run of this build. An older build leaves its flags in the
      // Keychain: that's an update, so move them and keep the session. No
      // flags but a token means the app was reinstalled (iOS keeps the
      // Keychain across an uninstall): that old session shouldn't sign in.
      final updating = await SecureStore.instance.get(StoreKeys.onboarded) != null;
      for (final k in _moved) {
        final v = await SecureStore.instance.get(k);
        if (v != null) {
          await p.setString(k, v);
          await SecureStore.instance.delete(k);
        }
      }
      if (!updating) await SecureStore.instance.delete(StoreKeys.token);
      await p.setBool(_installed, true);
    } catch (_) {
      // Preferences unavailable: everything reads as unset.
    }
  }

  static String? get(String key) => _p?.getString(key);

  static Future<void> set(String key, String value) async {
    try {
      await _p?.setString(key, value);
    } catch (_) {}
  }
}

/// Small secure key/value store (Keychain / EncryptedSharedPreferences), for
/// the session token only.
/// Every call swallows platform errors: a failed read means "not set".
class SecureStore {
  SecureStore._();
  static final SecureStore instance = SecureStore._();

  final FlutterSecureStorage _s = const FlutterSecureStorage();

  Future<String?> get(String key) async {
    try {
      return await _s.read(key: key);
    } catch (_) {
      return null;
    }
  }

  Future<void> set(String key, String value) async {
    try {
      await _s.write(key: key, value: value);
    } catch (_) {}
  }

  Future<void> delete(String key) async {
    try {
      await _s.delete(key: key);
    } catch (_) {}
  }
}
