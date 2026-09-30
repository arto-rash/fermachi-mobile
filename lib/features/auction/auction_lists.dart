// Hərrac lists: the catalogue, my auctions, and one sale.
// Filters ride in the scroll header so the screen scrolls as one, and loading,
// error and empty land below them so the filters never vanish.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/catalog.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/category_sheet.dart';
import '../../widgets/share_button.dart';
import '../../widgets/chips.dart';
import '../../widgets/ui.dart';
import 'auction_widgets.dart';
import '../../app/routes.dart';
import '../../app/layout.dart';

/// Header + 2-column lot grid with pull-to-refresh and infinite scroll.
class AuctionGrid extends StatelessWidget {
  const AuctionGrid({super.key, required this.q, required this.header, required this.empty, this.onRefresh});
  final InfiniteState<Auction> q;
  final Widget header;
  final Widget empty;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final Widget body;
    if (q.loading && q.items.isEmpty) {
      body = const SliverToBoxAdapter(child: SizedBox(height: 240, child: LoadingView()));
    } else if (q.error != null && q.items.isEmpty) {
      body = SliverToBoxAdapter(
        child: SizedBox(
          height: 300,
          child: ErrorView(message: q.errorMessage, onRetry: q.refetch),
        ),
      );
    } else if (q.items.isEmpty) {
      body = SliverToBoxAdapter(child: empty);
    } else {
      body = SliverLayoutBuilder(
        // Two columns on a phone; as many ~240px cards as fit on a tablet.
        builder: (context, box) => SliverGrid(
          gridDelegate: cardGrid(box.crossAxisExtent, spacing: AppSpacing.md, extentFor: (double w) => auctionCardExtent(w, MediaQuery.textScalerOf(context))),
          delegate: SliverChildBuilderDelegate((context, i) {
            final a = q.items[i];
            return AuctionCard(auction: a, onPressed: () => context.push(Routes.auction(a.id)));
          }, childCount: q.items.length),
        ),
      );
    }
    return RefreshIndicator(
      color: context.c.primary,
      onRefresh: onRefresh ?? q.refetch,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) q.loadMore();
          return false;
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
              sliver: SliverToBoxAdapter(child: header),
            ),
            SliverPadding(padding: const EdgeInsets.all(AppSpacing.lg), sliver: body),
            SliverToBoxAdapter(child: InfiniteFooter(loading: q.loadingMore)),
          ],
        ),
      ),
    );
  }
}

Widget _chipRow(List<Widget> chips) => SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: Row(
    children: [
      for (final c in chips) ...[c, const SizedBox(width: AppSpacing.sm)],
    ],
  ),
);

// ---------------------------------------------------------------- Catalogue

const _shelves = ['live', 'scheduled', 'ended'];
const _sorts = ['ending_soon', 'newest', 'price_asc', 'price_desc'];

class AuctionsScreen extends StatefulWidget {
  const AuctionsScreen({super.key});
  @override
  State<AuctionsScreen> createState() => _AuctionsScreenState();
}

class _AuctionsScreenState extends State<AuctionsScreen> {
  String _shelf = 'live', _sort = 'ending_soon';
  final _search = TextEditingController();
  String _q = '';
  int? _categoryId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final shelfLabels = {'live': t.auction.tabLive, 'scheduled': t.auction.tabScheduled, 'ended': t.auction.tabEnded};
    final sortLabels = {
      'ending_soon': t.auction.sortEnding,
      'newest': t.auction.sortNewest,
      'price_asc': t.auction.sortPriceAsc,
      'price_desc': t.auction.sortPriceDesc,
    };
    final params = <String, Object?>{
      'status': _shelf,
      'sort': _sort,
      'q': _q.trim().isEmpty ? null : _q.trim(),
      // Includes subcategories on the server.
      'category_id': _categoryId,
      'per_page': 20,
    };
    const salesParams = <String, Object?>{'status': 'open', 'per_page': 5};

    return Scaffold(
      appBar: AppBar(title: Text(t.auction.title)),
      body: InfiniteQueryBuilder<Auction>(
        queryKey: [...Qk.auctions(params), 'feed'],
        fetchPage: (page) => AuctionApi.list({...params, 'page': page}),
        // Live lots refetch on a slow timer so prices don't go stale.
        refetchInterval: _shelf == 'live' ? const Duration(seconds: 30) : null,
        builder: (context, q) => AuctionGrid(
          q: q,
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The dated sales lead: "when is the auction" is the first question.
              QueryBuilder<ApiPage<AuctionEvent>>(
                queryKey: Qk.auctionEvents(salesParams),
                fetch: () => AuctionEventApi.list(salesParams),
                staleTime: const Duration(minutes: 1),
                builder: (context, sales) => Column(
                  children: [
                    for (final s in sales.data?.data ?? const <AuctionEvent>[]) ...[_SaleCard(sale: s), const SizedBox(height: AppSpacing.md)],
                  ],
                ),
              ),
              AppField(placeholder: t.auction.searchPlaceholder, controller: _search, onChanged: (v) => setState(() => _q = v)),
              const SizedBox(height: AppSpacing.md),
              _chipRow([for (final s in _shelves) Pill(shelfLabels[s]!, active: _shelf == s, onPressed: () => setState(() => _shelf = s))]),
              const SizedBox(height: AppSpacing.md),
              _chipRow([
                // Lots are goods: the category filter offers the goods tree.
                QueryBuilder<List<Category>>(
                  queryKey: Qk.categories('goods'),
                  fetch: () => CatalogApi.categories('goods'),
                  staleTime: const Duration(minutes: 10),
                  builder: (context, cq) {
                    final cats = cq.data ?? const <Category>[];
                    final picked = flattenCategories(cats).where((e) => e.node.id == _categoryId).firstOrNull?.node;
                    return Pill(
                      picked != null ? categoryName(picked.name, picked.slug) : t.newListing.category,
                      small: true,
                      active: picked != null,
                      icon: Ionicons.optionsOutline,
                      onPressed: cats.isEmpty
                          ? null
                          : () async {
                              final r = await showCategorySheet(context, categories: cats, selectedId: _categoryId);
                              if (r != null && mounted) setState(() => _categoryId = r.id);
                            },
                    );
                  },
                ),
                for (final s in _sorts) Pill(sortLabels[s]!, small: true, active: _sort == s, onPressed: () => setState(() => _sort = s)),
              ]),
            ],
          ),
          empty: SizedBox(
            height: 360,
            child: EmptyState(icon: Icons.gavel_outlined, title: t.auction.nothingFound, message: t.auction.tryDifferent),
          ),
        ),
      ),
    );
  }
}

class _SaleCard extends StatelessWidget {
  const _SaleCard({required this.sale});
  final AuctionEvent sale;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final s = sale;
    return Bouncy(
      onPressed: () => context.push(Routes.sale(s.slug)),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.gavel, size: 16, color: context.c.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    azUpper(s.status == 'live' ? t.auction.saleOpen : t.auction.upcomingSale),
                    style: TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: context.c.primary),
                  ),
                ),
                Icon(Ionicons.chevronForward, size: 18, color: context.c.mutedSoft),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              s.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w800, color: context.c.foreground),
            ),
            if (s.location != null && s.location!.isNotEmpty) ...[const SizedBox(height: 4), MutedText(s.location!)],
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.status == 'scheduled' ? t.auction.saleStartsIn : t.auction.saleEndsIn,
                        style: TextStyle(fontSize: AppFont.xs, color: context.c.muted),
                      ),
                      Countdown(
                        to: s.status == 'scheduled' ? s.startsAt : s.endsAt,
                        serverNow: s.serverTime,
                        style: TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: context.c.foreground),
                      ),
                    ],
                  ),
                ),
                if (s.lotCount != null)
                  Text(
                    t.auction.saleLots(n: s.lotCount!),
                    style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: context.c.primary),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Mine

class MyAuctionsScreen extends StatefulWidget {
  const MyAuctionsScreen({super.key});
  @override
  State<MyAuctionsScreen> createState() => _MyAuctionsScreenState();
}

class _MyAuctionsScreenState extends State<MyAuctionsScreen> {
  String _role = 'selling';

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final roles = {'selling': t.auction.mineSelling, 'bidding': t.auction.mineBidding, 'watching': t.auction.mineWatching};
    return Scaffold(
      appBar: AppBar(title: Text(t.auction.mine)),
      body: InfiniteQueryBuilder<Auction>(
        queryKey: [...Qk.myAuctions(_role), 'feed'],
        fetchPage: (page) => AuctionApi.mine(_role, page),
        builder: (context, q) => AuctionGrid(
          q: q,
          header: _chipRow([for (final r in roles.entries) Pill(r.value, active: _role == r.key, onPressed: () => setState(() => _role = r.key))]),
          empty: SizedBox(
            height: 320,
            child: EmptyState(
              icon: Icons.gavel_outlined,
              title: t.auction.mineEmpty,
              action: _role == 'selling'
                  ? TextLink(t.auction.sellByAuction, onPressed: () => context.push(Routes.newListing(mode: 'auction')))
                  : TextLink(t.auction.browse, onPressed: () => context.push(Routes.auctions)),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- One sale

class SaleScreen extends StatelessWidget {
  const SaleScreen({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return QueryBuilder<AuctionEvent>(
      queryKey: Qk.auctionEvent(slug),
      fetch: () => AuctionEventApi.get(slug),
      refetchInterval: const Duration(minutes: 1),
      builder: (context, sale) {
        final e = sale.data;
        return Scaffold(
          appBar: AppBar(
            title: Text(e?.title ?? t.auction.saleTitle, overflow: TextOverflow.ellipsis),
            actions: [if (e != null) ShareButton(title: e.title, webPath: '/auctions/sales/${e.slug}')],
          ),
          body: e == null
              ? (sale.loading ? const LoadingView() : ErrorView(message: sale.error != null ? sale.errorMessage : t.common.notFound, onRetry: sale.refetch))
              : InfiniteQueryBuilder<Auction>(
                  queryKey: [...Qk.auctionEventLots(slug, const {}), 'feed'],
                  fetchPage: (page) => AuctionEventApi.lots(slug, page: page),
                  builder: (context, lots) => AuctionGrid(
                    q: lots,
                    onRefresh: () async {
                      await Future.wait([sale.refetch(), lots.refetch()]);
                    },
                    header: _saleHeader(context, e),
                    empty: SizedBox(
                      height: 240,
                      child: EmptyState(icon: Icons.gavel_outlined, title: t.auction.nothingFound),
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _saleHeader(BuildContext context, AuctionEvent e) {
    final t = context.t;
    final open = e.status == 'scheduled' || e.status == 'live';
    final counting = e.status == 'scheduled' ? e.startsAt : e.endsAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The countdown is the point of the screen.
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.gavel, size: 18, color: context.c.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      open ? (e.status == 'live' ? t.auction.saleOpen : t.auction.upcomingSale) : t.auction.saleClosed,
                      style: TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w800, color: context.c.foreground),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (open) ...[
                MutedText(e.status == 'scheduled' ? t.auction.saleStartsIn : t.auction.saleEndsIn),
                Countdown(
                  to: counting,
                  serverNow: e.serverTime,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: context.c.foreground),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              MutedText(fmtDateTime(counting)),
              if (e.location != null && e.location!.isNotEmpty) MutedText(e.location!),
              if (e.lotCount != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  t.auction.saleLots(n: e.lotCount!),
                  style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: context.c.primary),
                ),
              ],
            ],
          ),
        ),
        if (e.description != null && e.description!.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BodyText(e.description!, style: TextStyle(color: context.c.muted)),
                if (e.inspectionNote != null && e.inspectionNote!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  SectionHeader(t.auction.saleInspection),
                  BodyText(e.inspectionNote!, style: TextStyle(color: context.c.muted)),
                ],
                const SizedBox(height: AppSpacing.sm),
                MutedText(t.auction.closesInOrder),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        SectionHeader(t.auction.saleCatalogue),
      ],
    );
  }
}
