import { useEffect } from "react";
import { Dimensions, StyleSheet, View } from "react-native";
import Animated, {
  Easing,
  interpolate,
  useAnimatedStyle,
  useSharedValue,
  withDelay,
  withTiming,
} from "react-native-reanimated";

const { width: W, height: H } = Dimensions.get("window");
const INK = "#2b2a26";
const STEM = "#6b4a2a";
const COLORS = ["#5fb83d", "#3f9a57", "#7ac74f", "#e0a92e", "#e8732b", "#c4571f"];
const N_LEAVES = 9;
const N_GUSTS = 5;

/**
 * A gust of wind sweeps a handful of big hand-drawn leaves across the screen.
 * They tumble and drift upward on the breeze, with wind streak lines showing the
 * gust. A happy reward for a completed/paid/reviewed booking. Reanimated, ships OTA.
 */
export function LeafBurst({ onDone }: { onDone?: () => void }) {
  useEffect(() => {
    const id = setTimeout(() => onDone?.(), 2200);
    return () => clearTimeout(id);
  }, [onDone]);

  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { zIndex: 90 }]}>
      {Array.from({ length: N_GUSTS }).map((_, i) => (
        <Gust key={`g${i}`} i={i} />
      ))}
      {Array.from({ length: N_LEAVES }).map((_, i) => (
        <WindLeaf key={`l${i}`} i={i} />
      ))}
    </View>
  );
}

// A wind streak line that whooshes across to show the gust.
function Gust({ i }: { i: number }) {
  const p = useSharedValue(0);
  useEffect(() => {
    p.value = withDelay((i % 3) * 160, withTiming(1, { duration: 820 + (i % 3) * 140, easing: Easing.out(Easing.quad) }));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const y = H * (0.18 + ((i * 0.17) % 0.62));
  const len = 46 + (i % 3) * 26;
  const style = useAnimatedStyle(() => {
    const t = p.value;
    const x = interpolate(t, [0, 1], [-140, W + 140]);
    const fade = t < 0.18 ? t / 0.18 : t > 0.7 ? (1 - t) / 0.3 : 1;
    return { opacity: fade * 0.45, transform: [{ translateX: x }, { translateY: y + Math.sin(t * Math.PI * 2 + i) * 9 }] };
  });
  return (
    <Animated.View style={[{ position: "absolute", left: 0, top: 0 }, style]}>
      <View style={{ width: len, height: 3, borderRadius: 2, backgroundColor: "rgba(110,128,110,0.9)" }} />
      <View style={{ width: len * 0.55, height: 3, borderRadius: 2, marginTop: 7, marginLeft: 10, backgroundColor: "rgba(110,128,110,0.7)", transform: [{ rotate: "-6deg" }] }} />
    </Animated.View>
  );
}

function WindLeaf({ i }: { i: number }) {
  const p = useSharedValue(0);
  useEffect(() => {
    p.value = withDelay((i % 4) * 90, withTiming(1, { duration: 1600 + (i % 4) * 170, easing: Easing.inOut(Easing.quad) }));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const size = 28 + (i % 3) * 11; // bigger leaves: 28–50
  const startY = H * (0.16 + ((i * 0.13) % 0.6));
  const rise = -36 - (i % 3) * 34; // blown upward on the gust
  const color = COLORS[i % COLORS.length];
  const dir = i % 2 === 0 ? 1 : -1;
  const style = useAnimatedStyle(() => {
    const t = p.value;
    const x = interpolate(t, [0, 1], [-80, W + 80]);
    const y = startY + rise * t + Math.sin(t * Math.PI * 3 + i) * 24; // turbulence
    const rot = dir * (t * 430 + Math.sin(t * 11) * 34); // tumbling
    const fade = t < 0.1 ? t / 0.1 : t > 0.85 ? (1 - t) / 0.15 : 1;
    return { opacity: fade, transform: [{ translateX: x }, { translateY: y }, { rotate: `${rot}deg` }] };
  });
  return (
    <Animated.View style={[{ position: "absolute", left: 0, top: 0 }, style]}>
      <DrawnLeaf size={size} color={color} />
    </Animated.View>
  );
}

// A hand-drawn leaf: blade pointed at two corners, a midrib and side veins, a stem.
function DrawnLeaf({ size, color }: { size: number; color: string }) {
  const w = size;
  const h = size * 0.74;
  const midLen = Math.sqrt(w * w + h * h) * 0.82;
  return (
    <View style={{ width: w, height: h + 6 }}>
      {/* stem at the lower-left point */}
      <View style={{ position: "absolute", left: 0, bottom: 0, width: 2.5, height: 9, backgroundColor: STEM, borderRadius: 2, transform: [{ rotate: "32deg" }] }} />
      {/* blade: round the TL + BR corners so it points at TR + BL */}
      <View
        style={{
          position: "absolute",
          left: 0,
          top: 0,
          width: w,
          height: h,
          backgroundColor: color,
          borderWidth: 2,
          borderColor: INK,
          borderTopLeftRadius: w * 0.95,
          borderBottomRightRadius: w * 0.95,
          borderTopRightRadius: w * 0.16,
          borderBottomLeftRadius: w * 0.16,
        }}
      />
      {/* midrib runs corner to corner */}
      <View style={{ position: "absolute", left: (w - midLen) / 2, top: h / 2 - 0.75, width: midLen, height: 1.5, backgroundColor: INK, opacity: 0.5, transform: [{ rotate: `${-Math.atan2(h, w) * (180 / Math.PI)}deg` }] }} />
      {/* a couple of side veins */}
      <View style={{ position: "absolute", left: w * 0.32, top: h * 0.4, width: w * 0.26, height: 1.2, backgroundColor: INK, opacity: 0.4, transformOrigin: "left center", transform: [{ rotate: "-66deg" }] }} />
      <View style={{ position: "absolute", left: w * 0.5, top: h * 0.5, width: w * 0.26, height: 1.2, backgroundColor: INK, opacity: 0.4, transformOrigin: "left center", transform: [{ rotate: "-8deg" }] }} />
    </View>
  );
}
