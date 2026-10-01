// Agrarian news, served by the web app (/api/news) from the same feed as its
// /blog pages. Azerbaijani only, like the sources. Public: no token.

import 'package:dio/dio.dart';

import '../core/env.dart';
import 'json.dart';

class NewsItem {
  const NewsItem({
    required this.slug,
    required this.title,
    required this.excerpt,
    required this.iso,
    required this.source,
    required this.sourceUrl,
    this.image,
    this.body = const [],
  });

  final String slug, title, excerpt, iso, source, sourceUrl;
  final String? image;
  final List<String> body;

  factory NewsItem.fromJson(Map<String, dynamic> j) => NewsItem(
        slug: J.str(j['slug']),
        title: J.str(j['title']),
        excerpt: J.str(j['excerpt']),
        iso: J.str(j['iso']),
        source: J.str(j['source']),
        sourceUrl: J.str(j['source_url']),
        image: j['image'] == null || J.str(j['image']).isEmpty ? null : J.str(j['image']),
        body: J.list(j['body'], (x) => J.str(x)),
      );
}

abstract final class NewsApi {
  static final _http = Dio(BaseOptions(
    baseUrl: Env.webBase,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Accept': 'application/json'},
  ));

  /// Every item, newest first.
  static Future<List<NewsItem>> list() async {
    final res = await _http.get<Map<String, dynamic>>('/api/news');
    return J.list(res.data?['data'], (x) => NewsItem.fromJson(J.map(x)));
  }
}

// Words that say nothing about the topic (and the ministry's boilerplate).
// Same list and rules as the web (web/lib/news-feed.ts relatedNews).
const _stop = {
  'və', 'ilə', 'üçün', 'olan', 'olub', 'edib', 'edir', 'edilib', 'bu', 'da', 'də', 'ki', 'ən', 'çox', 'daha',
  'sonra', 'kimi', 'görə', 'qədər', 'həm', 'artıq', 'nazir', 'nazirlik', 'nazirliyi', 'kənd', 'təsərrüfatı',
  'təsərrüfat', 'azərbaycan', 'respublikası', 'respublika', 'il', 'ilin', 'tarixində', 'keçirilib', 'keçirildi',
  'barədə', 'haqqında', 'ərzində', 'üzrə',
};

/// Rough stems: Azerbaijani adds suffixes, so the first five letters match
/// "sığorta" with "sığortalanması" and "fermer" with "fermerlər".
Set<String> _stems(String text) {
  final lower = text.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
  return {
    for (final w in lower.split(RegExp(r'[^\p{L}]+', unicode: true)))
      if (w.length >= 4 && !_stop.contains(w)) w.substring(0, w.length < 5 ? w.length : 5),
  };
}

/// The stories to show under an article: up to [n] on the same topic (shared
/// stems in title and excerpt, the title counting double), then the stories
/// published just before and after it. Never just "the newest few", which
/// made every article show the same three.
List<NewsItem> relatedNews(NewsItem item, List<NewsItem> all, {int n = 3}) {
  final title = _stems(item.title), body = _stems(item.excerpt);
  final at = DateTime.tryParse(item.iso);
  int gap(NewsItem o) => at == null ? 0 : (DateTime.tryParse(o.iso)?.difference(at).inHours.abs() ?? 1 << 30);
  final scored = [
    for (final o in all)
      if (o.slug != item.slug)
        (
          o: o,
          score: () {
            final ot = _stems(o.title), ob = _stems(o.excerpt);
            var s = 0.0;
            for (final w in title) {
              s += (ot.contains(w) ? 2 : 0) + (ob.contains(w) ? 1 : 0);
            }
            for (final w in body) {
              s += (ot.contains(w) ? 1 : 0) + (ob.contains(w) ? 0.5 : 0);
            }
            return s;
          }(),
        ),
  ];
  final picked = (scored.where((s) => s.score >= 2).toList()
        ..sort((a, b) => b.score != a.score ? b.score.compareTo(a.score) : gap(a.o).compareTo(gap(b.o))))
      .take(n)
      .map((s) => s.o)
      .toList();

  // Fill with the stories nearest in time, alternating before and after.
  final i = all.indexWhere((o) => o.slug == item.slug);
  for (var d = 1; picked.length < n && (i - d >= 0 || i + d < all.length); d++) {
    for (final j in [i + d, i - d]) {
      if (j < 0 || j >= all.length || picked.length >= n) continue;
      final o = all[j];
      if (o.slug != item.slug && !picked.contains(o)) picked.add(o);
    }
  }
  return picked;
}
