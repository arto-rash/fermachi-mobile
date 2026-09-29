// FermachiAI in-app links. The assistant emits Markdown links whose URL is a
// `fermachi:` token (e.g. `fermachi:listing/42`, `fermachi:discover?type=rental`);
// this maps each to an app route. Anything else is an external link (null).

String? resolveAiLink(String? url) {
  if (url == null) return null;
  final m = RegExp(r'^fermachi:/{0,2}(.+)$', caseSensitive: false).firstMatch(url.trim());
  if (m == null) return null;
  final parts = m.group(1)!.split('?');
  final segs = parts.first.split('/').where((s) => s.isNotEmpty).toList();
  if (segs.isEmpty) return null;
  final type = parts.length > 1 ? Uri.splitQueryString(parts[1])['type'] : null;
  return switch (segs.first) {
    'discover' => type != null && type.isNotEmpty ? '/discover?type=${Uri.encodeQueryComponent(type)}' : '/discover',
    'listing' => segs.length > 1 ? '/listing/${segs[1]}' : null,
    'orders' => '/bookings',
    'requests' => '/requests',
    'farms' => '/farms',
    'equipment' => '/equipment',
    'sell' => '/listings/new',
    'support' => '/support',
    'ai' => '/ai',
    _ => null,
  };
}
