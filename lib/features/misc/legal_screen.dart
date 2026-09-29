import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../data/api.dart';
import '../../widgets/ui.dart';

/// Terms / Privacy: the admin-editable HTML for the current locale.
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fallback = slug == 'privacy' ? t.legal.privacy : t.legal.terms;
    return QueryBuilder<List<LegalDoc>>(
      queryKey: ['legal', slug],
      fetch: () => LegalApi.get(slug),
      builder: (context, q) {
        if (q.loading) return Scaffold(appBar: AppBar(title: Text(fallback)), body: const LoadingView());
        final docs = q.data ?? const <LegalDoc>[];
        if (docs.isEmpty) {
          return Scaffold(appBar: AppBar(title: Text(fallback)), body: ErrorView(message: q.error != null ? q.errorMessage : t.common.error, onRetry: q.refetch));
        }
        final loc = context.locale.name;
        final doc = docs.where((d) => d.locale == loc).firstOrNull ?? docs.where((d) => d.locale == 'az').firstOrNull ?? docs.first;
        final html = '''<!DOCTYPE html><html><head>
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1" />
<style>
  body { font-family: -apple-system, Roboto, system-ui, sans-serif; color: #14211b; padding: 18px 16px 48px; line-height: 1.55; font-size: 16px; -webkit-text-size-adjust: 100%; }
  h1 { font-size: 22px; margin: 0 0 14px; } h2 { font-size: 17px; margin: 22px 0 8px; }
  p { margin: 0 0 12px; } a { color: #1f6b3a; } ul, ol { padding-left: 20px; }
</style></head><body><h1>${doc.title}</h1>${doc.body}</body></html>''';
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(title: Text(doc.title.isNotEmpty ? doc.title : fallback)),
          body: WebViewWidget(controller: WebViewController()..loadHtmlString(html)),
        );
      },
    );
  }
}
