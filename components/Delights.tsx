import { useEffect, useState } from "react";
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
import { LeafBurst } from "./LeafBurst";
import { TractorDriveBy } from "./TractorDriveBy";

const W = Dimensions.get("window").width;
const H = Dimensions.get("window").height;

const INK = "#2b2a26";
const YELLOW = "#f4c430";
const WING = "rgba(206,234,245,0.9)";

/**
 * A hand-drawn bumblebee that flies across — wings actually flap, body tilts with
 * the wave. Reanimated + Views, ships OTA. "Animated", not just an emoji sliding.
 */
export function Bee({ onDone }: { onDone?: () => void }) {
  const p = useSharedValue(0); // flight across the screen
  const flap = useSharedValue(0); // wing beat

  useEffect(() => {
    flap.value = withRepeat(withTiming(1, { duration: 85, easing: Easing.inOut(Easing.quad) }), -1, true);
    p.value = withTiming(1, { duration: 2600, easing: Easing.inOut(Easing.quad) }, (f) => {
      if (f && onDone) runOnJS(onDone)();
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const group = useAnimatedStyle(() => {
    const x = interpolate(p.value, [0, 1], [-90, W + 90]);
    const wave = Math.sin(p.value * Math.PI * 5);
    return { transform: [{ translateX: x }, { translateY: H * 0.4 + wave * 44 }, { rotate: `${wave * 9}deg` }] };
  });
  const lWing = useAnimatedStyle(() => ({ transform: [{ rotate: `${-16 - flap.value * 44}deg` }] }));
  const rWing = useAnimatedStyle(() => ({ transform: [{ rotate: `${16 + flap.value * 44}deg` }] }));

  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { zIndex: 80 }]}>
      <Animated.View style={[{ position: "absolute", width: 62, height: 46 }, group]}>
        {/* wings (flapping) */}
        <Animated.View style={[{ position: "absolute", left: 14, top: 1, width: 22, height: 13, borderRadius: 8, backgroundColor: WING, borderWidth: 1.5, borderColor: INK }, lWing]} />
        <Animated.View style={[{ position: "absolute", left: 26, top: 1, width: 22, height: 13, borderRadius: 8, backgroundColor: WING, borderWidth: 1.5, borderColor: INK }, rWing]} />
        {/* stinger */}
        <View style={{ position: "absolute", left: 3, top: 21, width: 9, height: 6, backgroundColor: INK, borderTopRightRadius: 3, borderBottomRightRadius: 3 }} />
        {/* body with stripes */}
        <View style={{ position: "absolute", left: 9, top: 13, width: 36, height: 24, borderRadius: 12, backgroundColor: YELLOW, borderWidth: 2, borderColor: INK, overflow: "hidden" }}>
          <View style={{ position: "absolute", left: 9, top: 0, width: 6, height: 24, backgroundColor: INK }} />
          <View style={{ position: "absolute", left: 21, top: 0, width: 6, height: 24, backgroundColor: INK }} />
        </View>
        {/* head */}
        <View style={{ position: "absolute", left: 41, top: 15, width: 16, height: 16, borderRadius: 8, backgroundColor: "#23221f", borderWidth: 2, borderColor: INK }} />
        {/* antenna */}
        <View style={{ position: "absolute", left: 52, top: 7, width: 2, height: 9, backgroundColor: INK, transform: [{ rotate: "28deg" }] }} />
      </Animated.View>
    </View>
  );
}

// ---- Random pick (a different hand-drawn delight each time) -----------
export const DELIGHT_POOL = [TractorDriveBy, LeafBurst, Bee];

export function RandomCelebration({ onDone }: { onDone?: () => void }) {
  const [Pick] = useState(() => DELIGHT_POOL[Math.floor(Math.random() * DELIGHT_POOL.length)]);
  return <Pick onDone={onDone} />;
}
