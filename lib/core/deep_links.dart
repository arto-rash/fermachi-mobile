// Web links ↔ app screens.
//
// Outgoing: share buttons send the canonical fermachi.com URL, so a link opens
// the website for anyone without the app. Incoming: the same URLs open the
// matching app screen (once the domain association is live, see README).

import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

/// Canonical public site. Shared links always point here, whatever build.
const kSiteUrl = 'https://fermachi.com';

const _hosts = {'fermachi.com', 'www.fermachi.com', 'fermachi.az', 'www.fermachi.az', 'app.fermachi.com'};

/// The app path for a public web URL, or null when it isn't one of ours.
/// Web and app paths differ slightly: /marketplace/:id is /listing/:id,
/// /auctions/sales/:slug is /auctions/sale/:slug, /blog is /news.
String? appPathForWebUri(Uri uri) {
  if (uri.scheme != 'https' && uri.scheme != 'http') return null;
  if (!_hosts.contains(uri.host.toLowerCase())) return null;
  final s = uri.pathSegments.where((p) => p.isNotEmpty).toList();
  bool isId(String v) => int.tryParse(v) != null;
  return switch (s) {
    // MARKET (disabled): ['marketplace', final id] when isId(id) => '/listing/$id',
    // HƏRRAC (disabled): ['auctions', 'sales', final slug] => '/auctions/sale/$slug',
    // HƏRRAC (disabled): ['auctions', final id] when isId(id) => '/auction/$id',
    // HƏRRAC (disabled): ['auctions', ...] => '/auctions',
    ['blog', final slug] => '/news/$slug',
    ['blog'] => '/news',
    // MARKET (disabled): ['bazar'] => '/bazar?type=…'. Market links open Əsas.
    ['tractor', 'new'] => '/tractor/new',
    ['bookings', final id] when isId(id) => '/booking/$id',
    _ => '/',
  };
}

/// Opens the share sheet with a title and the public URL of [webPath].
Future<void> shareLink(BuildContext context, {required String title, required String webPath}) {
  final box = context.findRenderObject() as RenderBox?;
  return SharePlus.instance.share(ShareParams(
    text: '$title\n$kSiteUrl$webPath',
    subject: title,
    // iPad anchors the sheet to the button.
    sharePositionOrigin: box != null && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null,
  ));
}

/// Incoming links. A link that arrives before sign-in (or while booting) is
/// held and opened once the session is ready.
class DeepLinks {
  DeepLinks._();
  static final instance = DeepLinks._();

  final _links = AppLinks();
  StreamSubscription<Uri>? _sub;
  String? _pending;
  void Function(String path)? _open;

  /// [open] navigates; call [setReady] when a signed-in session can take it.
  void start(void Function(String path) open) {
    _open = open;
    _sub ??= _links.uriLinkStream.listen(_handle, onError: (_) {});
  }

  bool _ready = false;
  void setReady(bool ready) {
    _ready = ready;
    final p = _pending;
    if (ready && p != null) {
      _pending = null;
      // Let the router settle on Home first, then open on top of it.
      Future.delayed(const Duration(milliseconds: 400), () => _open?.call(p));
    }
  }

  void _handle(Uri uri) {
    final path = appPathForWebUri(uri);
    if (path != null) openPath(path);
  }

  /// Opens an app path now, or once a signed-in session is ready.
  void openPath(String path) {
    if (_ready) {
      _open?.call(path);
    } else {
      _pending = path;
    }
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}
