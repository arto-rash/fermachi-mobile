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
const SEED = "#caa24a";
const SPROUT = "#5fb83d";
const SOIL = "#9a7350";

/**
 * A seed drops, plops into soil with a little bounce, and a sprout pops up — a
 * reward for "planting" something (saving a farm). Reanimated + Views, ships OTA.
 */
export function SeedDrop({ onDone }: { onDone?: () => void }) {
  const p = useSharedValue(0);
  const fade = useSharedValue(0);

  useEffect(() => {
    fade.value = withTiming(1, { duration: 180 });
    p.value = withTiming(1, { duration: 1400, easing: Easing.linear }, (finished) => {
      if (finished) {
        fade.value = withTiming(0, { duration: 420 }, (f2) => {
          if (f2 && onDone) runOnJS(onDone)();
        });
      }
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const wrap = useAnimatedStyle(() => ({ opacity: fade.value }));
  const seed = useAnimatedStyle(() => {
    const t = p.value;
    const fall = interpolate(t, [0, 0.4, 0.48], [-170, 8, 0], "clamp"); // fall, then a little bounce
    return { opacity: t < 0.5 ? 1 : 0, transform: [{ translateY: fall }] };
  });
  const sprout = useAnimatedStyle(() => {
    const s = interpolate(p.value, [0.48, 0.84], [0, 1], "clamp");
    return { opacity: s, transform: [{ scale: s }] };
  });

  return (
    <Animated.View
      pointerEvents="none"
      style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }, wrap]}
    >
      <View style={{ width: 80, height: 90, alignItems: "center", justifyContent: "flex-end" }}>
        <Animated.View style={[{ position: "absolute", bottom: 13, width: 5, height: 26, backgroundColor: SPROUT, borderWidth: 2, borderColor: INK, borderRadius: 3 }, sprout]} />
        <Animated.View style={[{ position: "absolute", bottom: 16, width: 12, height: 16, borderRadius: 7, backgroundColor: SEED, borderWidth: 2, borderColor: INK }, seed]} />
        <View style={{ width: 46, height: 15, borderTopLeftRadius: 23, borderTopRightRadius: 23, backgroundColor: SOIL, borderWidth: 2, borderColor: INK }} />
      </View>
    </Animated.View>
  );
}
