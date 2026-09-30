import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '../env.dart';
import '../i18n/strings.g.dart';
import 'api_error.dart';

/// Process-wide request context, set by the auth/locale/visits layers — the
/// same globals the RN app's api.ts keeps.
class ApiSession {
  static String? token;
  static String locale = 'az';
  static String? visitorId;

  /// Fired on any 401 (token expired/revoked); auth clears the session.
  static void Function()? onUnauthorized;
}

/// The shared HTTP client: `${Env.apiBase}/api`, 20 s timeout, JSON, with the
/// bearer token, X-Locale, X-Platform and X-Visitor-Id on every request.
final Dio http = _build();

Dio _build() {
  final dio = Dio(BaseOptions(
    baseUrl: '${Env.apiBase}/api',
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 20),
    headers: {
      'Accept': 'application/json',
      // Skip ngrok-free's HTML interstitial; harmless otherwise.
      'ngrok-skip-browser-warning': 'true',
    },
  ));
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (o, h) {
      final token = ApiSession.token;
      if (token != null) o.headers['Authorization'] = 'Bearer $token';
      o.headers['X-Locale'] = ApiSession.locale;
      o.headers['X-Platform'] = 'mobile';
      final vid = ApiSession.visitorId;
      if (vid != null) o.headers['X-Visitor-Id'] = vid;
      h.next(o);
    },
    onError: (e, h) {
      final res = e.response;
      if (res != null) {
        final status = res.statusCode ?? 0;
        if (status == 401) ApiSession.onUnauthorized?.call();
        final data = res.data;
        final msg = (data is Map && data['message'] != null ? data['message'].toString() : '');
        // 4xx messages come localised from the API (X-Locale); a 5xx's text
        // is for logs, not for people.
        final shown = status >= 500 || msg.isEmpty ? _t.common.serverError : msg;
        if (status >= 500) debugPrint('API $status ${e.requestOptions.path}: $msg');
        h.reject(DioException(
          requestOptions: e.requestOptions,
          response: res,
          error: ApiError(status, shown, data),
        ));
        return;
      }
      h.reject(DioException(
        requestOptions: e.requestOptions,
        // No response at all: offline, timeout, server unreachable.
        error: ApiError(0, _t.common.networkError),
      ));
    },
  ));
  return dio;
}

/// Unwraps Dio's exception into our [ApiError] so callers catch one type.
Future<T> call<T>(Future<T> Function() f) async {
  try {
    return await f();
  } on DioException catch (e) {
    final err = e.error;
    if (err is ApiError) throw err;
    throw ApiError(0, _t.common.networkError);
  }
}

/// Messages in the app's current language (errors are built outside widgets).
Translations get _t => (SlangLocale.values.asNameMap()[ApiSession.locale] ?? SlangLocale.az).buildSync();
