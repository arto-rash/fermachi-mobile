import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

/// Build-time configuration, passed with
/// `--dart-define-from-file=env/local.json` (or env/prod.json). Mirrors the RN
/// app's EXPO_PUBLIC_* variables.
abstract final class Env {
  static const String _apiBase = String.fromEnvironment('API_BASE_URL');
  static const String _webBase = String.fromEnvironment('WEB_BASE_URL');
  static const String _reverbKey = String.fromEnvironment('REVERB_KEY', defaultValue: '5xttexbrhjcfr5lfzot4');
  static const String _reverbHost = String.fromEnvironment('REVERB_HOST');
  static const String _reverbPort = String.fromEnvironment('REVERB_PORT');
  static const String _reverbScheme = String.fromEnvironment('REVERB_SCHEME');
  static const String mapTilerKey = String.fromEnvironment('MAPTILER_KEY');

  /// The API origin (no trailing slash, no /api). Android emulators cannot
  /// reach the host's "localhost", so it is remapped to 10.0.2.2.
  static final String apiBase = () {
    var base = _apiBase.isNotEmpty ? _apiBase : 'http://localhost:8000';
    base = base.replaceAll(RegExp(r'/$'), '');
    if (!kIsWeb && Platform.isAndroid) base = base.replaceFirst(RegExp(r'localhost|127\.0\.0\.1'), '10.0.2.2');
    return base;
  }();

  /// The web dashboard: api.fermachi.com → app.fermachi.com, :8000 → :3000.
  static final String webBase = _webBase.isNotEmpty
      ? _webBase.replaceAll(RegExp(r'/$'), '')
      : apiBase.replaceFirst('//api.', '//app.').replaceFirst(':8000', ':3000');

  static final String reverbScheme =
      _reverbScheme.isNotEmpty ? _reverbScheme : (apiBase.startsWith('https') ? 'https' : 'http');
  static final String reverbHost = _reverbHost.isNotEmpty ? _reverbHost : Uri.parse(apiBase).host;
  static final int reverbPort =
      int.tryParse(_reverbPort) ?? (reverbScheme == 'https' ? 443 : 8080);
  static const String reverbKey = _reverbKey;

  /// The Sanctum-guarded channel-auth endpoint (no /api prefix).
  static final String broadcastingAuth = '$apiBase/broadcasting/auth';
}
