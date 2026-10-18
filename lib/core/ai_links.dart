// FermachiAI in-app links. The assistant emits Markdown links whose URL is a
// `fermachi:` token (e.g. `fermachi:tractor/new`, `fermachi:orders`);
// this maps each to an app route. Anything else is an external link (null).

String? resolveAiLink(String? url) {
  if (url == null) return null;
  final m = RegExp(r'^fermachi:/{0,2}(.+)$', caseSensitive: false).firstMatch(url.trim());
  if (m == null) return null;
  final parts = m.group(1)!.split('?');
  final segs = parts.first.split('/').where((s) => s.isNotEmpty).toList();
  if (segs.isEmpty) return null;
  // MARKET (disabled): restore the market tokens with the marketplace:
  //   discover/bazar → '/bazar?type=…', listing/N → '/listing/N',
  //   requests → '/requests', sell → '/listings/new'.
  // Older answers may still carry them; they open Əsas instead.
  return switch (segs.first) {
    'tractor' => '/tractor/new',
    'orders' || 'jobs' => '/bookings',
    'farms' => '/farms',
    'equipment' => '/equipment',
    'weather' => '/weather',
    'support' => '/support',
    'ai' => '/ai',
    'discover' || 'bazar' || 'listing' || 'requests' || 'sell' => '/',
    _ => null,
  };
}
