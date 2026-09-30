// Agrarian news ("Aqrar xəbərlər"): a list and an article page, mirroring the
// web /blog section. Each item is a lead summary; the full story stays with
// the publisher, one tap away.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/news.dart';
import '../../widgets/cards.dart' show Bouncy;
import '../../widgets/share_button.dart';
import '../../widgets/ui.dart';
import '../../app/routes.dart';

/// Shared query: the list screen, the article and the Home card all read it.
Widget newsQuery({required Widget Function(BuildContext, QueryState<List<NewsItem>>) builder}) =>
    QueryBuilder<List<NewsItem>>(
      queryKey: Qk.news,
      fetch: NewsApi.list,
      staleTime: const Duration(minutes: 30),
      builder: builder,
    );

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.news.title)),
      body: newsQuery(builder: (context, q) {
        if (q.loading) return const LoadingView();
        if (q.error != null) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
        final items = q.data ?? const <NewsItem>[];
        if (items.isEmpty) {
          return EmptyState(icon: Ionicons.newspaperOutline, title: t.news.empty);
        }
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: q.refetch,
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, i) => i == 0 ? _LeadCard(item: items[0]) : _NewsRow(item: items[i]),
          ),
        );
      }),
    );
  }
}

class NewsArticleScreen extends StatelessWidget {
  const NewsArticleScreen({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.news.title),
        actions: [ShareButton(title: t.news.title, webPath: '/blog/$slug')],
      ),
      body: newsQuery(builder: (context, q) {
        if (q.loading) return const LoadingView();
        if (q.error != null) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
        final items = q.data ?? const <NewsItem>[];
        final item = items.where((n) => n.slug == slug).firstOrNull;
        if (item == null) {
          return EmptyState(icon: Ionicons.newspaperOutline, title: t.news.notFound);
        }
        final others = items.where((n) => n.slug != slug).take(3).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
          children: [
            if (item.image != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xl),
                child: AspectRatio(aspectRatio: 16 / 10, child: _Photo(url: item.image!)),
              ),
            const SizedBox(height: AppSpacing.md),
            _Meta(item: item),
            const SizedBox(height: AppSpacing.sm),
            Text(item.title, style: const TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: AppColors.foreground, height: 1.25)),
            const SizedBox(height: AppSpacing.md),
            for (final p in item.body.isEmpty ? [item.excerpt] : item.body) ...[
              Text(p, style: const TextStyle(fontSize: AppFont.base, color: AppColors.foreground, height: 1.55)),
              const SizedBox(height: AppSpacing.md),
            ],
            AppButton(
              '${t.news.source}: ${item.source}',
              icon: Ionicons.openOutline,
              variant: ButtonVariant.outline,
              full: true,
              onPressed: () => launchUrl(Uri.parse(item.sourceUrl), mode: LaunchMode.externalApplication),
            ),
            if (others.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(t.news.more),
              for (final o in others) ...[
                _NewsRow(item: o, replace: true),
                const SizedBox(height: AppSpacing.md),
              ],
            ],
          ],
        );
      }),
    );
  }
}

/// The newest story, big.
class _LeadCard extends StatelessWidget {
  const _LeadCard({required this.item});
  final NewsItem item;

  @override
  Widget build(BuildContext context) => Bouncy(
        onPressed: () => context.push(Routes.newsArticle(item.slug)),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.card,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadow.card,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (item.image != null) AspectRatio(aspectRatio: 16 / 9, child: _Photo(url: item.image!)),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _Meta(item: item),
                const SizedBox(height: 6),
                Text(item.title, style: const TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: AppColors.foreground, height: 1.3)),
                const SizedBox(height: 6),
                Text(item.excerpt, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: AppFont.sm, color: AppColors.muted, height: 1.45)),
              ]),
            ),
          ]),
        ),
      );
}

/// Thumbnail left, text right.
class _NewsRow extends StatelessWidget {
  const _NewsRow({required this.item, this.replace = false});
  final NewsItem item;

  /// From an article, open the next one in its place (no deep stack).
  final bool replace;

  @override
  Widget build(BuildContext context) => Bouncy(
        onPressed: () => replace ? context.pushReplacement(Routes.newsArticle(item.slug)) : context.push(Routes.newsArticle(item.slug)),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.card,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox(
                width: 96,
                height: 72,
                child: item.image != null ? _Photo(url: item.image!) : const ColoredBox(color: AppColors.primarySoft),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _Meta(item: item),
                const SizedBox(height: 4),
                Text(item.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: AppColors.foreground, height: 1.3)),
              ]),
            ),
          ]),
        ),
      );
}

/// "KT Nazirliyi · 30 sen 2026" in the reader's language.
class _Meta extends StatelessWidget {
  const _Meta({required this.item});
  final NewsItem item;

  @override
  Widget build(BuildContext context) => Text(
        '${item.source} · ${fmtDate(item.iso)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w600, color: AppColors.primary),
      );
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) => CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        placeholder: (_, _) => const ColoredBox(color: AppColors.borderSoft),
        errorWidget: (_, _, _) => const ColoredBox(color: AppColors.primarySoft, child: Center(child: Icon(Ionicons.newspaperOutline, color: AppColors.primary))),
      );
}
