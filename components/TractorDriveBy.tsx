import { useEffect } from "react";
import { Dimensions, StyleSheet, View } from "react-native";
import Animated, {
  Easing,
  interpolate,
  runOnJS,
  useAnimatedStyle,
  useSharedValue,
  withRepeat,
  withTiming,
} from "react-native-reanimated";

const SCREEN_W = Dimensions.get("window").width;
const GROUP_W = 92;

// Hand-drawn / paper palette: ink outline, cream paper, brand green, gold hubs.
const INK = "#2b2a26";
const PAPER = "#fbf7ec";
const GREEN = "#2f8f4f";
const GOLD = "#d8a23b";

/**
 * A little paper tractor that putters across the bottom of the screen once, then
 * calls onDone. Pure Reanimated + Views (no native gradient/SVG needed), so it
 * ships over the air. Use it as a delightful reward on a success action.
 */
export function TractorDriveBy({ onDone, bottom = 40 }: { onDone?: () => void; bottom?: number }) {
  const progress = useSharedValue(0);
  const spin = useSharedValue(0);

  useEffect(() => {
    spin.value = withRepeat(withTiming(1, { duration: 600, easing: Easing.linear }), -1, false);
    progress.value = withTiming(1, { duration: 2600, easing: Easing.inOut(Easing.quad) }, (finished) => {
      if (finished && onDone) runOnJS(onDone)();
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const groupStyle = useAnimatedStyle(() => {
    const x = interpolate(progress.value, [0, 1], [-GROUP_W - 24, SCREEN_W + 24]);
    const bob = Math.sin(progress.value * 26) * 1.8; // bumpy road
    return { transform: [{ translateX: x }, { translateY: bob }] };
  });
  const wheelStyle = useAnimatedStyle(() => ({ transform: [{ rotate: `${spin.value * 360}deg` }] }));

  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { justifyContent: "flex-end", alignItems: "flex-start", zIndex: 60 }]}>
      <Animated.View style={[{ width: GROUP_W, height: 62, marginBottom: bottom }, groupStyle]}>
        {/* dust puffs trailing behind */}
        <View style={{ position: "absolute", left: -6, bottom: 2, width: 11, height: 11, borderRadius: 6, backgroundColor: "rgba(120,120,110,0.22)" }} />
        <View style={{ position: "absolute", left: -17, bottom: 9, width: 8, height: 8, borderRadius: 4, backgroundColor: "rgba(120,120,110,0.16)" }} />

        {/* body */}
        <View style={{ position: "absolute", left: 4, bottom: 16, width: 74, height: 19, backgroundColor: GREEN, borderWidth: 2.5, borderColor: INK, borderRadius: 7 }} />
        {/* cabin + window */}
        <View style={{ position: "absolute", left: 8, bottom: 30, width: 30, height: 22, backgroundColor: PAPER, borderWidth: 2.5, borderColor: INK, borderRadius: 6 }}>
          <View style={{ position: "absolute", right: 4, top: 4, width: 13, height: 9, backgroundColor: "#bcd9c6", borderWidth: 1.5, borderColor: INK, borderRadius: 2 }} />
        </View>
        {/* exhaust pipe */}
        <View style={{ position: "absolute", left: 60, bottom: 35, width: 5, height: 14, backgroundColor: INK, borderRadius: 2 }} />
        {/* headlight */}
        <View style={{ position: "absolute", left: 74, bottom: 22, width: 7, height: 7, borderRadius: 4, backgroundColor: GOLD, borderWidth: 1.5, borderColor: INK }} />

        {/* rear wheel (big) */}
        <Animated.View
          style={[
            { position: "absolute", left: 6, bottom: 0, width: 34, height: 34, borderRadius: 17, borderWidth: 4, borderColor: INK, backgroundColor: PAPER, alignItems: "center", justifyContent: "center" },
            wheelStyle,
          ]}
        >
          <View style={{ position: "absolute", width: 22, height: 2.5, backgroundColor: INK }} />
          <View style={{ position: "absolute", width: 2.5, height: 22, backgroundColor: INK }} />
          <View style={{ width: 8, height: 8, borderRadius: 4, backgroundColor: GOLD, borderWidth: 1.5, borderColor: INK }} />
        </Animated.View>
        {/* front wheel (small) */}
        <Animated.View
          style={[
            { position: "absolute", left: 58, bottom: 0, width: 22, height: 22, borderRadius: 11, borderWidth: 3.5, borderColor: INK, backgroundColor: PAPER, alignItems: "center", justifyContent: "center" },
            wheelStyle,
          ]}
        >
          <View style={{ position: "absolute", width: 13, height: 2, backgroundColor: INK }} />
          <View style={{ position: "absolute", width: 2, height: 13, backgroundColor: INK }} />
          <View style={{ width: 5, height: 5, borderRadius: 3, backgroundColor: GOLD }} />
        </Animated.View>
      </Animated.View>
    </View>
  );
}
