import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keys shared with the RN app (lib/tokenStore.ts), so nothing is renamed.
abstract final class StoreKeys {
  static const token = 'hf_token';
  static const locale = 'hf_locale';
  static const onboarded = 'fermachi_onboarded';
  static const tourDone = 'fermachi_tour_done';
  static const visitorId = 'fermachi_visitor_id';
  static const nearMe = 'fermachi_near_me';
}

/// Small secure key/value store (Keychain / EncryptedSharedPreferences).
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
