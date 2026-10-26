import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/weather/farm_weather.dart' show weatherAtProvider;
import '../core/deep_links.dart';
import '../core/auth.dart';
import '../core/i18n/locale.dart';
import '../core/push.dart';
import '../core/query.dart';
import '../core/query_keys.dart';
import '../core/realtime.dart';
import '../core/visits.dart';
import '../data/api.dart';
import 'routes.dart';

/// The RN RealtimeProvider + visit tracking: while signed in, keep one
/// realtime connection, listen on the user's private channel, register for
/// push, and keep the server's locale in step with the app's.
class SessionEffects extends ConsumerStatefulWidget {
  const SessionEffects({super.key, required this.router, required this.child});
  final GoRouter router;
  final Widget child;
  @override
  ConsumerState<SessionEffects> createState() => _SessionEffectsState();
}

class _SessionEffectsState extends ConsumerState<SessionEffects> {
  final List<void Function()> _unlisten = [];
  int? _userId;

  @override
  void initState() {
    super.initState();
    Visits.instance.start();
    // Tapping a push deep-links to the right screen.
    // Held until signed in, like links: a cold-start tap arrives mid-boot.
    Push.instance.init(onTap: (data) {
      final path = switch (data) {
        {'type': 'open_request'} => Routes.bookings, // MARKET (disabled): was Routes.requests
        {'type': 'tractor_crew_added'} => Routes.equipment,
        {'booking_id': final id?} when int.tryParse('$id') != null => Routes.booking(int.parse('$id')),
        // A tractor approved or rejected by the admin.
        {'equipment_id': final id?} when int.tryParse('$id') != null => Routes.equipmentItem(int.parse('$id')),
        // HƏRRAC (disabled): {'auction_id': final id?} when int.tryParse('$id') != null => Routes.auction(int.parse('$id')),
        _ => null,
      };
      if (path != null) DeepLinks.instance.openPath(path);
    });
    // fermachi.com links open the matching screen (held until signed in).
    DeepLinks.instance.start((path) => widget.router.push(path));
    // After a realtime drop, events may have been missed: refetch what's shown.
    Realtime.instance.onReconnect = queryClient.invalidateAll;
    ref.listenManual<AuthState>(authProvider, (_, next) => _bind(next), fireImmediately: true);
    ref.listenManual(localeProvider, (_, l) {
      final u = ref.read(authProvider).user;
      if (u != null && u.locale != l.name) AuthApi.updateProfile({'locale': l.name}).catchError((_) => u);
    });
  }

  void _bind(AuthState auth) {
    final user = auth.user;
    final token = auth.token;
    DeepLinks.instance.setReady(user != null && token != null);
    // A different account (or none): nothing cached for the last one may show.
    if (user?.id != _userId) {
      queryClient.clear();
      ref.invalidate(weatherAtProvider);
    }
    if (user == null || token == null) {
      for (final u in _unlisten) {
        u();
      }
      _unlisten.clear();
      _userId = null;
      Realtime.instance.disconnect();
      return;
    }
    Realtime.instance.connect(token);
    if (_userId == user.id) return;
    for (final u in _unlisten) {
      u();
    }
    _unlisten.clear();
    _userId = user.id;
    final ch = 'private-App.Models.User.${user.id}';
    _unlisten
      // A new notification: bell badge + list; support replies ride on these.
      ..add(Realtime.instance.listen(ch, 'notification.created', (_) {
        queryClient.invalidate(Qk.notifications);
        queryClient.invalidate(Qk.support);
        // New listings and support messages reach admins as notifications:
        // the console's counts and queues follow at once.
        queryClient.invalidate(const ['admin', 'support']);
        queryClient.invalidate(const ['admin', 'inbox']);
        queryClient.invalidate(const ['admin', 'listings']);
      }))
      // A message in one of my threads: unread badge + that thread.
      ..add(Realtime.instance.listen(ch, 'message.sent', (e) {
        queryClient.invalidate(Qk.conversations);
        final id = e['conversation_id'];
        if (id is num) queryClient.invalidate(Qk.messages(id.toInt()));
      }));
    Push.instance.register();
    // Notifications/push arrive in the language the member actually uses.
    final locale = ref.read(localeProvider).name;
    if (user.locale != locale) AuthApi.updateProfile({'locale': locale}).catchError((_) => user);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
