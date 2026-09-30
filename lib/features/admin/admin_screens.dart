// Admin console — ports of app/admin/*. Distinct dark "console" chrome so admin
// never reads as the consumer app. Non-admins are bounced back to the app.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/json.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/support_chat.dart';
import '../../widgets/ui.dart';

/// The dark console palette, deliberately unlike the light consumer app.
abstract final class _A {
  static const bg = Color(0xFF0E1A14);
  static const surface = Color(0xFF172A20);
  static const surfaceHi = Color(0xFF1D3528);
  static const border = Color(0xFF28402F);
  static const text = Color(0xFFE9F1EA);
  static const muted = Color(0xFF8AA396);
  static const lime = Color(0xFF6CC24A);
  static const gold = Color(0xFFE0A92E);
  static const red = Color(0xFFE87A6B);
  static const header = Color(0xFF13261B);
  static const content = Color(0xFFEEF2EC);
}

/// Console scaffold: dark header, admin-only.
class _AdminScaffold extends ConsumerWidget {
  const _AdminScaffold({required this.title, required this.body, this.actions, this.dark = false});
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final bool dark;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    if (!auth.loading && !auth.hasRole('admin')) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/');
      });
      return const Scaffold(body: LoadingView());
    }
    return Scaffold(
      backgroundColor: dark ? _A.bg : _A.content,
      appBar: AppBar(
        backgroundColor: _A.header,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: AppFont.md),
        title: Text(title, overflow: TextOverflow.ellipsis),
        actions: actions,
      ),
      body: body,
    );
  }
}

String _err(BuildContext context, Object? e) => e is ApiError ? e.message : context.t.common.error;

// ---------------------------------------------------------------- Dashboard

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return _AdminScaffold(
      title: t.admin.title,
      dark: true,
      body: QueryBuilder<Json>(
        queryKey: const ['admin', 'stats'],
        fetch: AdminApi.stats,
        builder: (context, q) {
          if (q.loading && q.data == null) return const LoadingView();
          final s = q.data;
          if (s == null) return ErrorView(message: _err(context, q.error), onRetry: q.refetch);
          int n(String block, String key) => J.int_(J.map(s[block])[key]);
          num m(String block, String key) => J.dbl(J.map(s[block])[key]);
          final pending = n('listings', 'pending_approval');
          return QueryBuilder<List<SupportThread>>(
            queryKey: const ['admin', 'support', 'open'],
            fetch: () => AdminApi.supportThreads('open'),
            builder: (context, support) {
              final openSupport = support.data?.length ?? 0;
              return ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
                Row(children: [
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: _A.lime, shape: BoxShape.circle)),
                  const SizedBox(width: AppSpacing.sm),
                  Text(azUpper(t.admin.title), style: const TextStyle(color: _A.muted, fontSize: AppFont.xs, letterSpacing: 1, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: AppSpacing.md),
                Bouncy(
                  onPressed: () => context.push('/admin/listings'),
                  child: _ActionRow(
                    icon: Ionicons.shieldCheckmarkOutline,
                    title: t.admin.pendingListings,
                    subtitle: t.admin.pendingCount(count: pending),
                    count: pending,
                    tone: pending > 0 ? _A.gold : _A.muted,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Bouncy(
                  onPressed: () => context.push('/admin/support'),
                  child: _ActionRow(
                    icon: Ionicons.chatbubblesOutline,
                    title: t.admin.support,
                    subtitle: t.admin.supportOpenCount(count: openSupport),
                    count: openSupport,
                    tone: openSupport > 0 ? _A.lime : _A.muted,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Bouncy(
                  onPressed: () => context.push('/admin/conversations'),
                  child: _ActionRow(icon: Ionicons.eyeOutline, title: t.admin.conversations, subtitle: t.admin.conversationsSub, count: 0, tone: _A.muted),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(azUpper(t.admin.overview), style: const TextStyle(color: _A.muted, fontSize: AppFont.xs, letterSpacing: 0.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSpacing.md),
                LayoutBuilder(builder: (context, c) {
                  final w = (c.maxWidth - AppSpacing.md) / 2;
                  return Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.md, children: [
                    for (final st in [
                      _Stat(icon: Ionicons.peopleOutline, label: t.admin.users, value: n('users', 'total'), tone: _A.lime),
                      _Stat(icon: Ionicons.pricetagsOutline, label: t.admin.listingsTotal, value: n('listings', 'total'), tone: _A.lime),
                      _Stat(icon: Ionicons.receiptOutline, label: t.admin.bookings, value: n('bookings', 'total'), tone: _A.lime),
                      _Stat(icon: Ionicons.personRemoveOutline, label: t.admin.suspended, value: n('users', 'suspended'), tone: _A.red),
                      _Stat(icon: Ionicons.cashOutline, label: t.admin.revenue, valueText: fmtMoney(m('payments', 'completed_total')), tone: _A.gold),
                      _Stat(icon: Ionicons.timeOutline, label: t.admin.inEscrow, valueText: fmtMoney(m('payments', 'pending_total')), tone: _A.gold),
                    ])
                      SizedBox(width: w, child: st),
                  ]);
                }),
                const SizedBox(height: AppSpacing.lg),
                // Admins are unified accounts: let them dip into the marketplace
                // or open their profile (sign out lives there).
                Row(children: [
                  Expanded(child: Bouncy(onPressed: () => context.go('/?browse=1'), child: _NavLink(icon: Ionicons.storefrontOutline, label: t.tabs.discover))),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Bouncy(onPressed: () => context.go('/profile'), child: _NavLink(icon: Ionicons.personCircleOutline, label: t.tabs.profile))),
                ]),
              ]);
            },
          );
        },
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(color: _A.surface, border: Border.all(color: _A.border), borderRadius: BorderRadius.circular(AppRadius.lg)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 18, color: _A.muted),
          const SizedBox(width: AppSpacing.sm),
          Text(label, style: const TextStyle(color: _A.text, fontWeight: FontWeight.w600, fontSize: AppFont.sm)),
        ]),
      );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.icon, required this.title, required this.subtitle, required this.count, required this.tone});
  final IconData icon;
  final String title, subtitle;
  final int count;
  final Color tone;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(color: _A.surface, border: Border.all(color: _A.border), borderRadius: BorderRadius.circular(AppRadius.lg)),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: _A.surfaceHi, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 20, color: tone),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: _A.text, fontWeight: FontWeight.w700, fontSize: AppFont.md)),
              Text(subtitle, style: const TextStyle(color: _A.muted, fontSize: AppFont.sm)),
            ]),
          ),
          if (count > 0)
            Container(
              constraints: const BoxConstraints(minWidth: 26),
              height: 26,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: tone, borderRadius: BorderRadius.circular(13)),
              child: Text('$count', style: const TextStyle(color: _A.bg, fontWeight: FontWeight.w800, fontSize: AppFont.sm)),
            ),
        ]),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, this.value, this.valueText, required this.tone});
  final IconData icon;
  final String label;
  final int? value;
  final String? valueText;
  final Color tone;
  @override
  Widget build(BuildContext context) {
    const big = TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: _A.text);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: _A.surface, border: Border.all(color: _A.border), borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 18, color: tone),
        const SizedBox(height: 6),
        if (value != null)
          // Count up from zero, like the RN CountUp.
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value!.toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => Text('${v.round()}', style: big),
          )
        else
          Text(valueText ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: big),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: AppFont.xs, color: _A.muted)),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Shared list shell

Widget _infiniteList<T>(InfiniteState<T> q, Widget Function(T) row, Widget empty, {EdgeInsets? padding}) {
  return RefreshIndicator(
    color: AppColors.primary,
    onRefresh: q.refetch,
    child: NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) q.loadMore();
        return false;
      },
      child: q.items.isEmpty
          ? ListView(physics: const AlwaysScrollableScrollPhysics(), children: [empty])
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
              itemCount: q.items.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, i) => i == q.items.length ? InfiniteFooter(loading: q.loadingMore) : row(q.items[i]),
            ),
    ),
  );
}

// ---------------------------------------------------------------- Moderation queue

class AdminListingsScreen extends StatefulWidget {
  const AdminListingsScreen({super.key});
  @override
  State<AdminListingsScreen> createState() => _AdminListingsScreenState();
}

class _AdminListingsScreenState extends State<AdminListingsScreen> {
  String _status = 'pending';

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final filters = {'pending': t.admin.filterPending, 'approved': t.admin.filterApproved, 'rejected': t.admin.filterRejected};
    return _AdminScaffold(
      title: t.admin.moderation,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(children: [
            for (final f in filters.entries) ...[
              if (f.key != 'pending') const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Pressable(
                  onPressed: () => setState(() => _status = f.key),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _status == f.key ? AppColors.primary : AppColors.card,
                      border: Border.all(color: _status == f.key ? AppColors.primary : AppColors.border),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Text(f.value,
                        style: TextStyle(color: _status == f.key ? Colors.white : AppColors.foreground, fontWeight: FontWeight.w700, fontSize: AppFont.sm)),
                  ),
                ),
              ),
            ],
          ]),
        ),
        Expanded(
          child: InfiniteQueryBuilder<Listing>(
            queryKey: ['admin', 'listings', _status, 'feed'],
            fetchPage: (page) => AdminApi.listingsPage(_status, page),
            builder: (context, q) {
              if (q.loading && q.items.isEmpty) return const LoadingView();
              if (q.error != null && q.items.isEmpty) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
              return _infiniteList<Listing>(
                q,
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
                (l) => Pressable(
                  onPressed: () => context.push('/admin/listings/${l.id}'),
                  child: AppCard(
                    child: Row(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: ListingPhoto(type: l.type, photoUrl: l.photoUrl, width: 56, height: 56),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.foreground)),
                          MutedText('${l.provider?.name ?? ''} · ${priceLabel(l, t)}', maxLines: 1),
                        ]),
                      ),
                      ModerationBadge(status: l.approvalStatus, showApproved: true),
                    ]),
                  ),
                ),
                SizedBox(
                  height: 360,
                  child: EmptyState(icon: Ionicons.checkmarkDoneOutline, title: t.admin.queueEmptyTitle, message: t.admin.queueEmptyBody),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Review one listing

class AdminListingReviewScreen extends StatefulWidget {
  const AdminListingReviewScreen({super.key, required this.id});
  final int id;
  @override
  State<AdminListingReviewScreen> createState() => _AdminListingReviewScreenState();
}

class _AdminListingReviewScreenState extends State<AdminListingReviewScreen> {
  final _message = TextEditingController();
  final _photosReason = TextEditingController();
  final _removed = <String>{};
  String? _error;
  bool _approving = false, _rejecting = false;

  @override
  void dispose() {
    _message.dispose();
    _photosReason.dispose();
    super.dispose();
  }

  Future<void> _act(Future<Object?> Function() f, void Function(bool) busy) async {
    setState(() {
      _error = null;
      busy(true);
    });
    try {
      await f();
      queryClient.invalidate(const ['admin']);
      queryClient.invalidate(const ['listings']);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) setState(() => _error = _err(context, e));
    } finally {
      if (mounted) setState(() => busy(false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return QueryBuilder<Listing>(
      queryKey: ['admin', 'listing', widget.id],
      fetch: () => AdminApi.listing(widget.id),
      builder: (context, q) {
        final l = q.data;
        if (l == null) {
          return _AdminScaffold(
            title: t.admin.moderation,
            body: q.loading ? const LoadingView() : ErrorView(message: _err(context, q.error), onRetry: q.refetch),
          );
        }
        final photos = l.photos.isNotEmpty ? l.photos : [if (l.photoUrl != null) l.photoUrl!];
        final removedCount = photos.where(_removed.contains).length;
        final busy = _approving || _rejecting;

        void approve() {
          if (removedCount > 0 && _photosReason.text.trim().isEmpty) return setState(() => _error = t.admin.needPhotosReason);
          _act(
            () => AdminApi.approveListing(l.id, {
              if (_message.text.trim().isNotEmpty) 'note': _message.text.trim(),
              'photos': photos.where((p) => !_removed.contains(p)).toList(),
              if (removedCount > 0) 'photos_reason': _photosReason.text.trim(),
            }),
            (b) => _approving = b,
          );
        }

        void reject() {
          if (_message.text.trim().isEmpty) return setState(() => _error = t.admin.needRejectMessage);
          _act(() => AdminApi.rejectListing(l.id, _message.text.trim()), (b) => _rejecting = b);
        }

        Widget row(String label, String value) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: const TextStyle(color: AppColors.muted, fontSize: AppFont.sm)),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(value,
                      textAlign: TextAlign.right, style: const TextStyle(color: AppColors.foreground, fontSize: AppFont.sm, fontWeight: FontWeight.w600)),
                ),
              ]),
            );

        return _AdminScaffold(
          title: l.title,
          body: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl * 2),
            children: [
              Align(alignment: Alignment.centerLeft, child: ModerationBadge(status: l.approvalStatus, showApproved: true)),
              const SizedBox(height: AppSpacing.lg),
              if (photos.isNotEmpty) ...[
                SectionHeader(t.admin.photos),
                MutedText(t.admin.photosHint),
                const SizedBox(height: AppSpacing.sm),
                LayoutBuilder(builder: (context, c) {
                  final w = (c.maxWidth - AppSpacing.sm * 2) / 3;
                  return Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
                    for (final p in photos)
                      Pressable(
                        onPressed: () => setState(() => _removed.contains(p) ? _removed.remove(p) : _removed.add(p)),
                        child: SizedBox(
                          width: w,
                          height: w,
                          child: Stack(fit: StackFit.expand, children: [
                            Opacity(
                              opacity: _removed.contains(p) ? 0.3 : 1,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                child: CachedNetworkImage(imageUrl: p, fit: BoxFit.contain),
                              ),
                            ),
                            if (_removed.contains(p))
                              Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(AppRadius.sm)),
                                  child: Text(t.admin.removed, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                                ),
                              ),
                          ]),
                        ),
                      ),
                  ]);
                }),
                const SizedBox(height: AppSpacing.lg),
              ],
              SectionHeader(t.admin.details),
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  row(t.admin.seller, l.provider?.name ?? ''),
                  row(t.newListing.category, categoryName(l.category?.name, l.category?.slug)),
                  row(t.newListing.price, priceLabel(l, t)),
                  if ((l.description ?? '').isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(l.description!, style: const TextStyle(color: AppColors.foreground, fontSize: AppFont.sm)),
                    ),
                ]),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (removedCount > 0) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF3DF),
                    border: Border.all(color: const Color(0xFFECCF8A)),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: AppField(
                    label: '${t.admin.photosReason} *',
                    placeholder: t.admin.photosReasonPlaceholder,
                    controller: _photosReason,
                    minLines: 2,
                    maxLines: 5,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              AppField(label: t.admin.message, placeholder: t.admin.messagePlaceholder, controller: _message, minLines: 3, maxLines: 6),
              const SizedBox(height: AppSpacing.lg),
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(color: AppColors.dangerSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
                  child: Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: AppFont.sm)),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              Row(children: [
                Expanded(child: AppButton(t.admin.approve, icon: Ionicons.checkmark, full: true, loading: _approving, onPressed: busy ? null : approve)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(t.admin.reject,
                      icon: Ionicons.close, variant: ButtonVariant.danger, full: true, loading: _rejecting, onPressed: busy ? null : reject),
                ),
              ]),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- Support inbox

class AdminSupportInboxScreen extends StatelessWidget {
  const AdminSupportInboxScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return _AdminScaffold(
      title: t.admin.support,
      body: InfiniteQueryBuilder<SupportThread>(
        queryKey: const ['admin', 'support', 'open', 'feed'],
        fetchPage: (page) => AdminApi.supportThreadsPage('open', page),
        refetchInterval: const Duration(seconds: 20),
        builder: (context, q) {
          if (q.loading && q.items.isEmpty) return const LoadingView();
          if (q.error != null && q.items.isEmpty) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
          return _infiniteList<SupportThread>(
            q,
            (th) => Pressable(
              onPressed: () => context.push('/admin/support/${th.id}'),
              child: AppCard(
                child: Row(children: [
                  Avatar(name: th.user?.name ?? '?', uri: th.user?.avatarUrl),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(th.user?.name ?? '', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.foreground, fontSize: AppFont.sm)),
                      MutedText(th.latestMessage?.body ?? '', maxLines: 1),
                    ]),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(th.lastMessageAt != null ? fmtTime(th.lastMessageAt) : '', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                    if (th.unreadCount > 0) ...[const SizedBox(height: 4), CountBadge(count: th.unreadCount)],
                  ]),
                ]),
              ),
            ),
            SizedBox(height: 400, child: EmptyState(icon: Ionicons.chatbubblesOutline, title: t.admin.supportEmptyTitle, message: t.admin.supportEmptyBody)),
          );
        },
      ),
    );
  }
}

class AdminSupportThreadScreen extends ConsumerStatefulWidget {
  const AdminSupportThreadScreen({super.key, required this.id});
  final int id;
  @override
  ConsumerState<AdminSupportThreadScreen> createState() => _AdminSupportThreadScreenState();
}

class _AdminSupportThreadScreenState extends ConsumerState<AdminSupportThreadScreen> {
  bool _sending = false;

  void _invalidate() => queryClient.invalidate(const ['admin', 'support']);

  Future<bool> _reply(String body, String? attachment) async {
    setState(() => _sending = true);
    try {
      await AdminApi.supportReply(widget.id, body, attachment);
      _invalidate();
      return true;
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_err(context, e))));
      return false;
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final me = ref.watch(authProvider).user?.id ?? 0;
    return QueryBuilder<SupportThread>(
      queryKey: ['admin', 'support', widget.id],
      fetch: () => AdminApi.supportThread(widget.id),
      refetchInterval: const Duration(seconds: 15),
      builder: (context, q) {
        final th = q.data;
        final resolved = th?.status == 'resolved';
        return _AdminScaffold(
          title: th?.user?.name ?? t.admin.supportThreadTitle,
          actions: [
            if (th != null && !resolved)
              TextButton(
                onPressed: () async {
                  try {
                    await AdminApi.supportResolve(widget.id);
                    _invalidate();
                  } catch (_) {}
                },
                child: Text(t.admin.resolve, style: const TextStyle(color: _A.lime, fontWeight: FontWeight.w700)),
              ),
          ],
          body: th == null
              ? (q.loading ? const LoadingView() : ErrorView(message: _err(context, q.error), onRetry: q.refetch))
              : Column(children: [
                  if (th.rating != null)
                    Container(
                      margin: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      width: double.infinity,
                      decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(14)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Text(t.admin.ratingLabel, style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: AppColors.primary)),
                          const SizedBox(width: AppSpacing.sm),
                          for (var n = 1; n <= 5; n++)
                            Icon(n <= th.rating! ? Ionicons.star : Ionicons.starOutline, size: 16, color: const Color(0xFFF5A623)),
                        ]),
                        if ((th.feedback ?? '').isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(th.feedback!, style: const TextStyle(fontSize: AppFont.sm, color: AppColors.foreground)),
                        ],
                      ]),
                    ),
                  Expanded(
                    child: SupportChat(
                      messages: th.messages ?? const [],
                      currentUserId: me,
                      onSend: _reply,
                      sending: _sending,
                      disabled: resolved,
                      emptyHint: resolved ? t.admin.supportResolvedNote : null,
                    ),
                  ),
                ]),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- Conversation oversight

String _participants(BuildContext context, Conversation? c) {
  final names = (c?.participants ?? const <User>[]).map((p) => p.name).where((n) => n.isNotEmpty).join('  ↔  ');
  return names.isEmpty ? context.t.messages.conversation : names;
}

/// Read-only oversight of user↔user conversations (safety/moderation).
class AdminConversationsScreen extends StatelessWidget {
  const AdminConversationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return _AdminScaffold(
      title: t.admin.conversations,
      body: InfiniteQueryBuilder<Conversation>(
        queryKey: const ['admin', 'conversations', 'feed'],
        fetchPage: AdminApi.conversationsPage,
        refetchInterval: const Duration(seconds: 30),
        builder: (context, q) {
          if (q.loading && q.items.isEmpty) return const LoadingView();
          if (q.error != null && q.items.isEmpty) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
          return _infiniteList<Conversation>(
            q,
            (c) {
              final first = (c.participants ?? const <User>[]).firstOrNull;
              return Pressable(
                onPressed: () => context.push('/admin/conversation/${c.id}'),
                child: AppCard(
                  child: Row(children: [
                    Avatar(name: first?.name ?? '?', uri: first?.avatarUrl),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_participants(context, c),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.foreground, fontSize: AppFont.sm)),
                        if ((c.subject ?? '').isNotEmpty) MutedText(c.subject!, maxLines: 1),
                      ]),
                    ),
                    Text(c.lastMessageAt != null ? fmtTime(c.lastMessageAt) : '', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                  ]),
                ),
              );
            },
            SizedBox(height: 400, child: EmptyState(icon: Ionicons.chatbubblesOutline, title: t.admin.conversationsEmpty, message: t.admin.conversationsSub)),
          );
        },
      ),
    );
  }
}

class AdminConversationScreen extends StatelessWidget {
  const AdminConversationScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) {
    return QueryBuilder<Conversation>(
      queryKey: ['admin', 'conversation', id],
      fetch: () => AdminApi.conversation(id),
      builder: (context, meta) => _AdminScaffold(
        title: _participants(context, meta.data),
        body: QueryBuilder<List<Message>>(
          queryKey: ['admin', 'conversation', id, 'messages'],
          fetch: () => AdminApi.conversationMessages(id),
          refetchInterval: const Duration(seconds: 20),
          builder: (context, q) {
            if (q.loading && q.data == null) return const LoadingView();
            if (q.data == null) return ErrorView(message: _err(context, q.error), onRetry: q.refetch);
            // The API returns newest-first; a reversed list puts newest at the bottom.
            final data = q.data!;
            return ListView.separated(
              reverse: true,
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: data.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, i) => _AdminBubble(message: data[i]),
            );
          },
        ),
      ),
    );
  }
}

/// Every message left-aligned with its sender: the admin is a neutral observer.
class _AdminBubble extends StatelessWidget {
  const _AdminBubble({required this.message});
  final Message message;
  @override
  Widget build(BuildContext context) {
    final m = message;
    final hasBody = m.body.isNotEmpty;
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Avatar(name: m.sender?.name, uri: m.sender?.avatarUrl, size: 28),
      const SizedBox(width: AppSpacing.sm),
      Flexible(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 13),
            decoration: BoxDecoration(
              color: AppColors.card,
              border: Border.all(color: AppColors.border),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.lg),
                topRight: Radius.circular(AppRadius.lg),
                bottomRight: Radius.circular(AppRadius.lg),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              if (m.sender != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(m.sender!.name, style: const TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ),
              if (m.attachmentUrl != null)
                Padding(
                  padding: EdgeInsets.only(bottom: hasBody ? 6 : 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: CachedNetworkImage(imageUrl: m.attachmentUrl!, width: 200, height: 200, fit: BoxFit.cover),
                  ),
                ),
              if (hasBody) Text(m.body, style: const TextStyle(fontSize: AppFont.base, color: AppColors.foreground)),
              const SizedBox(height: 3),
              Align(alignment: Alignment.centerRight, widthFactor: 1, child: Text(fmtTime(m.createdAt), style: const TextStyle(fontSize: 10, color: AppColors.mutedSoft))),
            ]),
          ),
        ),
      ),
    ]);
  }
}
