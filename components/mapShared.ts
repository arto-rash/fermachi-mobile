// Platform-agnostic map internals shared by MapPicker.tsx (native, react-native-
// webview) and MapPicker.web.tsx (web, <iframe>). This file must NOT import
// react-native-webview – that module has no web build and would crash expo web.
import { useMemo } from "react";
import type { ViewStyle } from "react-native";
import { useT } from "@/lib/locale";
import type { GeoJsonPolygon } from "@/lib/types";
import { colors } from "@/theme";

/** Result emitted when drawing a farm boundary (polygon mode). */
export interface PolygonResult {
  boundary: GeoJsonPolygon;
  /** [lng, lat] polygon centroid – maps to latitude/longitude on the API. */
  centroid: [number, number];
  /** Spherical-shoelace area in hectares. */
  areaHectares: number;
}

/** Result emitted when dropping a single marker (point mode). */
export interface PointResult {
  lat: number;
  lng: number;
}

export type MapProps =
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
      /** Fired true while a finger is on the map – host suspends page scroll. */
      onInteractingChange?: (active: boolean) => void;
    }
  | {
      mode: "point";
      center: [number, number];
      zoom?: number;
      initialPoint?: PointResult | null;
      onChange: (result: PointResult | null) => void;
      readOnly?: boolean;
      style?: ViewStyle;
      /** Fired true while a finger is on the map – host suspends page scroll. */
      onInteractingChange?: (active: boolean) => void;
    };

/** Strings the embedded map UI needs, resolved via the app's i18n. */
export interface MapLabels {
  finish: string;
  clear: string;
  undo: string;
  tapToDraw: string;
  tapToDrop: string;
  area: string;
  search: string;
}

/** Localized labels for the embedded map UI. */
export function useMapLabels(): MapLabels {
  const t = useT();
  return useMemo(
    () => ({
      finish: t("map.finish"),
      clear: t("map.clear"),
      undo: t("map.undo"),
      tapToDraw: t("map.tapToDraw"),
      tapToDrop: t("map.tapToDrop"),
      area: t("common.ha"),
      search: t("map.search"),
    }),
    [t],
  );
}

/** A stable key so the HTML memo refreshes when the initial geometry changes. */
export function initialKey(props: MapProps): string {
  if (props.mode === "polygon") return JSON.stringify(props.initialBoundary ?? null);
  // Point mode is intentionally NOT keyed on initialPoint. Rebuilding the whole
  // map every time the point changes re-centers it on the (stale) `center` prop,
  // which dropped a searched/tapped pin off-screen (#19). The embedded page owns
  // its marker + camera (tap to drop, or a search flyTo), so we keep it mounted
  // across point changes; a genuine recenter still happens when `center` changes
  // (e.g. GPS resolves).
  return "point";
}

type ParsedMsg =
  | { kind: "polygon"; boundary: GeoJsonPolygon; centroid: [number, number]; areaHectares: number }
  | { kind: "point"; lat: number; lng: number }
  | { kind: "cleared" }
  | { kind: "grab" }
  | { kind: "release" };

/** Parse a message string posted by the embedded map page. */
function parseMapMessage(data: string): ParsedMsg | null {
  let msg: unknown;
  try {
    msg = JSON.parse(data);
  } catch {
    return null;
  }
  if (!msg || typeof msg !== "object") return null;
  const m = msg as Record<string, unknown>;
  if (m.type === "grab") return { kind: "grab" };
  if (m.type === "release") return { kind: "release" };
  if (m.type === "cleared") return { kind: "cleared" };
  if (m.type === "polygon" && m.boundary && Array.isArray(m.centroid)) {
    return {
      kind: "polygon",
      boundary: m.boundary as GeoJsonPolygon,
      centroid: m.centroid as [number, number],
      areaHectares: Number(m.areaHectares) || 0,
    };
  }
  if (m.type === "point" && typeof m.lat === "number" && typeof m.lng === "number") {
    return { kind: "point", lat: m.lat, lng: m.lng };
  }
  return null;
}

/** Dispatch a raw map message string to the right onChange for this mode. */
export function applyMapMessage(props: MapProps, data: string): void {
  const m = parseMapMessage(data);
  if (!m) return;
  // Finger-on-map signals: let the host suspend its scroll view so vertical
  // drags pan the map instead of scrolling the page.
  if (m.kind === "grab") return props.onInteractingChange?.(true);
  if (m.kind === "release") return props.onInteractingChange?.(false);
  if (props.mode === "polygon") {
    if (m.kind === "polygon") {
      props.onChange({ boundary: m.boundary, centroid: m.centroid, areaHectares: m.areaHectares });
    } else if (m.kind === "cleared") {
      props.onChange(null);
    }
  } else {
    if (m.kind === "point") props.onChange({ lat: m.lat, lng: m.lng });
    else if (m.kind === "cleared") props.onChange(null);
  }
}

export interface BuildArgs {
  mode: "polygon" | "point";
  center: [number, number];
  zoom?: number;
  readOnly: boolean;
  maptilerKey: string | null;
  initial: GeoJsonPolygon | PointResult | null;
  labels: MapLabels;
  /** UI language for place-search results (Nominatim accept-language). */
  lang: string;
}

/**
 * Build the self-contained MapLibre GL HTML page. Works inside both a native
 * WebView and a web <iframe>: it posts results to `ReactNativeWebView` when
 * present, otherwise to the parent window (the iframe case).
 *
 * Tiles/style: MapTiler hybrid (satellite) when EXPO_PUBLIC_MAPTILER_KEY is set,
 * else a keyless OpenStreetMap raster style so it works with zero config.
 */
export function buildMapHtml(args: BuildArgs): string {
  const zoom = args.zoom ?? (args.mode === "polygon" ? 15 : 13);
  const config = JSON.stringify({
    mode: args.mode,
    center: args.center,
    zoom,
    readOnly: args.readOnly,
    maptilerKey: args.maptilerKey,
    initial: args.initial,
    labels: args.labels,
    lang: args.lang,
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
    position: absolute; left: 12px; right: 12px; top: 58px; z-index: 5;
    background: rgba(15,26,20,0.78); color: #fff; padding: 8px 12px;
    border-radius: 10px; font-size: 13px; text-align: center;
  }
  .area {
    position: absolute; right: 12px; bottom: 60px; z-index: 6;
    background: __PRIMARY__; color: #fff; padding: 6px 12px;
    border-radius: 999px; font-size: 13px; font-weight: 700; display: none;
  }
  /* Place search: a bar pinned to the top; results drop below it. */
  .search { position: absolute; top: 12px; left: 12px; right: 54px; z-index: 7; }
  .search input {
    width: 100%; box-sizing: border-box; outline: none;
    background: #fff; color: #0f1a14; border: 1px solid #e3e6dd;
    border-radius: 10px; padding: 11px 12px; font-size: 15px;
    box-shadow: 0 2px 8px rgba(31,42,32,0.12);
  }
  .results {
    margin-top: 6px; background: #fff; border: 1px solid #e3e6dd; border-radius: 10px;
    display: none; max-height: 188px; overflow-y: auto;
    box-shadow: 0 4px 14px rgba(31,42,32,0.18);
  }
  .result { padding: 10px 12px; font-size: 13px; color: #0f1a14; border-bottom: 1px solid #eef1ea; }
  .result:last-child { border-bottom: none; }
  .result:active { background: #eef4ea; }
  .maplibregl-ctrl-attrib { font-size: 10px; }
</style>
</head>
<body>
<div id="map"></div>
<div class="search" id="search"><input id="q" type="text" autocomplete="off" autocorrect="off" autocapitalize="off" /><div class="results" id="results"></div></div>
<div class="hint" id="hint"></div>
<div class="area" id="area"></div>
<div class="controls" id="controls"></div>
<script>
(function () {
  var CFG = ${config};
  var post = function (obj) {
    var s = JSON.stringify(obj);
    // Native WebView posts to ReactNativeWebView; the web <iframe> posts to its parent.
    if (window.ReactNativeWebView) { window.ReactNativeWebView.postMessage(s); }
    else if (window.parent && window.parent !== window) { window.parent.postMessage(s, "*"); }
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
    attributionControl: true,
    // Touch-friendly: drag pans, pinch zooms – but no rotate/tilt. The default
    // gestures let two fingers spin and tilt the map, which is the main reason
    // it felt impossible to navigate (you'd accidentally rotate it sideways).
    dragRotate: false,
    pitchWithRotate: false,
    touchPitch: false
  });
  map.touchZoomRotate.disableRotation();
  map.addControl(new maplibregl.NavigationControl({ showCompass: false }), "top-right");

  // While a finger is on the map, ask the host to suspend its scroll view –
  // otherwise the enclosing vertical ScrollView steals up/down drags so the map
  // only pans left/right. Document-level so any touch on the page counts.
  document.addEventListener("touchstart", function () { post({ type: "grab" }); }, { passive: true });
  var release = function () { post({ type: "release" }); };
  document.addEventListener("touchend", release, { passive: true });
  document.addEventListener("touchcancel", release, { passive: true });

  // The map may initialise before its container has a final size – notably in a
  // web <iframe>, where an unsized canvas renders blank and taps hit-test wrong
  // (no visible pin/polygon). Force resizes once laid out.
  function fixSize() { try { map.resize(); } catch (e) {} }
  map.on("load", fixSize);
  setTimeout(fixSize, 60);
  setTimeout(fixSize, 300);
  window.addEventListener("resize", fixSize);
  try { if (window.ResizeObserver) new ResizeObserver(fixSize).observe(document.getElementById("map")); } catch (e) {}

  var L = CFG.labels;
  var hint = document.getElementById("hint");
  var areaEl = document.getElementById("area");
  var controls = document.getElementById("controls");

  // ---- Place search: type a place, tap a result, fly there (and drop the pin
  // in point mode). OSM Nominatim, debounced, best-effort. Hidden when readOnly.
  function setupSearch(onPick) {
    var searchEl = document.getElementById("search");
    var q = document.getElementById("q");
    var results = document.getElementById("results");
    if (!q || !searchEl) return;
    if (CFG.readOnly) { searchEl.style.display = "none"; return; }
    q.placeholder = L.search;
    var timer = null;
    function hide() { results.style.display = "none"; results.innerHTML = ""; }
    function run(query) {
      var url = "https://nominatim.openstreetmap.org/search?format=jsonv2&limit=6&accept-language="
        + encodeURIComponent(CFG.lang || "az") + "&q=" + encodeURIComponent(query);
      fetch(url, { headers: { "Accept": "application/json" } })
        .then(function (r) { return r.ok ? r.json() : []; })
        .then(function (list) {
          results.innerHTML = "";
          if (!list || !list.length) { hide(); return; }
          list.slice(0, 6).forEach(function (item) {
            var d = document.createElement("div");
            d.className = "result";
            d.textContent = item.display_name;
            d.addEventListener("click", function () {
              var lat = parseFloat(item.lat), lon = parseFloat(item.lon);
              if (isNaN(lat) || isNaN(lon)) return;
              map.flyTo({ center: [lon, lat], zoom: 14 });
              q.value = String(item.display_name).split(",")[0];
              hide();
              if (onPick) onPick(lon, lat);
            });
            results.appendChild(d);
          });
          results.style.display = "block";
        })
        .catch(function () { hide(); });
    }
    q.addEventListener("input", function () {
      clearTimeout(timer);
      var query = q.value.trim();
      if (query.length < 3) { hide(); return; }
      timer = setTimeout(function () { run(query); }, 450);
    });
  }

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
    setupSearch(function (lng, lat) { drop(lng, lat); });
    return;
  }

  // -------------------------------------------------------------- POLYGON MODE
  var pts = []; // array of [lng, lat]
  var SRC = "draw";

  // Search flies the map to a place; the user then taps to draw the boundary.
  setupSearch(null);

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
