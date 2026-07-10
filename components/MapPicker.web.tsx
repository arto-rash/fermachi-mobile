import { useEffect, useMemo, useRef, useState } from "react";
import { StyleSheet, View } from "react-native";
import {
  applyMapMessage,
  buildMapHtml,
  initialKey,
  useMapLabels,
  type MapProps,
} from "./mapShared";
import { useLocale } from "@/lib/locale";
import { colors, radius } from "@/theme";

export type { PolygonResult, PointResult } from "./mapShared";

/**
 * Web map: the same MapLibre GL page rendered in an <iframe>. react-native-
 * webview has no web build ("does not support this platform"), so on web we drop
 * to a DOM iframe and receive results via window `postMessage` from the page.
 *
 * The page is loaded from a same-origin blob: URL rather than `srcDoc`: a srcDoc
 * iframe has an opaque origin where MapLibre's WebGL / web-worker setup can fail,
 * leaving a blank map that ignores taps (no pin/polygon). A blob URL inherits
 * this document's origin, so the map initialises and interacts normally.
 */
export function MapPicker(props: MapProps) {
  const iframeRef = useRef<HTMLIFrameElement>(null);
  const propsRef = useRef(props);
  propsRef.current = props;
  const labels = useMapLabels();
  const { locale } = useLocale();

  const html = useMemo(
    () =>
      buildMapHtml({
        mode: props.mode,
        center: props.center,
        zoom: props.zoom,
        readOnly: props.readOnly ?? false,
        maptilerKey: process.env.EXPO_PUBLIC_MAPTILER_KEY ?? null,
        initial: props.mode === "polygon" ? props.initialBoundary ?? null : props.initialPoint ?? null,
        labels,
        lang: locale,
      }),
    [props.mode, props.center, props.zoom, props.readOnly, labels, locale, initialKey(props)],
  );

  const [src, setSrc] = useState<string | null>(null);
  useEffect(() => {
    const url = URL.createObjectURL(new Blob([html], { type: "text/html" }));
    setSrc(url);
    return () => URL.revokeObjectURL(url);
  }, [html]);

  // Only accept messages from this map's own iframe; read props via a ref so the
  // latest onChange is used without re-subscribing.
  useEffect(() => {
    function onMessage(e: MessageEvent) {
      if (e.source !== iframeRef.current?.contentWindow) return;
      if (typeof e.data !== "string") return;
      applyMapMessage(propsRef.current, e.data);
    }
    window.addEventListener("message", onMessage);
    return () => window.removeEventListener("message", onMessage);
  }, []);

  return (
    <View style={[styles.wrap, props.style]}>
      {src && (
        <iframe
          ref={iframeRef}
          src={src}
          title="map"
          style={{ position: "absolute", top: 0, left: 0, width: "100%", height: "100%", border: "none", display: "block" }}
        />
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: {
    // `relative` so the absolutely-filled iframe sizes to this box (which the
    // callers give an explicit height) regardless of flex quirks.
    position: "relative",
    overflow: "hidden",
    borderRadius: radius.lg,
    borderWidth: 1,
    borderColor: colors.border,
    backgroundColor: colors.borderSoft,
  },
});
