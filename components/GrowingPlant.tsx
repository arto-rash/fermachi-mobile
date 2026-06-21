import { useEffect } from "react";
import { StyleSheet, View } from "react-native";
import Animated, {
  Easing,
  interpolate,
  runOnJS,
  useAnimatedStyle,
  useSharedValue,
  withRepeat,
  withSequence,
  withTiming,
  type SharedValue,
} from "react-native-reanimated";

const INK = "#2b2a26";
const STEM = "#3f9a57";
const G = "#43a05c";
const G_L = "#62bf41";
const G_D = "#2f7a45";
const POT = "#c87f4a";
const POT_RIM = "#d8915a";
const BUD = "#e0a92e";

const BASE = 64; // stem centre (container is 130 wide)

type Leaf = {
  appear: number;
  bottom: number;
  w: number;
  h: number;
  foldRot: number;
  openRot: number;
  color: string;
  side: "left" | "right";
};

// Mirrored pairs that unfurl from folded-against-the-stem to open.
const LEAVES: Leaf[] = [
  { appear: 0.2, bottom: 46, w: 36, h: 18, foldRot: -86, openRot: -44, color: G_D, side: "left" },
  { appear: 0.26, bottom: 46, w: 36, h: 18, foldRot: 86, openRot: 44, color: G, side: "right" },
  { appear: 0.38, bottom: 60, w: 32, h: 16, foldRot: -84, openRot: -34, color: G, side: "left" },
  { appear: 0.44, bottom: 60, w: 32, h: 16, foldRot: 84, openRot: 34, color: G_L, side: "right" },
  { appear: 0.55, bottom: 74, w: 27, h: 14, foldRot: -80, openRot: -24, color: G_L, side: "left" },
  { appear: 0.61, bottom: 74, w: 27, h: 14, foldRot: 80, openRot: 24, color: G_D, side: "right" },
];

/** A hand-drawn potted seedling: stem grows, leaves unfurl in pairs, gentle sway. */
export function GrowingPlant({ onDone }: { onDone?: () => void }) {
  const p = useSharedValue(0);
  const fade = useSharedValue(0);
  const sway = useSharedValue(0);

  useEffect(() => {
    fade.value = withTiming(1, { duration: 220 });
    sway.value = withRepeat(withSequence(withTiming(1, { duration: 900 }), withTiming(-1, { duration: 900 })), -1, true);
    p.value = withTiming(1, { duration: 1700, easing: Easing.out(Easing.cubic) }, (finished) => {
      if (finished) {
        fade.value = withTiming(0, { duration: 520 }, (f2) => {
          if (f2 && onDone) runOnJS(onDone)();
        });
      }
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const wrap = useAnimatedStyle(() => ({ opacity: fade.value, transform: [{ rotate: `${sway.value * 3.5}deg` }] }));
  const stem = useAnimatedStyle(() => ({ height: interpolate(p.value, [0, 0.62], [0, 70], "clamp") }));

  return (
    <Animated.View
      pointerEvents="none"
      style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}
    >
      <Animated.View style={[{ width: 130, height: 140 }, wrap]}>
        {/* stem */}
        <Animated.View style={[{ position: "absolute", bottom: 40, left: BASE - 3, width: 6, backgroundColor: STEM, borderWidth: 2, borderColor: INK, borderRadius: 4 }, stem]} />

        {/* leaves unfurl in pairs */}
        {LEAVES.map((l, i) => (
          <PlantLeaf key={i} progress={p} cfg={l} />
        ))}

        {/* crown bud */}
        <Bud progress={p} />

        {/* terracotta pot */}
        <View style={{ position: "absolute", bottom: 0, left: BASE - 25, width: 50, height: 30, backgroundColor: POT, borderWidth: 2.5, borderColor: INK, borderBottomLeftRadius: 12, borderBottomRightRadius: 12 }} />
        <View style={{ position: "absolute", bottom: 27, left: BASE - 30, width: 60, height: 13, backgroundColor: POT_RIM, borderWidth: 2.5, borderColor: INK, borderRadius: 5 }} />
      </Animated.View>
    </Animated.View>
  );
}

function PlantLeaf({ progress, cfg }: { progress: SharedValue<number>; cfg: Leaf }) {
  const style = useAnimatedStyle(() => {
    const t = interpolate(progress.value, [cfg.appear, cfg.appear + 0.24], [0, 1], "clamp");
    const rot = cfg.foldRot + (cfg.openRot - cfg.foldRot) * t;
    return { opacity: Math.min(1, t * 1.6), transform: [{ scale: 0.5 + 0.5 * t }, { rotate: `${rot}deg` }] };
  });
  const anchor =
    cfg.side === "left"
      ? { right: 130 - BASE, transformOrigin: "right center" as const }
      : { left: BASE, transformOrigin: "left center" as const };
  return (
    <Animated.View
      style={[
        {
          position: "absolute",
          bottom: cfg.bottom,
          width: cfg.w,
          height: cfg.h,
          borderRadius: cfg.h / 2,
          backgroundColor: cfg.color,
          borderWidth: 2,
          borderColor: INK,
          ...anchor,
        },
        style,
      ]}
    />
  );
}

function Bud({ progress }: { progress: SharedValue<number> }) {
  const style = useAnimatedStyle(() => {
    const s = interpolate(progress.value, [0.66, 0.92], [0, 1], "clamp");
    return { opacity: s, transform: [{ scale: s }] };
  });
  return (
    <Animated.View
      style={[
        { position: "absolute", bottom: 96, left: BASE - 8, width: 16, height: 16, borderRadius: 8, backgroundColor: BUD, borderWidth: 2, borderColor: INK },
        style,
      ]}
    />
  );
}
