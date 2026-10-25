// The map: a native flutter_map view (no WebView, no CDN script). Point mode
// drops a pin; polygon mode traces a field boundary with undo / clear /
// finish and shows its area. MapTiler hybrid tiles when a key is configured,
// OpenStreetMap otherwise. Place search via MapTiler or Nominatim.

import 'dart:async';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:ionicons/ionicons.dart';
import 'package:latlong2/latlong.dart';

import '../core/env.dart';
import '../core/geo.dart';
import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import 'dialogs.dart';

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

/// Spherical polygon area (the same formula the web map used), in hectares.
double polygonAreaHa(List<LatLng> ring) {
  if (ring.length < 3) return 0;
  const r = 6378137.0;
  var sum = 0.0;
  for (var i = 0; i < ring.length; i++) {
    final p1 = ring[i], p2 = ring[(i + 1) % ring.length];
    final lng1 = p1.longitude * math.pi / 180, lat1 = p1.latitude * math.pi / 180;
    final lng2 = p2.longitude * math.pi / 180, lat2 = p2.latitude * math.pi / 180;
    sum += (lng2 - lng1) * (2 + math.sin(lat1) + math.sin(lat2));
  }
  return (sum * r * r / 2).abs() / 10000;
}

/// The vertices of a GeoJSON Polygon's outer ring, without the closing repeat.
List<LatLng> ringOf(Map<String, dynamic>? geo) {
  final coords = geo?['coordinates'];
  if (geo?['type'] != 'Polygon' || coords is! List || coords.isEmpty || coords.first is! List) return [];
  final ring = [
    for (final p in coords.first as List)
      if (p is List && p.length >= 2) LatLng((p[1] as num).toDouble(), (p[0] as num).toDouble()),
  ];
  if (ring.length > 1 && ring.first == ring.last) ring.removeLast();
  return ring;
}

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
    this.showArea = true,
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

  /// The drawn area pill. Off where the screen already states the hectares.
  final bool showArea;
  final double height;
  final double borderRadius;

  @override
  State<MapPicker> createState() => _MapPickerState();
}

class _MapPickerState extends State<MapPicker> {
  final _map = MapController();
  late LatLng? _point = widget.initialPoint == null ? null : LatLng(widget.initialPoint!.lat, widget.initialPoint!.lng);
  late List<LatLng> _pts = ringOf(widget.initialBoundary);

  bool get _editable => !widget.readOnly;

  void _tap(LatLng at) {
    if (!_editable) return;
    if (widget.mode == MapMode.point) {
      setState(() => _point = at);
      widget.onPoint?.call(PointResult(at.latitude, at.longitude));
    } else {
      setState(() => _pts = [..._pts, at]);
    }
  }

  void _emitPolygon() {
    if (_pts.length < 3) {
      widget.onPolygon?.call(null);
      return;
    }
    final ring = [for (final p in _pts) [p.longitude, p.latitude], [_pts.first.longitude, _pts.first.latitude]];
    final lat = _pts.map((p) => p.latitude).reduce((a, b) => a + b) / _pts.length;
    final lng = _pts.map((p) => p.longitude).reduce((a, b) => a + b) / _pts.length;
    widget.onPolygon?.call(PolygonResult(
      boundary: {'type': 'Polygon', 'coordinates': [ring]},
      centroidLng: lng,
      centroidLat: lat,
      areaHectares: polygonAreaHa(_pts),
    ));
  }

  void _zoomBy(double d) {
    final c = _map.camera;
    _map.move(c.center, (c.zoom + d).clamp(3, 19));
  }

  void _flyTo(LatLng at) {
    _map.move(at, 14);
    if (widget.mode == MapMode.point) _tap(at);
  }

  bool _locating = false;

  /// "Yerimi təyin et": the device's position, pinned in point mode.
  Future<void> _locate() async {
    setState(() => _locating = true);
    final here = await getCurrentLocation();
    if (!mounted) return;
    setState(() => _locating = false);
    if (!here.fromDevice) {
      showToast(context, context.t.discover.locationUnavailable);
      return;
    }
    _flyTo(LatLng(here.lat, here.lng));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cs = context.cs;
    final key = Env.mapTilerKey;
    final fit = widget.mode == MapMode.polygon && _pts.length >= 2
        ? CameraFit.coordinates(coordinates: _pts, padding: const EdgeInsets.all(40), maxZoom: 17)
        : null;
    final ha = polygonAreaHa(_pts);

    return Container(
      height: widget.height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.c.borderSoft,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(color: context.c.border),
      ),
      child: Stack(children: [
        _MapGestures(
          controller: _map,
          onTap: _tap,
          child: FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _point ?? LatLng(widget.centerLat, widget.centerLng),
              initialZoom: widget.zoom ?? (widget.mode == MapMode.polygon ? 15 : 13),
              initialCameraFit: fit,
              minZoom: 3,
              maxZoom: 19,
              // Gestures are handled by _MapGestures (see why there).
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
            ),
            children: [
              TileLayer(
                urlTemplate: key.isNotEmpty
                    ? 'https://api.maptiler.com/maps/hybrid/256/{z}/{x}/{y}.jpg?key=$key'
                    : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.fermachi.mobile',
              ),
              if (widget.mode == MapMode.polygon && _pts.length >= 3)
                PolygonLayer(polygons: [
                  Polygon(points: _pts, color: cs.primary.withValues(alpha: 0.25), borderColor: cs.primary, borderStrokeWidth: 3),
                ]),
              if (widget.mode == MapMode.polygon && _pts.length == 2)
                PolylineLayer(polylines: [Polyline(points: _pts, color: cs.primary, strokeWidth: 3)]),
              if (widget.mode == MapMode.polygon && _editable)
                CircleLayer(circles: [
                  for (final p in _pts)
                    CircleMarker(point: p, radius: 6, color: Colors.white, borderColor: cs.primary, borderStrokeWidth: 3),
                ]),
              if (widget.mode == MapMode.point && _point != null)
                MarkerLayer(markers: [
                  Marker(
                    point: _point!,
                    width: 40,
                    height: 40,
                    alignment: Alignment.topCenter,
                    child: Icon(Ionicons.location, size: 40, color: cs.primary),
                  ),
                ]),
              // Tile credit, as the providers require.
              Align(
                alignment: Alignment.bottomLeft,
                child: Container(
                  margin: const EdgeInsets.all(2),
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  color: Colors.white.withValues(alpha: 0.75),
                  child: Text(key.isNotEmpty ? '© MapTiler © OpenStreetMap' : '© OpenStreetMap',
                      style: TextStyle(fontSize: 10, color: context.c.foreground)),
                ),
              ),
            ],
          ),
        ),
        if (_editable)
          Positioned(top: 12, left: 12, right: 60, child: _PlaceSearch(onPick: _flyTo)),
        // Zoom buttons (pinch works too).
        Positioned(
          top: 12,
          right: 12,
          child: Column(children: [
            _MapButton(icon: Ionicons.add, label: t.map.zoomIn, onPressed: () => _zoomBy(1)),
            const SizedBox(height: 6),
            _MapButton(icon: Ionicons.remove, label: t.map.zoomOut, onPressed: () => _zoomBy(-1)),
            if (_editable) ...[
              const SizedBox(height: 6),
              _MapButton(
                icon: Ionicons.navigate,
                label: t.newListing.cityUseMine,
                onPressed: _locating ? null : _locate,
              ),
            ],
          ]),
        ),
        if (_editable)
          Positioned(
            top: 64,
            left: 12,
            right: 60,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: const Color(0xC70F1A14), borderRadius: BorderRadius.circular(10)),
                child: Text(
                  widget.mode == MapMode.point ? t.map.tapToDrop : t.map.tapToDraw,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: AppFont.sm),
                ),
              ),
            ),
          ),
        if (widget.mode == MapMode.polygon && _pts.length >= 3 && widget.showArea)
          Positioned(
            right: 12,
            bottom: _editable ? 64 : 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(AppRadius.pill)),
              child: Text('${ha.toStringAsFixed(2)} ${t.common.ha}',
                  style: TextStyle(color: cs.onPrimary, fontSize: AppFont.sm, fontWeight: FontWeight.w700)),
            ),
          ),
        if (widget.mode == MapMode.polygon && _editable)
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Row(children: [
              Expanded(
                child: _BarButton(t.map.undo, onPressed: () {
                  if (_pts.isEmpty) return;
                  setState(() => _pts = [..._pts]..removeLast());
                  _emitPolygon();
                }),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _BarButton(t.map.clear, onPressed: () {
                  setState(() => _pts = []);
                  widget.onPolygon?.call(null);
                }),
              ),
              const SizedBox(width: 8),
              Expanded(child: _BarButton(t.map.finish, primary: true, onPressed: _emitPolygon)),
            ]),
          ),
      ]),
    );
  }
}

/// One recognizer for the whole map: it claims a touch as soon as it starts
/// on the map, so a scrolling page around it never steals the drag (the map
/// sits inside scrollable forms). It pans, pinch-zooms around the fingers and
/// reports taps.
class _MapGestures extends StatefulWidget {
  const _MapGestures({required this.controller, required this.onTap, required this.child});
  final MapController controller;
  final ValueChanged<LatLng> onTap;
  final Widget child;

  @override
  State<_MapGestures> createState() => _MapGesturesState();
}

class _MapGesturesState extends State<_MapGestures> {
  LatLng? _anchor;
  double _startZoom = 0;
  Offset _startFocal = Offset.zero;
  Duration? _startAt;
  bool _moved = false;
  int _pointers = 0;

  MapCamera get _cam => widget.controller.camera;

  void _start(ScaleStartDetails d) {
    _anchor = _cam.screenOffsetToLatLng(d.localFocalPoint);
    _startZoom = _cam.zoom;
    _startFocal = d.localFocalPoint;
    _startAt = d.sourceTimeStamp;
    _moved = false;
    _pointers = d.pointerCount;
  }

  void _update(ScaleUpdateDetails d) {
    _pointers = math.max(_pointers, d.pointerCount);
    if (!_moved && (d.localFocalPoint - _startFocal).distance < 6 && (d.scale - 1).abs() < 0.02) return;
    _moved = true;
    final anchor = _anchor;
    if (anchor == null) return;
    final zoom = (_startZoom + math.log(d.scale) / math.ln2).clamp(3.0, 19.0);
    widget.controller.move(_cam.center, zoom);
    // Keep the point under the fingers under the fingers.
    final drift = _cam.latLngToScreenOffset(anchor) - d.localFocalPoint;
    final centre = _cam.screenOffsetToLatLng(_cam.size.center(Offset.zero) + drift);
    widget.controller.move(centre, zoom);
  }

  void _end(ScaleEndDetails d) {
    if (!_moved && _pointers == 1) {
      final quick = _startAt == null || d.velocity.pixelsPerSecond.distance < 50;
      if (quick) widget.onTap(_cam.screenOffsetToLatLng(_startFocal));
    }
    _anchor = null;
  }

  @override
  Widget build(BuildContext context) => RawGestureDetector(
        gestures: {
          _EagerScaleGestureRecognizer: GestureRecognizerFactoryWithHandlers<_EagerScaleGestureRecognizer>(
            _EagerScaleGestureRecognizer.new,
            (r) => r
              ..onStart = _start
              ..onUpdate = _update
              ..onEnd = _end,
          ),
        },
        child: widget.child,
      );
}

/// A scale recognizer that wins its gesture arena at once.
class _EagerScaleGestureRecognizer extends ScaleGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({required this.icon, required this.label, required this.onPressed});
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: context.c.border)),
        elevation: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onPressed,
          child: Tooltip(
            message: label,
            child: SizedBox(width: 40, height: 40, child: Icon(icon, size: 20, color: context.c.foreground)),
          ),
        ),
      );
}

class _BarButton extends StatelessWidget {
  const _BarButton(this.label, {required this.onPressed, this.primary = false});
  final String label;
  final VoidCallback onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) => primary
      ? FilledButton(onPressed: onPressed, child: Text(label, maxLines: 1))
      : OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
          child: Text(label, maxLines: 1),
        );
}

/// Type a place, pick a result: the map flies there. MapTiler geocoding when
/// a key is set, else OpenStreetMap's Nominatim (debounced, identified, a few
/// results, as its usage policy asks).
class _PlaceSearch extends StatefulWidget {
  const _PlaceSearch({required this.onPick});
  final ValueChanged<LatLng> onPick;

  @override
  State<_PlaceSearch> createState() => _PlaceSearchState();
}

class _PlaceSearchState extends State<_PlaceSearch> {
  static final _http = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'User-Agent': 'Fermachi/1.0 (com.fermachi.mobile)', 'Accept': 'application/json'},
  ));
  final _q = TextEditingController();
  Timer? _debounce;
  List<({String name, LatLng at})> _results = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _q.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    final query = v.trim();
    if (query.length < 3) {
      setState(() => _results = const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 600), () => _run(query));
  }

  Future<void> _run(String query) async {
    final lang = context.locale.name;
    try {
      final key = Env.mapTilerKey;
      final List<({String name, LatLng at})> found;
      if (key.isNotEmpty) {
        final r = await _http.get<Map<String, dynamic>>(
          'https://api.maptiler.com/geocoding/${Uri.encodeComponent(query)}.json',
          queryParameters: {'key': key, 'language': lang, 'limit': 6},
        );
        found = [
          for (final f in (r.data?['features'] as List? ?? const []))
            if (f is Map && f['center'] is List)
              (
                name: '${f['place_name'] ?? f['text'] ?? ''}',
                at: LatLng(((f['center'] as List)[1] as num).toDouble(), ((f['center'] as List)[0] as num).toDouble()),
              ),
        ];
      } else {
        final r = await _http.get<List<dynamic>>(
          'https://nominatim.openstreetmap.org/search',
          queryParameters: {'format': 'jsonv2', 'limit': 6, 'accept-language': lang, 'q': query},
        );
        found = [
          for (final f in r.data ?? const [])
            if (f is Map && double.tryParse('${f['lat']}') != null && double.tryParse('${f['lon']}') != null)
              (name: '${f['display_name']}', at: LatLng(double.parse('${f['lat']}'), double.parse('${f['lon']}'))),
        ];
      }
      if (mounted && _q.text.trim() == query) setState(() => _results = found);
    } catch (_) {
      if (mounted) setState(() => _results = const []);
    }
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Material(
          elevation: 2,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: TextField(
            controller: _q,
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(hintText: context.t.map.search, prefixIcon: const Icon(Ionicons.searchOutline, size: 18)),
          ),
        ),
        if (_results.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 6),
            constraints: const BoxConstraints(maxHeight: 188),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: context.c.border),
              boxShadow: AppShadow.raised,
            ),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final r in _results)
                  ListTile(
                    dense: true,
                    title: Text(r.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: AppFont.sm)),
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      _q.text = r.name.split(',').first;
                      setState(() => _results = const []);
                      widget.onPick(r.at);
                    },
                  ),
              ],
            ),
          ),
      ]);
}
