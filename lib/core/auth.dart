import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/api.dart';
import '../data/models.g.dart';
import 'api/api_client.dart';
import 'api/api_error.dart';
import 'push.dart';
import 'storage.dart';

/// Signed-in state: [loading] while the stored token is being validated at
/// start (the RN AuthProvider's bootstrap).
class AuthState {
  const AuthState({this.user, this.token, this.loading = false});

  final User? user;
  final String? token;
  final bool loading;

  bool get signedIn => user != null;
  bool hasRole(String role) => user?.roles.contains(role) ?? false;

  /// admin outranks member when an account has both.
  String? get primaryRole {
    final roles = user?.roles ?? const [];
    for (final r in const ['admin', 'member']) {
      if (roles.contains(r)) return r;
    }
    return roles.firstOrNull;
  }
}

class AuthController extends Notifier<AuthState> {
  bool _signingOut = false;

  @override
  AuthState build() {
    // Any request that comes back 401 clears the session.
    ApiSession.onUnauthorized = () {
      state = const AuthState();
      _persist(null);
    };
    return const AuthState(loading: true);
  }

  /// Load a stored token and validate it with /auth/me.
  Future<void> bootstrap() async {
    try {
      final stored = await SecureStore.instance.get(StoreKeys.token);
      if (stored != null) {
        ApiSession.token = stored;
        try {
          final me = await AuthApi.me();
          state = AuthState(user: me, token: stored);
          return;
        } on ApiError catch (e) {
          if (e.status == 401) {
            await _persist(null);
          } else {
            // Offline or server down: keep the token so the next launch retries.
            state = AuthState(token: stored);
            return;
          }
        }
      }
      state = const AuthState();
    } finally {
      if (state.loading) state = AuthState(user: state.user, token: state.token);
    }
  }

  Future<void> _persist(String? token) async {
    ApiSession.token = token;
    if (token != null) {
      await SecureStore.instance.set(StoreKeys.token, token);
    } else {
      await SecureStore.instance.delete(StoreKeys.token);
    }
  }

  /// [phone] is E.164 — the account identity.
  Future<void> signIn(String phone, String password) async {
    final res = await AuthApi.login(phone, password);
    await _persist(res.token);
    state = AuthState(user: res.user, token: res.token);
  }

  Future<void> signUp(Json body) async {
    final res = await AuthApi.register(body);
    await _persist(res.token);
    state = AuthState(user: res.user, token: res.token);
  }

  Future<void> signOut() async {
    if (_signingOut) return;
    _signingOut = true;
    try {
      if (state.token != null) {
        await Push.instance.unregister();
        try {
          await AuthApi.logout();
        } catch (_) {}
      }
    } finally {
      state = const AuthState();
      await _persist(null);
      _signingOut = false;
    }
  }

  Future<void> refresh() async {
    try {
      state = AuthState(user: await AuthApi.me(), token: state.token);
    } catch (_) {}
  }

  Future<User> updateProfile(Json body) async {
    final u = await AuthApi.updateProfile(body);
    state = AuthState(user: u, token: state.token);
    return u;
  }

  /// Replace the cached user (e.g. after SIMA confirm or seller upsert).
  void setUser(User u) => state = AuthState(user: u, token: state.token);
}

final authProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);
