import 'package:flutter/material.dart';
import 'package:fermachi/core/tour.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/i18n/locale.dart';
import '../core/query.dart';
import '../core/query_keys.dart';
import '../core/theme/tokens.dart';
import '../data/api.dart';
import '../data/models.g.dart';
import 'ui.dart';
import '../app/routes.dart';

/// Realtime pushes badge updates instantly; this poll is only the fallback.
const Duration kBadgePoll = Duration(seconds: 25);

class _IconWithBadge extends StatelessWidget {
  const _IconWithBadge({required this.icon, required this.count, required this.onPressed, this.label, this.size = 24});
  final IconData icon;
  final int count;
  final VoidCallback onPressed;
  final String? label;
  final double size;
  @override
  Widget build(BuildContext context) => Pressable(
        onPressed: onPressed,
        // "Notifications, 6": the unread count is read out with the name.
        semanticLabel: count > 0 && label != null ? '$label, $count' : label,
        pressedOpacity: 0.6,
        child: Padding(
          // 48dp target around the 24dp icon.
          padding: EdgeInsets.all((48 - size) / 2),
          child: Stack(clipBehavior: Clip.none, children: [
            Icon(icon, size: size, color: context.c.foreground),
            Positioned(top: -4, right: -6, child: CountBadge(count: count)),
          ]),
        ),
      );
}

class MessagesButton extends StatelessWidget {
  const MessagesButton({super.key});
  @override
  Widget build(BuildContext context) => QueryBuilder<List<Conversation>>(
        queryKey: Qk.conversations,
        fetch: MessagingApi.conversations,
        refetchInterval: kBadgePoll,
        builder: (context, q) => _IconWithBadge(
          icon: Ionicons.chatbubblesOutline,
          size: 23,
          label: context.t.tabs.messages,
          count: (q.data ?? const []).fold(0, (s, c) => s + (c.unreadCount ?? 0)),
          onPressed: () => context.push(Routes.messages),
        ),
      );
}

class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});
  @override
  Widget build(BuildContext context) => QueryBuilder<ApiPage<AppNotification>>(
        queryKey: Qk.notifications,
        fetch: () => NotificationApi.page(),
        refetchInterval: kBadgePoll,
        builder: (context, q) => _IconWithBadge(
          icon: Ionicons.notificationsOutline,
          label: context.t.profile.notifications,
          count: (q.data?.extra['unread_count'] as num?)?.toInt() ?? 0,
          onPressed: () => context.push(Routes.notifications),
        ),
      );
}

/// WhatsApp contact in the Home header; hidden when no number is configured.
class WhatsAppHeaderButton extends StatelessWidget {
  const WhatsAppHeaderButton({super.key});
  @override
  Widget build(BuildContext context) => QueryBuilder<ContactSettings>(
        queryKey: Qk.contact,
        fetch: SettingsApi.contact,
        staleTime: const Duration(minutes: 30),
        builder: (context, q) {
          final n = (q.data?.whatsapp?.isNotEmpty ?? false) ? q.data!.whatsapp! : (q.data?.phone ?? '');
          final digits = n.replaceAll(RegExp(r'[^\d]'), '');
          if (digits.isEmpty) return const SizedBox.shrink();
          return Pressable(
            pressedOpacity: 0.6,
            semanticLabel: 'WhatsApp',
            onPressed: () => launchUrl(Uri.parse('https://wa.me/$digits'), mode: LaunchMode.externalApplication),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: context.palette.whatsapp, shape: BoxShape.circle),
                child: const Icon(Ionicons.logoWhatsapp, size: 20, color: Colors.white),
              ),
            ),
          );
        },
      );
}

/// The standard header actions on tab screens.
List<Widget> tabHeaderActions({bool whatsapp = false}) => [
      if (whatsapp) const TourTarget(id: 'whatsapp', child: WhatsAppHeaderButton()),
      const TourTarget(id: 'messages', child: MessagesButton()),
      const TourTarget(id: 'notifications', child: NotificationBell()),
      const SizedBox(width: 8),
    ];
