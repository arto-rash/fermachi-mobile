// One lot. Live over the lot's public channel, with a slow poll
// behind it so a Reverb outage only costs a few seconds.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/realtime.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/share_button.dart';
import '../../widgets/ui.dart';
import 'auction_widgets.dart';
import '../../widgets/delights/celebrate.dart';
import '../../app/routes.dart';

void _invalidateAll(int id) {
  queryClient.invalidate(Qk.auction(id));
  queryClient.invalidate(Qk.auctionBids(id));
  queryClient.invalidate(const ['auctions']);
  queryClient.invalidate(const ['my-auctions']);
}

/// Lots whose win was already celebrated this session.
final _celebratedWins = <int>{};

class AuctionScreen extends ConsumerStatefulWidget {
  const AuctionScreen({super.key, required this.id});
  final int id;
  @override
  ConsumerState<AuctionScreen> createState() => _AuctionScreenState();
}

class _AuctionScreenState extends ConsumerState<AuctionScreen> {
  bool _live = false, _showAllBids = false, _busy = false;
  final _unlisten = <void Function()>[];

  @override
  void initState() {
    super.initState();
    // The channel is public: only the socket is needed, no auth.
    final ch = 'auction.${widget.id}';
    _unlisten
      ..add(
        Realtime.instance.listen(ch, 'bid.placed', (e) {
          final prev = queryClient.peek<Auction>(Qk.auction(widget.id));
          if (prev != null) {
            final leading = e['leading_alias_no'];
            queryClient.setData(
              Qk.auction(widget.id),
              Auction.fromJson({
                ...prev.toJson(),
                for (final k in const [
                  'status',
                  'current_price',
                  'min_next_bid',
                  'increment',
                  'bid_count',
                  'bidder_count',
                  'ends_at',
                  'extension_count',
                  'reserve_met',
                  'leading_alias_no',
                  'server_time',
                ])
                  if (e.containsKey(k)) k: e[k],
                'is_extended': ((e['extension_count'] as num?) ?? 0) > 0,
                // Whoever leads now, it is us only if the alias is ours.
                'am_leading': prev.myAliasNo != null && prev.myAliasNo == leading,
              }),
            );
          }
          queryClient.invalidate(Qk.auctionBids(widget.id));
        }),
      )
      // The outcome (who won, the order) is server state, so re-read.
      ..add(
        Realtime.instance.listen(ch, 'auction.closed', (_) {
          queryClient.invalidate(Qk.auction(widget.id));
          queryClient.invalidate(Qk.auctionBids(widget.id));
        }),
      );
  }

  @override
  void dispose() {
    for (final u in _unlisten) {
      u();
    }
    super.dispose();
  }

  Future<void> _run(Future<Object?> Function() action, {String? errorTitle}) async {
    final t = context.t;
    setState(() => _busy = true);
    try {
      await action();
      _invalidateAll(widget.id);
    } catch (e) {
      if (mounted) unawaited(showAlert(context, errorTitle ?? t.common.error, e is ApiError ? e.message : t.common.failed));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm(String message, Future<Object?> Function() action) async {
    final t = context.t;
    if (await showConfirm(context, title: t.auction.title, message: message, confirmLabel: t.common.ok)) unawaited(_run(action));
  }

  Future<void> _toggleWatch(Auction a) async {
    try {
      final fresh = await (a.isWatching == true ? AuctionApi.unwatch(a.id) : AuctionApi.watch(a.id));
      queryClient.setData(Qk.auction(a.id), fresh);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final isAdmin = ref.watch(authProvider).hasRole('admin');
    return QueryBuilder<Auction>(
      queryKey: Qk.auction(widget.id),
      fetch: () => AuctionApi.get(widget.id),
      // The socket is the fast path; this covers a Reverb outage.
      refetchInterval: _live ? const Duration(seconds: 10) : null,
      builder: (context, q) {
        final a = q.data;
        if (a == null) {
          return Scaffold(
            appBar: AppBar(title: Text(t.auction.title)),
            body: q.loading ? const LoadingView() : ErrorView(message: q.error != null ? q.errorMessage : t.common.notFound, onRetry: q.refetch),
          );
        }
        final live = a.status == 'live';
        if (live != _live) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? setState(() => _live = live) : null);
        // You won this lot: celebrate once per lot per session.
        if (a.status == 'sold' && a.iWon == true && _celebratedWins.add(a.id)) {
          WidgetsBinding.instance.addPostFrameCallback((_) => celebrate(Wins.auctionWon));
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(a.listing?.title ?? t.auction.title, overflow: TextOverflow.ellipsis),
            actions: [
              ShareButton(title: a.listing?.title ?? t.auction.title, webPath: '/auctions/${a.id}'),
              if (a.isSeller != true && (live || a.status == 'scheduled'))
                IconButton(
                  onPressed: () => _toggleWatch(a),
                  icon: Icon(
                    a.isWatching == true ? Ionicons.bookmark : Ionicons.bookmarkOutline,
                    size: 22,
                    color: a.isWatching == true ? AppColors.primary : AppColors.muted,
                  ),
                ),
            ],
          ),
          body: Column(
            children: [
              Expanded(child: _body(context, a, isAdmin)),
              // The one action, where the thumb is.
              if (live)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, MediaQuery.paddingOf(context).bottom + AppSpacing.md),
                  decoration: const BoxDecoration(
                    color: AppColors.card,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: a.isSeller == true
                      ? _note(t.auction.sellerCannotBid)
                      : isAdmin
                      ? _note(t.auction.adminBrowseOnly)
                      : a.needsSima == true
                      ? _note(t.auction.simaWhy)
                      : AppButton(t.auction.placeBid, icon: Icons.gavel, full: true, onPressed: () => showBidSheet(context, a)),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _note(String s) => Text(
    s,
    textAlign: TextAlign.center,
    style: const TextStyle(fontSize: AppFont.sm, color: AppColors.muted),
  );

  Widget _body(BuildContext context, Auction a, bool isAdmin) {
    final t = context.t;
    final l = a.listing;
    final live = a.status == 'live';
    final price = a.currentPrice ?? a.startingPrice;
    final attributeRows = (l?.attributes ?? const <String, dynamic>{}).entries
        .where((e) => e.value != null && e.value != '' && !kReportedKeys.contains(e.key))
        .toList();
    final pathLabel = categoryPathLabel(l?.categoryPath?.map((c) => (name: c.name, slug: c.slug)));
    final catLabel = pathLabel.isNotEmpty ? pathLabel : categoryName(l?.category?.name, l?.category?.slug);
    String gradeKey(String g) => g == 'parts'
        ? 'Parts'
        : g == 'scrap'
        ? 'Scrap'
        : 'Reparable';
    const gap = SizedBox(height: AppSpacing.md);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => _invalidateAll(a.id),
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          if (l != null) ListingGallery(listing: l, height: 240),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  azUpper(catLabel.isNotEmpty ? catLabel : t.auction.title),
                  maxLines: 2,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: AppColors.primary),
                ),
                const SizedBox(height: 6),
                Text(
                  l?.title ?? '${t.auction.lot} #${a.id}',
                  style: const TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: AppColors.foreground),
                ),
                // What the lot is: a machine, a donor for parts, or metal by weight.
                if (l?.lotGrade != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      LotGradeBadge(grade: l!.lotGrade),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          t.tr('auction.grade${gradeKey(l.lotGrade!)}Hint'),
                          style: const TextStyle(fontSize: AppFont.xs, color: AppColors.muted),
                        ),
                      ),
                    ],
                  ),
                ],
                gap,

                // The sale this lot belongs to, and its turn in the closing order.
                if (a.event != null) ...[
                  Pressable(
                    onPressed: () => context.push(Routes.sale(a.event!.slug)),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MutedText(a.lotNumber != null ? t.auction.lotNumber(n: a.lotNumber!) : t.auction.inSale),
                          Text(
                            a.event!.title,
                            style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: AppColors.foreground),
                          ),
                          if (a.event!.location != null) MutedText(a.event!.location!),
                        ],
                      ),
                    ),
                  ),
                  gap,
                ],

                // Price, clock and where this viewer stands.
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          AuctionStatusBadge(status: a.status),
                          if (a.hasReserve)
                            AppBadge(
                              a.reserveMet == true ? t.auction.reserveMet : t.auction.reserveNotMet,
                              tone: a.reserveMet == true ? StatusTone.green : StatusTone.amber,
                            ),
                          if (live && a.isExtended) AppBadge(t.auction.extended, tone: StatusTone.amber),
                        ],
                      ),
                      gap,
                      MutedText(a.currentPrice != null ? t.auction.currentBid : t.auction.startingPrice),
                      Text(
                        fmtMoney(price, a.currency),
                        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.primary),
                      ),
                      MutedText(a.bidCount > 0 ? '${t.auction.bids(n: a.bidCount)} · ${t.auction.bidders(n: a.bidderCount)}' : t.auction.noBidsYet),
                      if (live || a.status == 'scheduled') ...[
                        gap,
                        MutedText(live ? t.auction.endsIn : t.auction.startsIn),
                        Countdown(
                          to: live ? a.endsAt : a.startsAt,
                          serverNow: a.serverTime,
                          style: const TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: AppColors.foreground),
                          onZero: () => _invalidateAll(a.id),
                        ),
                        MutedText(fmtDateTime(live ? a.endsAt : a.startsAt)),
                      ],
                      if (live && a.amLeading == true) ...[
                        gap,
                        Text(
                          t.auction.youLead,
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
                        ),
                      ],
                      if (live && a.amLeading != true && a.myMaxBid != null) ...[
                        gap,
                        Text(
                          t.auction.outbid,
                          style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700),
                        ),
                      ],
                      if (a.myMaxBid != null) MutedText(t.auction.yourMaxIs(price: fmtMoney(a.myMaxBid, a.currency))),
                      if (a.reservePrice != null) MutedText('${t.auction.reservePrice}: ${fmtMoney(a.reservePrice, a.currency)}'),
                    ],
                  ),
                ),
                gap,

                // Buy Now: the way past a long wait, while nobody has bid.
                if (live && a.canBuyNow) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      border: Border.all(color: AppColors.primary),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              child: Text(
                                t.auction.buyNowPrice,
                                style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: AppColors.primary),
                              ),
                            ),
                            Text(
                              fmtMoney(a.buyNowPrice, a.currency),
                              style: const TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: AppColors.primary),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        MutedText(t.auction.buyNowHint),
                        if (a.canBuyNowNow == true) ...[
                          const SizedBox(height: AppSpacing.sm),
                          AppButton(
                            t.auction.buyNow,
                            icon: Ionicons.flash,
                            full: true,
                            loading: _busy,
                            onPressed: () async {
                              if (await showConfirm(
                                context,
                                title: t.auction.buyNow,
                                message: t.auction.buyNowConfirm(price: fmtMoney(a.buyNowPrice, a.currency)),
                                confirmLabel: t.common.ok,
                              )) {
                                unawaited(_run(() => AuctionApi.buyNow(a.id), errorTitle: t.auction.couldNotBuy));
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  gap,
                ],

                // Identity. A bid is a commitment, so the auction asks for SIMA.
                if (live && a.isSeller != true && !isAdmin && a.needsSima == true) ...[_SimaGate(onVerified: () => _invalidateAll(a.id)), gap],

                // The outcome, once there is one.
                if (a.status == 'sold') ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(t.auction.hammer),
                        Text(
                          fmtMoney(a.hammerPrice, a.currency),
                          style: const TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: AppColors.foreground),
                        ),
                        if (a.boughtNowAt != null) ...[const SizedBox(height: 4), AppBadge(t.auction.bought, tone: StatusTone.green)],
                        if (a.iWon == true)
                          Text(
                            t.auction.won,
                            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
                          ),
                        if (a.isSeller == true) Text(t.auction.soldTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                        if (a.paymentDueAt != null && (a.iWon == true || a.isSeller == true)) MutedText(t.auction.payBy(date: fmtDateTime(a.paymentDueAt))),
                        if (a.iWon != true && a.isSeller != true && a.myMaxBid != null) MutedText(t.auction.lost),
                        if (a.order != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          AppButton(t.auction.goToOrder, icon: Ionicons.card, full: true, onPressed: () => context.push(Routes.booking(a.order!.id))),
                        ],
                      ],
                    ),
                  ),
                  gap,
                ],

                // The seller's call when the reserve was not reached.
                if (a.canAcceptReserve == true) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeader(t.auction.sellerDecision),
                        if (a.reserveDecisionDueAt != null) MutedText(t.auction.decisionUntil(date: fmtDateTime(a.reserveDecisionDueAt))),
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(
                          t.auction.acceptTopBid,
                          icon: Ionicons.checkmark,
                          full: true,
                          loading: _busy,
                          onPressed: () => _confirm(t.auction.acceptConfirm, () => AuctionApi.acceptReserve(a.id)),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(
                          t.auction.declineTopBid,
                          variant: ButtonVariant.outline,
                          full: true,
                          onPressed: () => _confirm(t.auction.declineConfirm, () => AuctionApi.declineReserve(a.id)),
                        ),
                      ],
                    ),
                  ),
                  gap,
                ],

                // How many times this lot may still go up (seller and admins only).
                if (a.runsUsed != null && a.runsAllowed != null) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.auction.attempts(used: a.runsUsed!, allowed: a.runsAllowed!),
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.foreground),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          a.runsAllowed! - a.runsUsed! > 0 ? t.auction.attemptsLeft(n: a.runsAllowed! - a.runsUsed!) : t.auction.attemptsNone,
                          style: const TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  gap,
                ],

                if (a.canCancel == true || a.canRelist == true) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (a.canRelist == true)
                          AppButton(
                            t.auction.relist,
                            icon: Ionicons.refresh,
                            full: true,
                            loading: _busy,
                            onPressed: () => _confirm(t.auction.relistConfirm, () => AuctionApi.relist(a.id)),
                          ),
                        if (a.canRelist == true && a.canCancel == true) const SizedBox(height: AppSpacing.sm),
                        if (a.canCancel == true)
                          AppButton(
                            t.auction.cancel,
                            variant: ButtonVariant.outline,
                            full: true,
                            onPressed: () => _confirm(t.auction.cancelConfirm, () => AuctionApi.cancel(a.id)),
                          ),
                      ],
                    ),
                  ),
                  gap,
                ],

                if (l != null && (l.quantityAvailable != null || (l.description ?? '').isNotEmpty)) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(t.listing.details),
                        if (l.quantityAvailable != null)
                          InfoRow(
                            icon: Ionicons.cubeOutline,
                            label: t.auction.lotQuantity,
                            value: '${_num(l.quantityAvailable!)}${l.unit != null ? ' ${l.unit}' : ''}',
                          ),
                        if ((l.description ?? '').isNotEmpty) BodyText(l.description!, style: const TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  ),
                  gap,
                ],

                ConditionReport(attributes: l?.attributes ?? const {}),

                if (attributeRows.isNotEmpty) ...[
                  gap,
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(t.listing.specs),
                        for (final e in attributeRows) InfoRow(icon: Ionicons.ellipseOutline, label: attributeLabel(t, e.key), value: '${e.value}'),
                      ],
                    ),
                  ),
                ],
                gap,

                // History, anonymised.
                QueryBuilder<ApiPage<AuctionBid>>(
                  queryKey: Qk.auctionBids(a.id),
                  fetch: () => AuctionApi.bids(a.id),
                  builder: (context, bq) {
                    final bids = bq.data?.data ?? const <AuctionBid>[];
                    final visible = _showAllBids ? bids : bids.take(8).toList();
                    return AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionHeader(t.auction.history),
                          if (bids.isEmpty) MutedText(t.auction.noHistory),
                          for (final b in visible)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${b.isMe ? t.auction.you : t.auction.bidderAlias(n: b.aliasNo)}${b.kind == 'auto' ? ' · ${t.auction.auto}' : ''}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: AppFont.sm,
                                        color: b.isMe ? AppColors.primary : AppColors.foreground,
                                        fontWeight: b.isMe ? FontWeight.w700 : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        fmtMoney(b.amount, a.currency),
                                        style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: AppColors.foreground),
                                      ),
                                      Text(relative(b.createdAt), style: const TextStyle(fontSize: 11, color: AppColors.mutedSoft)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          if (bids.length > 8 && !_showAllBids)
                            TextLink(t.auction.showAll, align: TextAlign.start, onPressed: () => setState(() => _showAllBids = true)),
                        ],
                      ),
                    );
                  },
                ),

                if (l?.provider != null) ...[
                  gap,
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(t.auction.seller),
                        Row(
                          children: [
                            Avatar(name: l!.provider!.name, uri: l.provider!.avatarUrl, size: 44),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.provider!.name,
                                    style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: AppColors.foreground),
                                  ),
                                  if (l.provider!.region != null) MutedText(titleCase(l.provider!.region!)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _num(num n) => n == n.roundToDouble() ? n.round().toString() : n.toString();

// ---------------------------------------------------------------- Bid sheet

/// The member names the most they will pay; the server bids the minimum
/// needed to keep them ahead, so the quick steps offer the minimum and a
/// couple of increments above it.
Future<void> showBidSheet(BuildContext context, Auction auction) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  barrierColor: Colors.black.withValues(alpha: 0.35),
  builder: (_) => _BidSheet(auction: auction),
);

class _BidSheet extends StatefulWidget {
  const _BidSheet({required this.auction});
  final Auction auction;
  @override
  State<_BidSheet> createState() => _BidSheetState();
}

class _BidSheetState extends State<_BidSheet> {
  late Auction _a = widget.auction;
  late final _amount = TextEditingController(text: _num(_a.minNextBid));
  String? _err, _result;
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = context.t;
    final v = int.tryParse(_amount.text);
    if (v == null) return;
    setState(() => _busy = true);
    try {
      final r = await AuctionApi.bid(_a.id, v);
      queryClient.setData(Qk.auction(_a.id), r.auction);
      queryClient.invalidate(Qk.auctionBids(_a.id));
      queryClient.invalidate(const ['auctions']);
      queryClient.invalidate(const ['my-auctions']);
      setState(() {
        _a = r.auction;
        _amount.text = _num(r.auction.minNextBid);
        _err = null;
        _result = switch (r.outcome.reason) {
          'tie_lost' => t.auction.tieLost,
          'outbid' => t.auction.outbid,
          'raised' => t.auction.raised,
          _ => t.auction.youLead,
        };
      });
      if (r.outcome.amLeading) {
        Timer(const Duration(milliseconds: 900), () {
          if (mounted) Navigator.pop(context);
        });
      }
    } catch (e) {
      // The server names the minimum when a bid is short, so use it.
      final body = e is ApiError ? e.body : null;
      final min = body is Map ? body['min_next_bid'] : null;
      setState(() {
        _result = null;
        if (min is num) _amount.text = _num(min);
        _err = e is ApiError ? e.message : t.auction.couldNotBid;
      });
      queryClient.invalidate(Qk.auction(_a.id));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final quick = [0, 1, 4].map((n) => _a.minNextBid + _a.increment * n).toList();
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t.auction.placeBid,
            style: const TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: AppColors.foreground),
          ),
          const SizedBox(height: AppSpacing.sm),
          MutedText(t.auction.minNext(price: fmtMoney(_a.minNextBid, _a.currency))),
          const SizedBox(height: AppSpacing.md),
          AppField(
            label: t.auction.yourMax,
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            autofocus: true,
            onChanged: (_) => setState(() {
              _err = null;
              _result = null;
            }),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final v in quick)
                Pressable(
                  onPressed: () => setState(() {
                    _err = null;
                    _amount.text = _num(v);
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                    decoration: BoxDecoration(
                      color: int.tryParse(_amount.text) == v ? AppColors.primary : AppColors.card,
                      border: Border.all(color: int.tryParse(_amount.text) == v ? AppColors.primary : AppColors.border),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      fmtMoney(v, _a.currency),
                      style: TextStyle(
                        color: int.tryParse(_amount.text) == v ? Colors.white : AppColors.foreground,
                        fontWeight: FontWeight.w600,
                        fontSize: AppFont.sm,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            t.auction.yourMaxHint,
            style: const TextStyle(fontSize: AppFont.xs, color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          Text(
            t.auction.bidsFinal,
            style: const TextStyle(fontSize: AppFont.xs, color: AppColors.muted),
          ),
          if (_result != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _result!,
              style: const TextStyle(color: AppColors.primary, fontSize: AppFont.sm, fontWeight: FontWeight.w700),
            ),
          ],
          if (_err != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _err!,
              style: const TextStyle(color: AppColors.danger, fontSize: AppFont.sm),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppButton(t.auction.placeBid, icon: Icons.gavel, full: true, loading: _busy, onPressed: _amount.text.isEmpty ? null : _submit),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- SIMA gate

/// The identity step in front of bidding: a bid commits real money, so the
/// auction asks for SIMA (Azerbaijan's mobile e-signature). Two steps, since
/// the confirmation happens in the member's SIMA app.
class _SimaGate extends ConsumerStatefulWidget {
  const _SimaGate({this.onVerified});
  final VoidCallback? onVerified;
  @override
  ConsumerState<_SimaGate> createState() => _SimaGateState();
}

class _SimaGateState extends ConsumerState<_SimaGate> {
  ({String reference, String? code})? _challenge;
  String? _err;
  bool _busy = false;

  Future<void> _done() async {
    setState(() {
      _challenge = null;
      _err = null;
    });
    // The gate lives on `user`, so the session catches up first.
    await ref.read(authProvider.notifier).refresh();
    queryClient.invalidate(const ['auction']);
    widget.onVerified?.call();
  }

  Future<void> _start() async {
    setState(() => _busy = true);
    try {
      final c = await SimaApi.start();
      _err = null;
      if (c.verified == true) {
        await _done();
      } else {
        setState(() => _challenge = (reference: c.reference, code: c.code));
      }
    } catch (e) {
      if (mounted) setState(() => _err = e is ApiError ? e.message : context.t.auction.simaFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm() async {
    setState(() => _busy = true);
    try {
      await SimaApi.confirm(_challenge!.reference);
      await _done();
    } catch (e) {
      if (mounted) setState(() => _err = e is ApiError ? e.message : context.t.auction.simaFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        border: Border.all(color: const Color(0xFFF0DCAE)),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Ionicons.shieldCheckmarkOutline, size: 18, color: AppColors.accent),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  t.auction.simaTitle,
                  style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w800, color: AppColors.foreground),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            t.auction.simaWhy,
            style: const TextStyle(fontSize: AppFont.sm, color: AppColors.foreground),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_challenge != null) ...[
            Text(
              t.auction.simaWaiting,
              style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: AppColors.foreground),
            ),
            if (_challenge!.code != null)
              Text(
                t.auction.simaCode(code: _challenge!.code!),
                style: const TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, letterSpacing: 4, color: AppColors.foreground),
              ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(t.auction.simaConfirm, icon: Ionicons.checkmark, full: true, loading: _busy, onPressed: _confirm),
          ] else
            AppButton(t.auction.simaStart, icon: Ionicons.shieldCheckmark, full: true, loading: _busy, onPressed: _start),
          if (_err != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _err!,
              style: const TextStyle(color: AppColors.danger, fontSize: AppFont.sm),
            ),
          ],
        ],
      ),
    );
  }
}
