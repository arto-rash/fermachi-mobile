import 'package:fermachi/app/router.dart';
import 'package:fermachi/core/auth.dart';
import 'package:fermachi/data/models.g.dart';
import 'package:flutter_test/flutter_test.dart';

User _user(List<String> roles) => User.fromJson({'id': 1, 'name': 'Demo', 'roles': roles, 'rating_avg': 0, 'created_at': ''});

void main() {
  final out = const AuthState();
  final member = AuthState(user: _user(['member']), token: 't');
  final admin = AuthState(user: _user(['admin']), token: 't');

  String? go(AuthState a, String loc, {bool? onboarded = true, Map<String, String> query = const {}}) =>
      gateRedirect(auth: a, onboarded: onboarded, location: loc, query: query);

  test('boot until auth and onboarding are known', () {
    expect(go(const AuthState(loading: true), '/'), '/boot');
    expect(go(member, '/', onboarded: null), '/boot');
    expect(go(const AuthState(loading: true), '/boot'), isNull);
  });

  test('onboarding first, then sign-in', () {
    expect(go(out, '/', onboarded: false), '/onboarding');
    expect(go(out, '/boot'), '/login');
    expect(go(out, '/onboarding'), '/register');
    expect(go(member, '/boot'), '/');
  });

  test('signed out stays on the auth screens', () {
    expect(go(out, '/bookings'), '/login');
    expect(go(out, '/login'), isNull);
    expect(go(out, '/forgot-password'), isNull);
    expect(go(member, '/login'), '/');
  });

  test('admin pages are for admins; admins land on their console', () {
    expect(go(member, '/admin'), '/');
    expect(go(member, '/admin/listings'), '/');
    expect(go(admin, '/admin/listings'), '/admin');
    expect(go(admin, '/admin/listings/4'), '/admin');
    expect(go(member, '/'), isNull);
    expect(go(admin, '/'), '/admin');
    expect(go(admin, '/', query: {'browse': '1'}), isNull);
    expect(go(admin, '/admin/support'), isNull);
    // The console's lookup and detail screens are admin-only too.
    expect(go(member, '/admin/users/3'), '/');
    expect(go(member, '/admin/bookings/3'), '/');
    expect(go(member, '/admin/activity'), '/');
    expect(go(admin, '/admin/lookup'), isNull);
    expect(go(admin, '/admin/users/3'), isNull);
  });

  test('a new tractor owner or operator lands on their setup, not home', () {
    AuthState signedUp(Map<String, Object?> extra) => AuthState(
        user: User.fromJson({'id': 2, 'name': 'Kamal', 'roles': ['member'], 'rating_avg': 0, 'created_at': '', ...extra}), token: 't');
    expect(go(signedUp({'is_tractor_owner': true, 'owner_status': 'none'}), '/register'), '/tractor/owner');
    // A driver at sign-up is on the same tractor side: the owner setup.
    expect(go(signedUp({'is_operator': true, 'operator_status': 'none'}), '/register'), '/tractor/owner');
    // Owner first when they picked both.
    expect(go(signedUp({'is_tractor_owner': true, 'owner_status': 'none', 'is_operator': true, 'operator_status': 'none'}), '/register'), '/tractor/owner');
    // A farmer goes home; signing in (not up) goes home too.
    expect(go(signedUp({'is_farmer': true}), '/register'), '/');
    // OFFERS (disabled): old invite links land home.
    expect(go(signedUp({'is_operator': true, 'operator_status': 'approved'}), '/tractor/invites'), '/');
    expect(go(signedUp({'is_tractor_owner': true, 'owner_status': 'none'}), '/login'), '/');
  });

  // MARKET (disabled): every marketplace screen is unreachable, whoever asks.
  test('the marketplace is closed: its paths land home or on İşlərim', () {
    for (final a in [member, admin]) {
      for (final loc in ['/bazar', '/discover', '/book', '/listing/5', '/marketplace/5']) {
        expect(go(a, loc), '/', reason: loc);
      }
      for (final loc in ['/listings', '/listings/new', '/listings/7', '/requests']) {
        expect(go(a, loc), '/bookings', reason: loc);
      }
    }
    // The tractor side stays open.
    for (final loc in ['/tractor/new', '/tractor/jobs', '/bookings', '/messages', '/booking/3']) {
      expect(go(member, loc), isNull, reason: loc);
    }
  });
}
