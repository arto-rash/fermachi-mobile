import { useEffect } from "react";
import { StyleSheet, View } from "react-native";
import Animated, {
  Easing,
  interpolate,
  runOnJS,
  useAnimatedStyle,
  useSharedValue,
  withTiming,
  type SharedValue,
} from "react-native-reanimated";

const INK = "#2b2a26";
const STEM = "#3f9a57";
const GREEN = "#43a05c";
const GREEN_L = "#62bf41";
const GREEN_D = "#2f7a45";
const POT = "#c87f4a";
const POT_RIM = "#d8915a";

type LeafCfg = {
  appear: number;
  bottom: number;
  left?: number;
  right?: number;
  rotate: string;
  w: number;
  h: number;
  color: string;
};

// A layered, symmetric canopy: pairs of leaves fan out up the stem, then a crown.
const LEAVES: LeafCfg[] = [
  { appear: 0.24, bottom: 40, left: 26, rotate: "-58deg", w: 34, h: 20, color: GREEN_D },
  { appear: 0.3, bottom: 44, right: 26, rotate: "58deg", w: 34, h: 20, color: GREEN },
  { appear: 0.4, bottom: 56, left: 22, rotate: "-46deg", w: 36, h: 21, color: GREEN },
  { appear: 0.46, bottom: 60, right: 22, rotate: "46deg", w: 36, h: 21, color: GREEN_L },
  { appear: 0.56, bottom: 72, left: 28, rotate: "-36deg", w: 30, h: 18, color: GREEN_L },
  { appear: 0.62, bottom: 76, right: 28, rotate: "36deg", w: 30, h: 18, color: GREEN_D },
  { appear: 0.72, bottom: 90, left: 44, rotate: "-18deg", w: 26, h: 16, color: GREEN },
  { appear: 0.78, bottom: 90, right: 44, rotate: "18deg", w: 26, h: 16, color: GREEN_L },
  { appear: 0.84, bottom: 98, left: 56, rotate: "0deg", w: 20, h: 22, color: GREEN_L },
];

/**
 * A lush little potted seedling that grows in — stem rises, leaves unfurl in
 * layered pairs, then a crown. Reanimated + Views (no SVG), ships OTA. A warm
 * welcome flourish on app open.
 */
export function GrowingPlant({ onDone }: { onDone?: () => void }) {
  const p = useSharedValue(0);
  const fade = useSharedValue(0);

  useEffect(() => {
    fade.value = withTiming(1, { duration: 220 });
    p.value = withTiming(1, { duration: 1700, easing: Easing.out(Easing.cubic) }, (finished) => {
      if (finished) {
        fade.value = withTiming(0, { duration: 520 }, (f2) => {
          if (f2 && onDone) runOnJS(onDone)();
        });
      }
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const wrap = useAnimatedStyle(() => ({ opacity: fade.value }));
  const stem = useAnimatedStyle(() => ({ height: interpolate(p.value, [0, 0.72], [0, 78], "clamp") }));

  return (
    <Animated.View
      pointerEvents="none"
      style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }, wrap]}
    >
      <View style={{ width: 150, height: 150 }}>
        {/* stem grows up out of the pot */}
        <Animated.View style={[{ position: "absolute", bottom: 38, left: 72, width: 6, backgroundColor: STEM, borderWidth: 2, borderColor: INK, borderRadius: 4 }, stem]} />

        {/* canopy */}
        {LEAVES.map((l, i) => (
          <PlantLeaf key={i} progress={p} cfg={l} />
        ))}

        {/* terracotta pot */}
        <View style={{ position: "absolute", bottom: 0, left: 49, width: 52, height: 30, backgroundColor: POT, borderWidth: 2.5, borderColor: INK, borderBottomLeftRadius: 12, borderBottomRightRadius: 12 }} />
        <View style={{ position: "absolute", bottom: 27, left: 44, width: 62, height: 13, backgroundColor: POT_RIM, borderWidth: 2.5, borderColor: INK, borderRadius: 5 }} />
      </View>
    </Animated.View>
  );
}

function PlantLeaf({ progress, cfg }: { progress: SharedValue<number>; cfg: LeafCfg }) {
  const style = useAnimatedStyle(() => {
    const s = interpolate(progress.value, [cfg.appear, cfg.appear + 0.18], [0, 1], "clamp");
    return { opacity: s, transform: [{ scale: s }, { rotate: cfg.rotate }] };
  });
  return (
    <Animated.View
      style={[
        {
          position: "absolute",
          bottom: cfg.bottom,
          ...(cfg.left != null ? { left: cfg.left } : { right: cfg.right }),
          width: cfg.w,
          height: cfg.h,
          backgroundColor: cfg.color,
          borderWidth: 2,
          borderColor: INK,
          borderTopLeftRadius: cfg.h,
          borderBottomRightRadius: cfg.h,
          borderTopRightRadius: 3,
          borderBottomLeftRadius: 3,
        },
        style,
      ]}
    />
  );
}
