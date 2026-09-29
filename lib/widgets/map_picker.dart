// The MapLibre map: the RN app's own HTML page (assets/map/map.html, built
// from components/mapShared.ts) inside a WebView. The page posts to
// `window.ReactNativeWebView.postMessage`, which is exactly the API a
// webview_flutter JavaScript channel of that name provides.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../core/env.dart';
import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';

class PointResult {
  const PointResult(this.lat, this.lng);
  final double lat, lng;
}

class PolygonResult {
  const PolygonResult({required this.boundary, required this.centroidLng, required this.centroidLat, required this.areaHectares});

  /// GeoJSON Polygon `{type, coordinates}`.
  final Map<String, dynamic> boundary;
  final double centroidLng, centroidLat;
  final double areaHectares;
}

enum MapMode { point, polygon }

String? _template;

Future<String> _loadTemplate() async => _template ??= await rootBundle.loadString('assets/map/map.html');

class MapPicker extends StatefulWidget {
  const MapPicker({
    super.key,
    required this.mode,
    required this.centerLat,
    required this.centerLng,
    this.zoom,
    this.initialPoint,
    this.initialBoundary,
    this.onPoint,
    this.onPolygon,
    this.readOnly = false,
    this.height = 360,
    this.borderRadius = AppRadius.lg,
  });

  final MapMode mode;
  final double centerLat, centerLng;
  final double? zoom;
  final PointResult? initialPoint;
  final Map<String, dynamic>? initialBoundary;

  /// Point mode: tapped/searched point, or null when cleared.
  final ValueChanged<PointResult?>? onPoint;

  /// Polygon mode: traced boundary, or null when cleared.
  final ValueChanged<PolygonResult?>? onPolygon;
  final bool readOnly;
  final double height;
  final double borderRadius;

  @override
  State<MapPicker> createState() => _MapPickerState();
}

class _MapPickerState extends State<MapPicker> {
  late final WebViewController _web;
  String? _builtFor;

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.borderSoft)
      ..addJavaScriptChannel('ReactNativeWebView', onMessageReceived: (m) => _onMessage(m.message));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLoad();
  }

  @override
  void didUpdateWidget(covariant MapPicker old) {
    super.didUpdateWidget(old);
    _maybeLoad();
  }

  /// Rebuild only on structural changes. Point mode deliberately ignores
  /// initialPoint changes: the page owns its marker and camera, and a rebuild
  /// re-centred on the stale centre and lost a searched pin (RN issue #19).
  String _structureKey(BuildContext context) => jsonEncode([
        widget.mode.name,
        widget.centerLat,
        widget.centerLng,
        widget.zoom,
        widget.readOnly,
        context.locale.name,
        if (widget.mode == MapMode.polygon) widget.initialBoundary,
      ]);

  Future<void> _maybeLoad() async {
    final key = _structureKey(context);
    if (key == _builtFor) return;
    _builtFor = key;
    final t = context.t;
    final cfg = {
      'mode': widget.mode.name,
      'center': [widget.centerLng, widget.centerLat],
      'zoom': widget.zoom ?? (widget.mode == MapMode.polygon ? 15 : 13),
      'readOnly': widget.readOnly,
      'maptilerKey': Env.mapTilerKey.isEmpty ? null : Env.mapTilerKey,
      'initial': widget.mode == MapMode.polygon
          ? widget.initialBoundary
          : (widget.initialPoint == null ? null : {'lat': widget.initialPoint!.lat, 'lng': widget.initialPoint!.lng}),
      'labels': {
        'finish': t.map.finish,
        'clear': t.map.clear,
        'undo': t.map.undo,
        'tapToDraw': t.map.tapToDraw,
        'tapToDrop': t.map.tapToDrop,
        'area': t.common.ha,
        'search': t.map.search,
      },
      'lang': context.locale.name,
      'primary': '#1f6b3a',
    };
    final html = (await _loadTemplate()).replaceFirst('__CFG__', jsonEncode(cfg));
    await _web.loadHtmlString(html, baseUrl: 'https://fermachi.local/');
  }

  void _onMessage(String data) {
    Object? msg;
    try {
      msg = jsonDecode(data);
    } catch (_) {
      return;
    }
    if (msg is! Map) return;
    switch (msg['type']) {
      case 'cleared':
        widget.mode == MapMode.point ? widget.onPoint?.call(null) : widget.onPolygon?.call(null);
      case 'point':
        final lat = msg['lat'], lng = msg['lng'];
        if (widget.mode == MapMode.point && lat is num && lng is num) widget.onPoint?.call(PointResult(lat.toDouble(), lng.toDouble()));
      case 'polygon':
        final c = msg['centroid'];
        if (widget.mode == MapMode.polygon && msg['boundary'] is Map && c is List && c.length == 2) {
          widget.onPolygon?.call(PolygonResult(
            boundary: Map<String, dynamic>.from(msg['boundary'] as Map),
            centroidLng: (c[0] as num).toDouble(),
            centroidLat: (c[1] as num).toDouble(),
            areaHectares: (msg['areaHectares'] as num?)?.toDouble() ?? 0,
          ));
        }
      // 'grab' / 'release' told the RN host to pause its ScrollView; here the
      // eager gesture recognizer below gives the map every touch that starts
      // on it, so they are not needed.
    }
  }

  @override
  Widget build(BuildContext context) => Container(
        height: widget.height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.borderSoft,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: AppColors.border),
        ),
        child: WebViewWidget(
          controller: _web,
          gestureRecognizers: {Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new)},
        ),
      );
}
