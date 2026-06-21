import { useEffect, useState } from "react";
import { Dimensions, StyleSheet, View } from "react-native";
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
import { LeafBurst } from "./LeafBurst";
import { TractorDriveBy } from "./TractorDriveBy";

const W = Dimensions.get("window").width;
const H = Dimensions.get("window").height;

const INK = "#2b2a26";
const YELLOW = "#f4c430";
const GOLD = "#f3b829";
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

// ---- Sun (rays turn, gentle pulse) -----------------------------------
export function Sun({ onDone }: { onDone?: () => void }) {
  const enter = useSharedValue(0);
  const spin = useSharedValue(0);
  const pulse = useSharedValue(0);
  useEffect(() => {
    enter.value = withTiming(1, { duration: 440, easing: Easing.out(Easing.back(1.5)) });
    spin.value = withRepeat(withTiming(1, { duration: 9000, easing: Easing.linear }), -1, false);
    pulse.value = withRepeat(withSequence(withTiming(1, { duration: 650 }), withTiming(0, { duration: 650 })), -1, true);
    const id = setTimeout(() => {
      enter.value = withTiming(0, { duration: 460 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2300);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const wrap = useAnimatedStyle(() => ({ opacity: Math.min(1, enter.value * 1.5), transform: [{ scale: 0.6 + 0.4 * enter.value + pulse.value * 0.05 }] }));
  const rays = useAnimatedStyle(() => ({ transform: [{ rotate: `${spin.value * 360}deg` }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 128, height: 128, alignItems: "center", justifyContent: "center" }, wrap]}>
        <Animated.View style={[{ position: "absolute", width: 128, height: 128, alignItems: "center" }, rays]}>
          {Array.from({ length: 12 }).map((_, i) => (
            <View key={i} style={{ position: "absolute", width: 128, height: 128, alignItems: "center", transform: [{ rotate: `${i * 30}deg` }] }}>
              <View style={{ width: 9, height: 22, backgroundColor: GOLD, borderWidth: 1.5, borderColor: INK, borderRadius: 3, marginTop: 1 }} />
            </View>
          ))}
        </Animated.View>
        <View style={{ width: 66, height: 66, borderRadius: 33, backgroundColor: YELLOW, borderWidth: 3, borderColor: INK }} />
      </Animated.View>
    </View>
  );
}

// ---- Butterfly (wings flap, wavy flight) -----------------------------
const BWING = "#e8732b";
const BWING2 = "#f2b134";
export function Butterfly({ onDone }: { onDone?: () => void }) {
  const p = useSharedValue(0);
  const flap = useSharedValue(0);
  useEffect(() => {
    flap.value = withRepeat(withTiming(1, { duration: 230, easing: Easing.inOut(Easing.quad) }), -1, true);
    p.value = withTiming(1, { duration: 3000, easing: Easing.inOut(Easing.quad) }, (f) => {
      if (f && onDone) runOnJS(onDone)();
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const group = useAnimatedStyle(() => {
    const x = interpolate(p.value, [0, 1], [-80, W + 80]);
    const wave = Math.sin(p.value * Math.PI * 4);
    return { transform: [{ translateX: x }, { translateY: H * 0.46 + wave * 60 }, { rotate: `${wave * 10}deg` }] };
  });
  const lWing = useAnimatedStyle(() => ({ transform: [{ scaleX: 0.45 + 0.55 * (1 - flap.value) }] }));
  const rWing = useAnimatedStyle(() => ({ transform: [{ scaleX: 0.45 + 0.55 * (1 - flap.value) }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { zIndex: 80 }]}>
      <Animated.View style={[{ position: "absolute", width: 56, height: 48, alignItems: "center", justifyContent: "center" }, group]}>
        <Animated.View style={[{ position: "absolute", left: 0, top: 5, alignItems: "flex-end", transformOrigin: "right center" }, lWing]}>
          <View style={{ width: 24, height: 18, backgroundColor: BWING, borderWidth: 2, borderColor: INK, borderTopLeftRadius: 14, borderBottomLeftRadius: 10, borderTopRightRadius: 4, borderBottomRightRadius: 4, marginBottom: 2 }} />
          <View style={{ width: 18, height: 14, backgroundColor: BWING2, borderWidth: 2, borderColor: INK, borderBottomLeftRadius: 12, borderTopLeftRadius: 4, borderTopRightRadius: 4, borderBottomRightRadius: 4 }} />
        </Animated.View>
        <Animated.View style={[{ position: "absolute", right: 0, top: 5, alignItems: "flex-start", transformOrigin: "left center" }, rWing]}>
          <View style={{ width: 24, height: 18, backgroundColor: BWING, borderWidth: 2, borderColor: INK, borderTopRightRadius: 14, borderBottomRightRadius: 10, borderTopLeftRadius: 4, borderBottomLeftRadius: 4, marginBottom: 2 }} />
          <View style={{ width: 18, height: 14, backgroundColor: BWING2, borderWidth: 2, borderColor: INK, borderBottomRightRadius: 12, borderTopRightRadius: 4, borderTopLeftRadius: 4, borderBottomLeftRadius: 4 }} />
        </Animated.View>
        <View style={{ width: 6, height: 30, borderRadius: 3, backgroundColor: "#23221f", borderWidth: 1.5, borderColor: INK }} />
        <View style={{ position: "absolute", top: 1, left: 25, width: 1.5, height: 9, backgroundColor: INK, transform: [{ rotate: "-22deg" }] }} />
        <View style={{ position: "absolute", top: 1, left: 30, width: 1.5, height: 9, backgroundColor: INK, transform: [{ rotate: "22deg" }] }} />
      </Animated.View>
    </View>
  );
}

// ---- Watering can (tilts and pours) ----------------------------------
const CAN = "#3a945a";
const WATER = "#5fb8e0";
export function WateringCan({ onDone }: { onDone?: () => void }) {
  const enter = useSharedValue(0);
  const drop = useSharedValue(0);
  useEffect(() => {
    enter.value = withTiming(1, { duration: 420, easing: Easing.out(Easing.back(1.2)) });
    drop.value = withRepeat(withTiming(1, { duration: 540, easing: Easing.in(Easing.quad) }), -1, false);
    const id = setTimeout(() => {
      enter.value = withTiming(0, { duration: 420 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2300);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const wrap = useAnimatedStyle(() => {
    const e = Math.min(1, enter.value);
    return { opacity: Math.min(1, enter.value * 1.4), transform: [{ scale: 0.75 + 0.25 * e }, { rotate: `${-15 * e}deg` }] };
  });
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 120, height: 96 }, wrap]}>
        <View style={{ position: "absolute", right: 12, bottom: 12, width: 52, height: 40, backgroundColor: CAN, borderWidth: 2.5, borderColor: INK, borderRadius: 10 }} />
        <View style={{ position: "absolute", right: 22, bottom: 46, width: 30, height: 18, borderWidth: 3, borderBottomWidth: 0, borderColor: INK, borderTopLeftRadius: 15, borderTopRightRadius: 15 }} />
        <View style={{ position: "absolute", left: 12, bottom: 32, width: 42, height: 10, backgroundColor: CAN, borderWidth: 2.5, borderColor: INK, borderRadius: 5, transform: [{ rotate: "-24deg" }] }} />
        <View style={{ position: "absolute", left: 6, bottom: 46, width: 15, height: 12, backgroundColor: CAN, borderWidth: 2.5, borderColor: INK, borderRadius: 4, transform: [{ rotate: "-24deg" }] }} />
        {Array.from({ length: 5 }).map((_, i) => (
          <Droplet key={i} i={i} drop={drop} />
        ))}
      </Animated.View>
    </View>
  );
}
function Droplet({ i, drop }: { i: number; drop: SharedValue<number> }) {
  const style = useAnimatedStyle(() => {
    const t = (drop.value + i * 0.22) % 1;
    return { opacity: t < 0.88 ? 1 : 0, transform: [{ translateY: t * 58 }] };
  });
  return <Animated.View style={[{ position: "absolute", left: 8 + (i % 3) * 5, bottom: 46, width: 6, height: 9, borderRadius: 3, backgroundColor: WATER, borderWidth: 1.2, borderColor: "#2c7fa3" }, style]} />;
}

// ---- Wheat (stalks sway in the breeze) -------------------------------
const WHEAT = "#e0b84a";
const WHEAT_STALK = "#7fa05a";
export function Wheat({ onDone }: { onDone?: () => void }) {
  const enter = useSharedValue(0);
  const sway = useSharedValue(0);
  useEffect(() => {
    enter.value = withTiming(1, { duration: 400 });
    sway.value = withRepeat(withSequence(withTiming(1, { duration: 820 }), withTiming(-1, { duration: 820 })), -1, true);
    const id = setTimeout(() => {
      enter.value = withTiming(0, { duration: 460 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2400);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const wrap = useAnimatedStyle(() => ({ opacity: enter.value }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 150, height: 150 }, wrap]}>
        {[-30, -11, 9, 28].map((x, i) => (
          <Stalk key={i} x={x} i={i} sway={sway} />
        ))}
      </Animated.View>
    </View>
  );
}
function Stalk({ x, i, sway }: { x: number; i: number; sway: SharedValue<number> }) {
  const phase = i % 2 === 0 ? 1 : -1;
  const h = 96 + (i % 2) * 16;
  const style = useAnimatedStyle(() => ({ transform: [{ rotate: `${sway.value * phase * 6}deg` }] }));
  return (
    <Animated.View style={[{ position: "absolute", bottom: 10, left: 75 + x - 8, width: 16, height: h, alignItems: "center", transformOrigin: "center bottom" }, style]}>
      <View style={{ position: "absolute", top: -8, width: 1.5, height: 11, backgroundColor: WHEAT }} />
      <View style={{ width: 14, height: 28, borderRadius: 7, backgroundColor: WHEAT, borderWidth: 2, borderColor: INK }} />
      <View style={{ width: 3, height: h - 28, backgroundColor: WHEAT_STALK, borderWidth: 1, borderColor: INK }} />
    </Animated.View>
  );
}

// ---- Random pick (a different hand-drawn delight each time) -----------
export const DELIGHT_POOL = [TractorDriveBy, LeafBurst, Bee, Butterfly, Sun, WateringCan, Wheat];

export function RandomCelebration({ onDone }: { onDone?: () => void }) {
  const [Pick] = useState(() => DELIGHT_POOL[Math.floor(Math.random() * DELIGHT_POOL.length)]);
  return <Pick onDone={onDone} />;
}
