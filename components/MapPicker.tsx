import { useMemo, useRef } from "react";
import { StyleSheet, View, type ViewStyle } from "react-native";
import { WebView, type WebViewMessageEvent } from "react-native-webview";
import type { GeoJsonPolygon } from "@/lib/types";
import { useT } from "@/lib/locale";
import { colors, radius } from "@/theme";

/** Result emitted when drawing a farm boundary (polygon mode). */
export interface PolygonResult {
  boundary: GeoJsonPolygon;
  /** [lng, lat] polygon centroid — maps to latitude/longitude on the API. */
  centroid: [number, number];
  /** Spherical-shoelace area in hectares. */
  areaHectares: number;
}

/** Result emitted when dropping a single marker (point mode). */
export interface PointResult {
  lat: number;
  lng: number;
}

type Props =
  | {
      mode: "polygon";
      /** Initial map center [lng, lat]. */
      center: [number, number];
      /** Initial zoom (defaults sensibly per mode). */
      zoom?: number;
      /** Pre-existing boundary to render/edit. */
      initialBoundary?: GeoJsonPolygon | null;
      onChange: (result: PolygonResult | null) => void;
      /** Read-only: render the boundary without editing controls. */
      readOnly?: boolean;
      style?: ViewStyle;
    }
  | {
      mode: "point";
      center: [number, number];
      zoom?: number;
      initialPoint?: PointResult | null;
      onChange: (result: PointResult | null) => void;
      readOnly?: boolean;
      style?: ViewStyle;
    };

/** Strings the WebView UI needs, resolved via the app's i18n so the map is localized too. */
interface MapLabels {
  finish: string;
  clear: string;
  undo: string;
  tapToDraw: string;
  tapToDrop: string;
  area: string;
}

/**
 * Expo-Go-safe interactive map: a WebView that loads MapLibre GL JS from a CDN.
 * No native map module is added, so it runs in Expo Go on any device.
 *
 * Tiles/style: if EXPO_PUBLIC_MAPTILER_KEY is set we use a MapTiler hybrid
 * (satellite) style — ideal for tracing field boundaries. Otherwise we fall
 * back to a keyless OpenStreetMap raster style so it works with zero config.
 */
export function MapPicker(props: Props) {
  const t = useT();
  const webRef = useRef<WebView>(null);

  const labels = useMemo<MapLabels>(
    () => ({
      finish: t("map.finish"),
      clear: t("map.clear"),
      undo: t("map.undo"),
      tapToDraw: t("map.tapToDraw"),
      tapToDrop: t("map.tapToDrop"),
      area: t("common.ha"),
    }),
    [t],
  );

  const html = useMemo(
    () =>
      buildHtml({
        mode: props.mode,
        center: props.center,
        zoom: props.zoom,
        readOnly: props.readOnly ?? false,
        maptilerKey: process.env.EXPO_PUBLIC_MAPTILER_KEY ?? null,
        initial:
          props.mode === "polygon"
            ? props.initialBoundary ?? null
            : props.initialPoint ?? null,
        labels,
      }),
    // Rebuild only on structural changes (not on every onChange identity churn).
    [props.mode, props.center, props.zoom, props.readOnly, labels, initialKey(props)],
  );

  function handleMessage(e: WebViewMessageEvent) {
    let msg: unknown;
    try {
      msg = JSON.parse(e.nativeEvent.data);
    } catch {
      return;
    }
    if (!msg || typeof msg !== "object") return;
    const m = msg as Record<string, unknown>;

    if (props.mode === "polygon") {
      if (m.type === "polygon" && m.boundary && Array.isArray(m.centroid)) {
        props.onChange({
          boundary: m.boundary as GeoJsonPolygon,
          centroid: m.centroid as [number, number],
          areaHectares: Number(m.areaHectares) || 0,
        });
      } else if (m.type === "cleared") {
        props.onChange(null);
      }
    } else if (props.mode === "point") {
      if (m.type === "point" && typeof m.lat === "number" && typeof m.lng === "number") {
        props.onChange({ lat: m.lat, lng: m.lng });
      } else if (m.type === "cleared") {
        props.onChange(null);
      }
    }
  }

  return (
    <View style={[styles.wrap, props.style]}>
      <WebView
        ref={webRef}
        originWhitelist={["*"]}
        source={{ html }}
        onMessage={handleMessage}
        javaScriptEnabled
        domStorageEnabled
        // Lets the page render before user interaction and avoids a white flash.
        androidLayerType="hardware"
        style={styles.web}
      />
    </View>
  );
}

/** A stable key so the HTML memo refreshes when the initial geometry changes. */
function initialKey(props: Props): string {
  if (props.mode === "polygon") return JSON.stringify(props.initialBoundary ?? null);
  return JSON.stringify(props.initialPoint ?? null);
}

interface BuildArgs {
  mode: "polygon" | "point";
  center: [number, number];
  zoom?: number;
  readOnly: boolean;
  maptilerKey: string | null;
  initial: GeoJsonPolygon | PointResult | null;
  labels: MapLabels;
}

function buildHtml(args: BuildArgs): string {
  const zoom = args.zoom ?? (args.mode === "polygon" ? 15 : 13);
  // Everything below the <script> reads this injected config blob.
  const config = JSON.stringify({
    mode: args.mode,
    center: args.center,
    zoom,
    readOnly: args.readOnly,
    maptilerKey: args.maptilerKey,
    initial: args.initial,
    labels: args.labels,
    primary: colors.primary,
  });

  return `<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no" />
<link href="https://unpkg.com/maplibre-gl@4/dist/maplibre-gl.css" rel="stylesheet" />
<script src="https://unpkg.com/maplibre-gl@4/dist/maplibre-gl.js"></script>
<style>
  html, body, #map { height: 100%; margin: 0; padding: 0; }
  body { font-family: -apple-system, Roboto, system-ui, sans-serif; }
  .controls {
    position: absolute; left: 12px; right: 12px; bottom: 12px; z-index: 5;
    display: flex; gap: 8px; flex-wrap: wrap;
  }
  .btn {
    flex: 1; min-width: 90px; text-align: center;
    background: #fff; color: #0f1a14; border: 1px solid #e3e6dd;
    border-radius: 10px; padding: 11px 10px; font-size: 15px; font-weight: 600;
    box-shadow: 0 2px 8px rgba(31,42,32,0.12); -webkit-tap-highlight-color: transparent;
  }
  .btn.primary { background: __PRIMARY__; color: #fff; border-color: __PRIMARY__; }
  .btn:active { opacity: 0.8; }
  .hint {
    position: absolute; left: 12px; right: 12px; top: 12px; z-index: 5;
    background: rgba(15,26,20,0.78); color: #fff; padding: 8px 12px;
    border-radius: 10px; font-size: 13px; text-align: center;
  }
  .area {
    position: absolute; left: 12px; top: 12px; z-index: 6;
    background: __PRIMARY__; color: #fff; padding: 6px 12px;
    border-radius: 999px; font-size: 13px; font-weight: 700; display: none;
  }
  .maplibregl-ctrl-attrib { font-size: 10px; }
</style>
</head>
<body>
<div id="map"></div>
<div class="hint" id="hint"></div>
<div class="area" id="area"></div>
<div class="controls" id="controls"></div>
<script>
(function () {
  var CFG = ${config};
  var post = function (obj) {
    if (window.ReactNativeWebView) window.ReactNativeWebView.postMessage(JSON.stringify(obj));
  };

  // ---- Map style: MapTiler hybrid when keyed, else keyless OSM raster. ----
  var style;
  if (CFG.maptilerKey) {
    style = "https://api.maptiler.com/maps/hybrid/style.json?key=" + CFG.maptilerKey;
  } else {
    style = {
      version: 8,
      sources: {
        osm: {
          type: "raster",
          tiles: ["https://tile.openstreetmap.org/{z}/{x}/{y}.png"],
          tileSize: 256,
          attribution: "© OpenStreetMap contributors"
        }
      },
      layers: [{ id: "osm", type: "raster", source: "osm" }]
    };
  }

  var map = new maplibregl.Map({
    container: "map",
    style: style,
    center: CFG.center,
    zoom: CFG.zoom,
    attributionControl: true
  });
  map.addControl(new maplibregl.NavigationControl({ showCompass: false }), "top-right");

  var L = CFG.labels;
  var hint = document.getElementById("hint");
  var areaEl = document.getElementById("area");
  var controls = document.getElementById("controls");

  // ---------------------------------------------------------------- POINT MODE
  if (CFG.mode === "point") {
    hint.textContent = L.tapToDrop;
    var marker = null;
    function drop(lng, lat) {
      if (marker) marker.setLngLat([lng, lat]);
      else marker = new maplibregl.Marker({ color: CFG.primary }).setLngLat([lng, lat]).addTo(map);
      if (!CFG.readOnly) post({ type: "point", lat: lat, lng: lng });
    }
    if (CFG.initial && typeof CFG.initial.lat === "number") {
      map.on("load", function () { drop(CFG.initial.lng, CFG.initial.lat); });
    }
    if (!CFG.readOnly) {
      map.on("click", function (e) { drop(e.lngLat.lng, e.lngLat.lat); });
    } else {
      hint.style.display = "none";
    }
    return;
  }

  // -------------------------------------------------------------- POLYGON MODE
  var pts = []; // array of [lng, lat]
  var SRC = "draw";

  function ensureLayers() {
    if (map.getSource(SRC)) return;
    map.addSource(SRC, { type: "geojson", data: emptyFC() });
    map.addLayer({ id: SRC + "-fill", type: "fill", source: SRC,
      filter: ["==", "$type", "Polygon"],
      paint: { "fill-color": CFG.primary, "fill-opacity": 0.25 } });
    map.addLayer({ id: SRC + "-line", type: "line", source: SRC,
      paint: { "line-color": CFG.primary, "line-width": 3 } });
    map.addLayer({ id: SRC + "-pts", type: "circle", source: SRC,
      filter: ["==", "$type", "Point"],
      paint: { "circle-radius": 6, "circle-color": "#fff", "circle-stroke-color": CFG.primary, "circle-stroke-width": 3 } });
  }

  function emptyFC() { return { type: "FeatureCollection", features: [] }; }

  function render() {
    var features = [];
    for (var i = 0; i < pts.length; i++) {
      features.push({ type: "Feature", geometry: { type: "Point", coordinates: pts[i] }, properties: {} });
    }
    if (pts.length >= 2) {
      var ring = pts.slice();
      features.push({ type: "Feature",
        geometry: { type: pts.length >= 3 ? "Polygon" : "LineString",
          coordinates: pts.length >= 3 ? [ring.concat([ring[0]])] : ring },
        properties: {} });
    }
    map.getSource(SRC).setData({ type: "FeatureCollection", features: features });
  }

  // Spherical-excess area (shoelace on the sphere), returns hectares.
  function areaHa(ring) {
    if (ring.length < 3) return 0;
    var R = 6378137; // earth radius (m)
    var sum = 0;
    var n = ring.length;
    for (var i = 0; i < n; i++) {
      var p1 = ring[i];
      var p2 = ring[(i + 1) % n];
      var lng1 = p1[0] * Math.PI / 180, lat1 = p1[1] * Math.PI / 180;
      var lng2 = p2[0] * Math.PI / 180, lat2 = p2[1] * Math.PI / 180;
      sum += (lng2 - lng1) * (2 + Math.sin(lat1) + Math.sin(lat2));
    }
    var areaM2 = Math.abs(sum * R * R / 2);
    return areaM2 / 10000; // m² -> ha
  }

  function centroid(ring) {
    var x = 0, y = 0;
    for (var i = 0; i < ring.length; i++) { x += ring[i][0]; y += ring[i][1]; }
    return [x / ring.length, y / ring.length];
  }

  function emit() {
    if (pts.length < 3) { post({ type: "cleared" }); areaEl.style.display = "none"; return; }
    var ring = pts.slice();
    ring.push(ring[0]); // close the ring
    var ha = areaHa(pts);
    areaEl.textContent = ha.toFixed(2) + " " + L.area;
    areaEl.style.display = "block";
    post({
      type: "polygon",
      boundary: { type: "Polygon", coordinates: [ring] },
      centroid: centroid(pts),
      areaHectares: ha
    });
  }

  function refresh() {
    render();
    if (pts.length >= 3) {
      var ha = areaHa(pts);
      areaEl.textContent = ha.toFixed(2) + " " + L.area;
      areaEl.style.display = "block";
    } else {
      areaEl.style.display = "none";
    }
  }

  function btn(label, cls, onClick) {
    var b = document.createElement("div");
    b.className = "btn" + (cls ? " " + cls : "");
    b.textContent = label;
    b.addEventListener("click", onClick);
    controls.appendChild(b);
    return b;
  }

  map.on("load", function () {
    ensureLayers();

    // Pre-fill an existing boundary (read-only view or editing).
    if (CFG.initial && CFG.initial.type === "Polygon" && CFG.initial.coordinates && CFG.initial.coordinates[0]) {
      var ring = CFG.initial.coordinates[0].slice();
      // Drop the closing duplicate vertex if present.
      if (ring.length > 1) {
        var a = ring[0], z = ring[ring.length - 1];
        if (a[0] === z[0] && a[1] === z[1]) ring.pop();
      }
      pts = ring;
      refresh();
      try {
        var b = new maplibregl.LngLatBounds();
        for (var i = 0; i < ring.length; i++) b.extend(ring[i]);
        map.fitBounds(b, { padding: 40, animate: false });
      } catch (e) {}
    }

    if (CFG.readOnly) { hint.style.display = "none"; return; }

    hint.textContent = L.tapToDraw;
    map.on("click", function (e) {
      pts.push([e.lngLat.lng, e.lngLat.lat]);
      refresh();
    });

    btn(L.undo, "", function () { pts.pop(); refresh(); emit(); });
    btn(L.clear, "", function () { pts = []; refresh(); post({ type: "cleared" }); areaEl.style.display = "none"; });
    btn(L.finish, "primary", function () { emit(); });
  });
})();
</script>
</body>
</html>`.replace(/__PRIMARY__/g, colors.primary);
}

const styles = StyleSheet.create({
  wrap: {
    overflow: "hidden",
    borderRadius: radius.lg,
    borderWidth: 1,
    borderColor: colors.border,
    backgroundColor: colors.borderSoft,
  },
  web: { flex: 1, backgroundColor: "transparent" },
});
