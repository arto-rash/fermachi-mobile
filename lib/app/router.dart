import '../core/theme/tokens.dart';
import 'layout.dart';
import 'not_found.dart';
import 'routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/auth.dart';
import '../core/role.dart';
import '../core/onboarding.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/onboarding_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/book/book_screen.dart';
import '../features/bookings/booking_detail_screen.dart';
import '../features/bookings/bookings_screen.dart';
import '../features/admin/approvals_screen.dart';
import '../features/admin/inbox_screen.dart';
import '../features/admin/lookup_screens.dart';
import '../features/admin/moderation_screens.dart';
import '../features/admin/more_screens.dart';
import '../features/admin/support_screens.dart';
import '../features/ai/ai_chat_screen.dart';
import '../features/ai/ai_list_screen.dart';
// HƏRRAC (disabled): import '../features/auction/auction_lists.dart';
// HƏRRAC (disabled): import '../features/auction/auction_screen.dart';
import '../features/equipment/equipment_form_screen.dart';
import '../features/equipment/equipment_screen.dart';
import '../features/farms/farm_form_screen.dart';
import '../features/farms/farms_screen.dart';
import '../features/home/bazar_screen.dart';
import '../features/home/home_screen.dart';
import '../features/requests/requests_screen.dart';
import '../features/support/support_screen.dart';
import '../features/tractor/operator_setup_screen.dart';
import '../features/tractor/operator_hire.dart';
import '../features/tractor/owner_setup_screen.dart';
import '../features/tractor/planning_screen.dart';
import '../features/tractor/tractor_job_screens.dart';
import '../features/tractor/tractor_order_screen.dart';
import '../features/tour/demo_walkthrough_screen.dart';
import '../features/listing/listing_detail_screen.dart';
import '../features/messages/conversation_screen.dart';
import '../features/messages/messages_screen.dart';
import '../features/misc/billing_screen.dart';
import '../features/misc/legal_screen.dart';
import '../features/misc/notifications_screen.dart';
import '../features/my_listings/manage_listing_screen.dart';
import '../features/my_listings/my_listings_screen.dart';
import '../features/my_listings/new_listing_screen.dart';
import '../features/news/news_screens.dart';
import '../features/profile/profile_screen.dart';
import '../features/weather/weather_screen.dart';
import 'boot_screen.dart';
import 'admin_shell.dart';
import 'shell.dart';

/// Screens reachable without an account.
const _authPaths = {'/login', '/register', '/forgot-password'};

/// Where the app may be: boot until auth and onboarding are known, onboarding
/// once, the auth screens only signed out, admin screens only for admins,
/// and admins' Home is their console (unless `?browse=1`). Null = stay.
String? gateRedirect({required AuthState auth, required bool? onboarded, required String location, Map<String, String> query = const {}}) {
  final loc = location;
  if (auth.loading || onboarded == null) return loc == '/boot' ? null : '/boot';

  final onOnboarding = loc == '/onboarding';
  if (!onboarded) return onOnboarding ? null : '/onboarding';
  if (onOnboarding || loc == '/boot') return auth.signedIn ? '/' : (loc == '/boot' ? '/login' : '/register');
  final inAuth = _authPaths.contains(loc);
  if (!auth.signedIn && !inAuth) return '/login';
  if (auth.signedIn && inAuth) {
    // A new tractor owner (or driver: one tractor side since 21 Oct 2026)
    // finishes the owner setup first: nothing on the tractor side opens
    // until an admin has checked it.
    final u = auth.user!;
    if (loc == '/register' && roleOf(u) == AppRole.owner && roleStatus(u) == 'none') return Routes.ownerSetup;
    return '/';
  }
  // Role gates live here, not in screens: nothing renders and then bounces.
  final isAdmin = auth.hasRole('admin');
  // MARKET (disabled): Fermachi is tractor sharing for now. The marketplace
  // screens stay in the code but nothing reaches them: old links, pushes,
  // banners and AI answers land home (İşlərim for "my listings"/requests).
  if (isMarketPath(loc)) return loc.startsWith('/admin') ? (isAdmin ? '/admin' : '/') : (loc.startsWith('/listings') || loc == '/requests' ? '/bookings' : '/');
  // OFFERS (disabled): driver invites are gone (the taker drives); old
  // links and pushes land home.
  if (loc == Routes.tractorInvites) return '/';
  if (loc.startsWith('/admin') && !isAdmin) return '/';
  if (isAdmin && loc == '/' && query['browse'] != '1') return '/admin';
  return null;
}

/// MARKET (disabled): the marketplace's screens, unreachable while it is off.
bool isMarketPath(String loc) =>
    loc == '/bazar' ||
    loc == '/discover' ||
    loc == '/book' ||
    loc == '/requests' ||
    loc == '/listings' ||
    loc.startsWith('/listings/') ||
    loc.startsWith('/listing/') ||
    loc.startsWith('/marketplace') ||
    loc == '/admin/listings' ||
    loc.startsWith('/admin/listings/');

/// Re-runs the router's redirect whenever auth or onboarding changes.
class _GateRefresh extends ChangeNotifier {
  _GateRefresh(Ref ref) {
    ref.listen(authProvider, (_, _) => notifyListeners());
    ref.listen(onboardingProvider, (_, _) => notifyListeners());
  }
}

final _rootKey = GlobalKey<NavigatorState>();

/// A modal route (RN `presentation: "modal"`): slides up full-screen.
Page<void> _modal(GoRouterState s, Widget child) => MaterialPage(key: s.pageKey, fullscreenDialog: true, child: child);

/// A stack screen. On tablets it's centred at a reading width unless it's a
/// [wide] one (card grids that use the whole screen).
GoRoute _screen(String path, Widget Function(GoRouterState s) build, {bool modal = false, bool wide = false}) {
  Widget page(GoRouterState s) => wide ? build(s) : _Readable(child: build(s));
  return GoRoute(
    path: path,
    parentNavigatorKey: _rootKey,
    pageBuilder: modal ? (c, s) => _modal(s, page(s)) : null,
    builder: modal ? null : (c, s) => page(s),
  );
}

/// Phone: the screen as is. Tablet: centred at a reading width.
class _Readable extends StatelessWidget {
  const _Readable({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!context.isWide) return child;
    return ColoredBox(
      color: context.c.background,
      child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: kMaxContentWidth + 40), child: child)),
    );
  }
}

/// Builds a screen for a numeric `:id`, or the not-found screen for a
/// malformed one (a hand-typed or stale link) instead of fetching id 0.
Widget _withId(GoRouterState s, Widget Function(int id) build) {
  final id = int.tryParse(s.pathParameters['id'] ?? '');
  return id == null ? const NotFoundScreen() : build(id);
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _GateRefresh(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/',
    refreshListenable: refresh,
    // The gate from the RN app/_layout.tsx.
    redirect: (context, state) =>
        gateRedirect(auth: ref.read(authProvider), onboarded: ref.read(onboardingProvider), location: state.matchedLocation, query: state.uri.queryParameters),
    errorBuilder: (c, s) => const NotFoundScreen(),
    routes: [
      GoRoute(path: '/boot', builder: (c, s) => const BootScreen()),
      GoRoute(path: '/onboarding', builder: (c, s) => const _Readable(child: OnboardingScreen())),
      GoRoute(path: '/login', builder: (c, s) => const _Readable(child: LoginScreen())),
      GoRoute(path: '/register', builder: (c, s) => const _Readable(child: RegisterScreen())),
      GoRoute(path: '/forgot-password', builder: (c, s) => const _Readable(child: ForgotPasswordScreen())),

      StatefulShellRoute.indexedStack(
        builder: (c, s, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (c, s) => const HomeScreen(),
                routes: [
                  GoRoute(path: 'farms', builder: (c, s) => const FarmsScreen()),
                  // Inside the tabs, so the bottom bar shows (as on the web).
                  GoRoute(path: 'tractor/jobs', builder: (c, s) => const NearbyJobsScreen()),
                ],
              ),
            ],
          ),
          // İşlərim: the member's tractor jobs.
          StatefulShellBranch(
            routes: [GoRoute(path: '/bookings', builder: (c, s) => const BookingsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/messages', builder: (c, s) => const MessagesScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen())],
          ),
        ],
      ),

      // The admin console: its own tabs, with the work counts on them.
      StatefulShellRoute.indexedStack(
        builder: (c, s, shell) => AdminShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/admin', builder: (c, s) => const AdminInboxScreen())]),
          // MARKET (disabled): StatefulShellBranch(routes: [GoRoute(path: '/admin/listings', builder: (c, s) => const AdminListingsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/admin/support', builder: (c, s) => const AdminSupportInboxScreen())]),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/lookup',
                builder: (c, s) => AdminLookupScreen(tab: s.uri.queryParameters['tab'], attention: s.uri.queryParameters['attention'] == '1'),
              ),
            ],
          ),
          StatefulShellBranch(routes: [GoRoute(path: '/admin/more', builder: (c, s) => const AdminMoreScreen())]),
        ],
      ),

      // Stack screens (root navigator, above the tab bar).
      // MARKET (disabled): the marketplace screens; the gate above sends
      // these paths home, the routes stay so links still resolve.
      _screen('/listing/:id', (s) => _withId(s, (id) => ListingDetailScreen(id: id))),
      _screen('/bazar', (s) => BazarScreen(type: s.uri.queryParameters['type'], q: s.uri.queryParameters['q'])),
      GoRoute(path: '/discover', redirect: (c, s) => '/'),
      GoRoute(path: '/marketplace/:id', redirect: (c, s) => '/'),
      _screen('/listings', (s) => const MyListingsScreen()),
      _screen('/booking/:id', (s) => _withId(s, (id) => BookingDetailScreen(id: id))),
      _screen('/book', (s) => BookScreen(listingId: int.tryParse(s.uri.queryParameters['listing_id'] ?? ''), mode: s.uri.queryParameters['mode']), modal: true),
      _screen('/farm/new', (s) => const FarmFormScreen(), modal: true),
      _screen('/farm/:id', (s) => _withId(s, (id) => FarmFormScreen(id: id)), modal: true),
      _screen('/equipment', (s) => const EquipmentListScreen()),
      _screen('/equipment/new', (s) => const EquipmentFormScreen(), modal: true),
      _screen('/equipment/:id', (s) => _withId(s, (id) => EquipmentFormScreen(id: id)), modal: true),
      _screen(
        '/listings/new',
        (s) => NewListingScreen(editingId: int.tryParse(s.uri.queryParameters['id'] ?? ''), mode: s.uri.queryParameters['mode']),
        modal: true,
      ),
      _screen('/listings/:id', (s) => _withId(s, (id) => ManageListingScreen(id: id))),
      // HƏRRAC (disabled): _screen('/auctions', (s) => const AuctionsScreen(), wide: true),
      _screen('/news', (s) => const NewsScreen()),
      _screen('/news/:slug', (s) => NewsArticleScreen(slug: s.pathParameters['slug']!)),
      // HƏRRAC (disabled): _screen('/auctions/mine', (s) => const MyAuctionsScreen(), wide: true),
      // HƏRRAC (disabled): _screen('/auctions/sale/:slug', (s) => SaleScreen(slug: s.pathParameters['slug'] ?? ''), wide: true),
      // HƏRRAC (disabled): _screen('/auction/:id', (s) => _withId(s, (id) => AuctionScreen(id: id))),
      _screen('/weather', (s) => const WeatherScreen()),
      _screen('/conversation/:id', (s) => _withId(s, (id) => ConversationScreen(id: id))),
      _screen('/ai', (s) => AiListScreen(startNew: s.uri.queryParameters['new'] == '1')),
      // A fresh chat: no conversation exists until the first message is sent.
      _screen('/ai/new', (s) => const AiChatScreen()),
      _screen('/ai/:id', (s) => _withId(s, (id) => AiChatScreen(id: id))),
      _screen('/notifications', (s) => const NotificationsScreen()),
      _screen('/tractor/owner', (s) => const OwnerSetupScreen()),
      _screen('/tractor/operator', (s) => const OperatorSetupScreen()),
      _screen('/tractor/new', (s) => TractorOrderScreen(work: int.tryParse(s.uri.queryParameters['work'] ?? ''))),
      _screen('/tractor/invites', (s) => const InvitesScreen()),
      _screen('/tractor/planning', (s) => const PlanningScreen()),
      _screen('/support', (s) => const SupportScreen()),
      _screen('/requests', (s) => const RequestsScreen()),
      _screen('/billing', (s) => const BillingScreen()),
      _screen('/legal/:slug', (s) => LegalScreen(slug: s.pathParameters['slug'] ?? 'terms')),
      _screen('/demo-walkthrough', (s) => const DemoWalkthroughScreen(), modal: true),
      _screen('/admin/listings', (s) => const AdminListingsScreen()), // MARKET (disabled)
      _screen('/admin/listings/:id', (s) => _withId(s, (id) => AdminListingReviewScreen(id: id))), // MARKET (disabled)
      _screen('/admin/support/:id', (s) => _withId(s, (id) => AdminSupportThreadScreen(id: id))),
      _screen('/admin/users/:id', (s) => _withId(s, (id) => AdminUserScreen(id: id))),
      _screen('/admin/approvals', (s) => const AdminApprovalsScreen()),
      _screen('/admin/bookings/:id', (s) => _withId(s, (id) => AdminBookingScreen(id: id))),
      _screen('/admin/activity', (s) => const AdminActivityScreen()),
      _screen('/admin/settings/contact', (s) => const AdminContactScreen()),
      _screen('/admin/conversations', (s) => const AdminConversationsScreen()),
      _screen('/admin/conversations/:id', (s) => _withId(s, (id) => AdminConversationScreen(id: id))),
      // The old singular path, still in notifications sent before the rename.
      GoRoute(path: '/admin/conversation/:id', redirect: (c, s) => '/admin/conversations/${s.pathParameters['id']}'),
    ],
  );
});
