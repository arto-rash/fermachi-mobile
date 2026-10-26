import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/i18n/strings.g.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/ui.dart';

/// Known `data.type` → (title key, body key, icon). Others use server text.
const _typeMeta = {
  'open_request': ('OpenRequest', Ionicons.megaphoneOutline),
  'request_claimed': ('RequestClaimed', Ionicons.handLeftOutline),
  'booking_requested': ('BookingRequested', Ionicons.receiptOutline),
  'booking_accepted': ('BookingAccepted', Ionicons.checkmarkCircleOutline),
  'price_proposed': ('PriceProposed', Ionicons.cashOutline),
  'price_agreed': ('PriceAgreed', Ionicons.checkmarkDoneOutline),
  'booking_cancelled': ('BookingCancelled', Ionicons.closeCircleOutline),
  'booking_completed': ('BookingCompleted', Ionicons.flagOutline),
  'booking_withdrawn': ('BookingWithdrawn', Ionicons.exitOutline),
  'booking_expired': ('BookingExpired', Ionicons.timeOutline),
  'listing_submitted': ('ListingSubmitted', Ionicons.pricetagOutline),
  'listing_approved': ('ListingApproved', Ionicons.checkmarkCircleOutline),
  'listing_rejected': ('ListingRejected', Ionicons.closeCircleOutline),
};

/// Auction notifications carry server-localized copy; only the icon is ours.
const _auctionIcons = {
  'auction_live': Icons.gavel_outlined,
  'auction_outbid': Ionicons.trendingUpOutline,
  'auction_ending_soon': Ionicons.timeOutline,
  'auction_won': Ionicons.trophyOutline,
  'auction_lost': Ionicons.sadOutline,
  'auction_sold': Ionicons.cashOutline,
  'auction_reserve_not_met': Ionicons.alertCircleOutline,
  'auction_unsold': Ionicons.closeCircleOutline,
  'auction_payment_reminder': Ionicons.cardOutline,
  'auction_unpaid': Ionicons.closeCircleOutline,
  'auction_cancelled': Ionicons.closeCircleOutline,
};

({String title, String body, IconData icon}) _describe(AppNotification n, Translations t) {
  final d = n.data;
  final type = '${d['type'] ?? ''}';
  String s(String k) => d[k] == null ? '' : '${d[k]}';
  final auctionIcon = _auctionIcons[type];
  if (auctionIcon != null) {
    return (title: s('title').isNotEmpty ? s('title') : t.auction.title, body: s('body'), icon: auctionIcon);
  }
  final meta = _typeMeta[type];
  if (meta != null) {
    final bodyKey = 'notifications.type${meta.$1}Body';
    final vars = {
      'ref': s('reference'),
      'category': s('category'),
      'price': s('price'),
      'currency': d['currency'] == null ? 'AZN' : s('currency'),
      'title': s('listing_title'),
    };
    // Bodies interpolating a price/category only read well with a value.
    final needsPrice = bodyKey.contains('Price') || bodyKey.contains('Completed');
    final body = (needsPrice && d['price'] == null) || (bodyKey.contains('OpenRequest') && d['category'] == null)
        ? s('body')
        : t.tr(bodyKey, vars);
    return (title: t.tr('notifications.type${meta.$1}Title'), body: body, icon: meta.$2);
  }
  final title = s('title').isNotEmpty ? s('title') : (s('message').isNotEmpty ? s('message') : _prettyType(n.type));
  final body = s('body').isNotEmpty ? s('body') : (d['reference'] != null ? t.notifications.bookingRef(ref: s('reference')) : '');
  final lt = n.type.toLowerCase();
  final icon = lt.contains('support')
      ? Ionicons.chatbubblesOutline
      : lt.contains('tractor')
          ? Icons.agriculture
          : lt.contains('listing') || lt.contains('photo')
          ? Ionicons.imagesOutline
          : lt.contains('booking')
              ? Ionicons.receiptOutline
              : lt.contains('payment')
                  ? Ionicons.cashOutline
                  : lt.contains('message')
                      ? Ionicons.chatbubbleOutline
                      : Ionicons.notificationsOutline;
  return (title: title, body: body, icon: icon);
}

String _prettyType(String type) {
  final short = type.split('\\').last;
  return short.replaceFirst(RegExp(r'Notification$'), '').replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}');
}

/// Where tapping should go.
String? _destination(AppNotification n) {
  final d = n.data;
  final type = d['type'];
  // MARKET (disabled): requests and listings land on İşlərim / the console.
  if (type == 'open_request') return '/bookings';
  if (type == 'support_reply') return '/support';
  if (type == 'support_message') return d['support_thread_id'] != null ? '/admin/support/${d['support_thread_id']}' : '/admin/support';
  if (type == 'listing_submitted') return '/admin';
  if (type == 'listing_approved' || type == 'listing_rejected' || type == 'listing_photos_removed') return '/bookings';
  // The admin's check of one tractor: open it (to fix and resend).
  if (type == 'tractor_equipment_approved' || type == 'tractor_equipment_rejected') {
    return d['equipment_id'] != null ? '/equipment/${d['equipment_id']}' : '/equipment';
  }
  // A company made me one of its operators: its tractors are in my list.
  if (type == 'tractor_crew_added') return '/equipment';
  // A won or unpaid lot is really about the order.
  if (d['booking_id'] != null) return '/booking/${d['booking_id']}';
  // HƏRRAC (disabled): if (d['auction_id'] != null) return '/auction/${d['auction_id']}';
  return null;
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return InfiniteQueryBuilder<AppNotification>(
      queryKey: [...Qk.notifications, 'feed'],
      fetchPage: NotificationApi.page,
      builder: (context, q) {
        final unread = (q.extra['unread_count'] as num?)?.toInt() ?? 0;
        return Scaffold(
          appBar: AppBar(
            title: Text(t.notifications.title),
            actions: [
              if (unread > 0)
                TextButton(
                  onPressed: () async {
                    await NotificationApi.markAllRead();
                    queryClient.invalidate(Qk.notifications);
                  },
                  child: Text(t.notifications.markAllRead, style: TextStyle(color: context.c.primary, fontWeight: FontWeight.w700, fontSize: AppFont.sm)),
                ),
            ],
          ),
          body: q.loading
              ? const LoadingView()
              : RefreshIndicator(
                  color: context.c.primary,
                  onRefresh: q.refetch,
                  child: q.items.isEmpty
                      ? ListView(children: [
                          SizedBox(
                            height: 420,
                            child: EmptyState(icon: Ionicons.notificationsOutline, title: t.notifications.noNotifications, message: t.notifications.allCaughtUp),
                          ),
                        ])
                      : NotificationListener<ScrollNotification>(
                          onNotification: (n) {
                            if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) q.loadMore();
                            return false;
                          },
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                            itemCount: q.items.length + 1,
                            separatorBuilder: (_, _) => Container(height: 1, color: context.c.border),
                            itemBuilder: (context, i) {
                              if (i == q.items.length) return InfiniteFooter(loading: q.loadingMore);
                              final n = q.items[i];
                              final d = _describe(n, t);
                              final isUnread = n.readAt == null;
                              return Pressable(
                                onPressed: () {
                                  if (isUnread) {
                                    NotificationApi.markRead(n.id).then((_) => queryClient.invalidate(Qk.notifications)).catchError((_) {});
                                  }
                                  final dest = _destination(n);
                                  if (dest != null) context.push(dest);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(color: isUnread ? context.c.primarySoft : context.c.graySoft, shape: BoxShape.circle),
                                      child: Icon(d.icon, size: 20, color: isUnread ? context.c.primary : context.c.muted),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Text(d.title,
                                            style: TextStyle(fontSize: AppFont.base, fontWeight: isUnread ? FontWeight.w700 : FontWeight.w600, color: context.c.foreground)),
                                        if (d.body.isNotEmpty) ...[const SizedBox(height: 2), MutedText(d.body)],
                                        const SizedBox(height: 2),
                                        Text(relative(n.createdAt), style: TextStyle(fontSize: AppFont.xs, color: context.c.mutedSoft)),
                                      ]),
                                    ),
                                    if (isUnread)
                                      Container(
                                        width: 9,
                                        height: 9,
                                        margin: const EdgeInsets.only(top: 6, left: AppSpacing.sm),
                                        decoration: BoxDecoration(color: context.c.primary, shape: BoxShape.circle),
                                      ),
                                  ]),
                                ),
                              );
                            },
                          ),
                        ),
                ),
        );
      },
    );
  }
}
