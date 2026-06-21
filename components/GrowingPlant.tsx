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
const LEAF = "#4faf5b";
const PETAL = "#f3b829";
const PETAL_D = "#e09a16";
const CORE = "#5a3a1c";
const POT = "#c87f4a";
const POT_RIM = "#d8915a";

const BASE = 70; // horizontal centre (container is 140 wide)
const PETALS = 12;
const FLOWER_BOTTOM = 86; // flower-head centre, from container bottom

/** A hand-drawn sunflower: stem grows, two leaves pop, petals bloom open, sways. */
export function GrowingPlant({ onDone }: { onDone?: () => void }) {
  const p = useSharedValue(0);
  const fade = useSharedValue(0);
  const sway = useSharedValue(0);

  useEffect(() => {
    fade.value = withTiming(1, { duration: 220 });
    sway.value = withRepeat(withSequence(withTiming(1, { duration: 950 }), withTiming(-1, { duration: 950 })), -1, true);
    p.value = withTiming(1, { duration: 1900, easing: Easing.out(Easing.cubic) }, (finished) => {
      if (finished) {
        fade.value = withTiming(0, { duration: 520 }, (f2) => {
          if (f2 && onDone) runOnJS(onDone)();
        });
      }
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const wrap = useAnimatedStyle(() => ({ opacity: fade.value, transform: [{ rotate: `${sway.value * 3}deg` }] }));
  const stem = useAnimatedStyle(() => ({ height: interpolate(p.value, [0, 0.5], [0, FLOWER_BOTTOM - 38], "clamp") }));
  const leafL = useAnimatedStyle(() => {
    const s = interpolate(p.value, [0.28, 0.5], [0, 1], "clamp");
    return { opacity: s, transform: [{ scale: s }, { rotate: "-32deg" }] };
  });
  const leafR = useAnimatedStyle(() => {
    const s = interpolate(p.value, [0.34, 0.56], [0, 1], "clamp");
    return { opacity: s, transform: [{ scale: s }, { rotate: "32deg" }] };
  });
  const core = useAnimatedStyle(() => {
    const s = interpolate(p.value, [0.5, 0.72], [0, 1], "clamp");
    return { opacity: s, transform: [{ scale: s }] };
  });

  return (
    <Animated.View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 140, height: 170 }, wrap]}>
        {/* stem */}
        <Animated.View style={[{ position: "absolute", bottom: 38, left: BASE - 3, width: 6, backgroundColor: STEM, borderWidth: 2, borderColor: INK, borderRadius: 4 }, stem]} />

        {/* two leaves on the stem */}
        <Animated.View style={[{ position: "absolute", bottom: 56, left: BASE - 34, width: 32, height: 17, backgroundColor: LEAF, borderWidth: 2, borderColor: INK, borderTopLeftRadius: 14, borderBottomRightRadius: 14, borderTopRightRadius: 3, borderBottomLeftRadius: 3 }, leafL]} />
        <Animated.View style={[{ position: "absolute", bottom: 56, left: BASE + 2, width: 32, height: 17, backgroundColor: LEAF, borderWidth: 2, borderColor: INK, borderTopRightRadius: 14, borderBottomLeftRadius: 14, borderTopLeftRadius: 3, borderBottomRightRadius: 3 }, leafR]} />

        {/* flower head: petals + core, centred on the stem top */}
        {Array.from({ length: PETALS }).map((_, i) => (
          <Petal key={i} progress={p} i={i} />
        ))}
        <Animated.View style={[{ position: "absolute", bottom: FLOWER_BOTTOM - 15, left: BASE - 15, width: 30, height: 30, borderRadius: 15, backgroundColor: CORE, borderWidth: 2.5, borderColor: INK }, core]} />

        {/* terracotta pot */}
        <View style={{ position: "absolute", bottom: 0, left: BASE - 25, width: 50, height: 28, backgroundColor: POT, borderWidth: 2.5, borderColor: INK, borderBottomLeftRadius: 12, borderBottomRightRadius: 12 }} />
        <View style={{ position: "absolute", bottom: 25, left: BASE - 30, width: 60, height: 12, backgroundColor: POT_RIM, borderWidth: 2.5, borderColor: INK, borderRadius: 5 }} />
      </Animated.View>
    </Animated.View>
  );
}

function Petal({ progress, i }: { progress: SharedValue<number>; i: number }) {
  const angleDeg = i * (360 / PETALS);
  const rad = (angleDeg * Math.PI) / 180;
  const style = useAnimatedStyle(() => {
    const t = interpolate(progress.value, [0.5, 0.86], [0, 1], "clamp");
    const r = 20 * t;
    return {
      opacity: t,
      transform: [
        { translateX: Math.cos(rad) * r },
        { translateY: -Math.sin(rad) * r },
        { rotate: `${-angleDeg + 90}deg` },
        { scale: 0.5 + 0.5 * t },
      ],
    };
  });
  // base position: centred on the flower head
  return (
    <Animated.View
      style={[
        { position: "absolute", bottom: FLOWER_BOTTOM - 13, left: BASE - 6, width: 12, height: 26, borderRadius: 6, backgroundColor: i % 2 === 0 ? PETAL : PETAL_D, borderWidth: 1.5, borderColor: INK },
        style,
      ]}
    />
  );
}
