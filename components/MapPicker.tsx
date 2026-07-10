import { useMemo, useRef } from "react";
import { StyleSheet, View } from "react-native";
import { WebView, type WebViewMessageEvent } from "react-native-webview";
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
 * Native (iOS/Android) map: a react-native-webview that loads MapLibre GL from a
 * CDN – no native map module, so it runs in Expo Go. The web build uses
 * MapPicker.web.tsx instead (react-native-webview has no web support).
 */
export function MapPicker(props: MapProps) {
  const webRef = useRef<WebView>(null);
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
    // Rebuild only on structural changes (not on every onChange identity churn).
    [props.mode, props.center, props.zoom, props.readOnly, labels, locale, initialKey(props)],
  );

  return (
    <View style={[styles.wrap, props.style]}>
      <WebView
        ref={webRef}
        originWhitelist={["*"]}
        source={{ html }}
        onMessage={(e: WebViewMessageEvent) => applyMapMessage(props, e.nativeEvent.data)}
        javaScriptEnabled
        domStorageEnabled
        // Lets the page render before user interaction and avoids a white flash.
        androidLayerType="hardware"
        style={styles.web}
      />
    </View>
  );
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
