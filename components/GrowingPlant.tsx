import { useEffect } from "react";
import { StyleSheet, View } from "react-native";
import Animated, {
  Easing,
  interpolate,
  runOnJS,
  useAnimatedStyle,
  useSharedValue,
  withTiming,
} from "react-native-reanimated";

const INK = "#2b2a26";
const STEM = "#3f9a57";
const LEAF = "#5fb83d";
const SOIL = "#9a7350";
const BUD = "#e0a92e";

const leafShape = {
  width: 24,
  height: 15,
  backgroundColor: LEAF,
  borderWidth: 2,
  borderColor: INK,
  borderTopLeftRadius: 13,
  borderBottomRightRadius: 13,
  borderTopRightRadius: 3,
  borderBottomLeftRadius: 3,
} as const;

/**
 * A little paper seedling that sprouts up from soil, then fades. Reanimated +
 * Views (no SVG), ships OTA. A gentle welcome flourish on app open.
 */
export function GrowingPlant({ onDone }: { onDone?: () => void }) {
  const p = useSharedValue(0);
  const fade = useSharedValue(0);

  useEffect(() => {
    fade.value = withTiming(1, { duration: 220 });
    p.value = withTiming(1, { duration: 1500, easing: Easing.out(Easing.cubic) }, (finished) => {
      if (finished) {
        fade.value = withTiming(0, { duration: 480 }, (f2) => {
          if (f2 && onDone) runOnJS(onDone)();
        });
      }
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const wrap = useAnimatedStyle(() => ({ opacity: fade.value }));
  const stem = useAnimatedStyle(() => ({ height: interpolate(p.value, [0, 0.65], [0, 54], "clamp") }));
  const leafL = useAnimatedStyle(() => {
    const s = interpolate(p.value, [0.32, 0.58], [0, 1], "clamp");
    return { opacity: s, transform: [{ scale: s }, { rotate: "-32deg" }] };
  });
  const leafR = useAnimatedStyle(() => {
    const s = interpolate(p.value, [0.5, 0.76], [0, 1], "clamp");
    return { opacity: s, transform: [{ scale: s }, { rotate: "32deg" }] };
  });
  const bud = useAnimatedStyle(() => {
    const s = interpolate(p.value, [0.72, 1], [0, 1], "clamp");
    return { opacity: s, transform: [{ scale: s }] };
  });

  return (
    <Animated.View
      pointerEvents="none"
      style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }, wrap]}
    >
      <View style={{ width: 110, height: 96 }}>
        {/* stem grows up from the soil */}
        <Animated.View style={[{ position: "absolute", bottom: 12, left: 53, width: 5, backgroundColor: STEM, borderWidth: 2, borderColor: INK, borderRadius: 3 }, stem]} />
        {/* leaves */}
        <Animated.View style={[{ position: "absolute", bottom: 40, left: 28 }, leafShape, leafL]} />
        <Animated.View style={[{ position: "absolute", bottom: 52, right: 28 }, leafShape, leafR]} />
        {/* bud / sprout tip */}
        <Animated.View style={[{ position: "absolute", bottom: 62, left: 48, width: 15, height: 15, borderRadius: 8, backgroundColor: BUD, borderWidth: 2, borderColor: INK }, bud]} />
        {/* soil mound */}
        <View style={{ position: "absolute", bottom: 0, left: 33, width: 44, height: 16, borderTopLeftRadius: 22, borderTopRightRadius: 22, backgroundColor: SOIL, borderWidth: 2, borderColor: INK }} />
      </View>
    </Animated.View>
  );
}
