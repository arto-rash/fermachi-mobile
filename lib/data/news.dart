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
