import { useEffect, useState } from "react";
import { Dimensions, StyleSheet, View } from "react-native";
import Animated, {
  Easing,
  interpolate,
  runOnJS,
  useAnimatedStyle,
  useSharedValue,
  withDelay,
  withRepeat,
  withSequence,
  withTiming,
  type SharedValue,
} from "react-native-reanimated";
import { GrowingPlant } from "./GrowingPlant";
import { LeafBurst } from "./LeafBurst";
import { TractorDriveBy } from "./TractorDriveBy";

const W = Dimensions.get("window").width;
const H = Dimensions.get("window").height;

const INK = "#2b2a26";
const PAPER = "#fbf7ec";
const YELLOW = "#f4c430";
const GOLD = "#f3b829";
const LEAF = "#5fb83d";
const WING = "rgba(206,234,245,0.9)";

/**
 * A hand-drawn bumblebee that flies across. Wings actually flap, body tilts with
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

// ---- Watering can: tilts, pours an arcing stream, a sprout drinks it in ----
const CAN = "#3a945a";
const CAN_DK = "#2f7d4b";
const WATER = "#7fd0f0";
const WATER_DK = "#2c7fa3";
const SOIL = "#7a4a28";
const SOIL_DK = "#5f3a20";
const SPROUT = "#3f9a57";

// Stream geometry inside the 220x190 scene (bottom/left origin). The rose pours
// from NX,NY and the water lands on the sprout at LX,LY.
const NX = 100;
const NY = 120;
const LX = 132;
const LY = 32;

export function WateringCan({ onDone }: { onDone?: () => void }) {
  const enter = useSharedValue(0); // can dips into frame
  const tilt = useSharedValue(0); // pour rhythm
  const flow = useSharedValue(0); // stream + splash cycle
  const grow = useSharedValue(0); // sprout drinks and grows
  const sway = useSharedValue(0); // sprout sway
  const exit = useSharedValue(0); // lift away + fade

  useEffect(() => {
    enter.value = withTiming(1, { duration: 480, easing: Easing.out(Easing.back(1.2)) });
    tilt.value = withRepeat(
      withSequence(
        withTiming(1, { duration: 680, easing: Easing.inOut(Easing.quad) }),
        withTiming(0.72, { duration: 460, easing: Easing.inOut(Easing.quad) }),
      ),
      -1,
      true,
    );
    flow.value = withRepeat(withTiming(1, { duration: 600, easing: Easing.linear }), -1, false);
    sway.value = withRepeat(withSequence(withTiming(1, { duration: 760 }), withTiming(-1, { duration: 760 })), -1, true);
    grow.value = withDelay(280, withTiming(1, { duration: 2000, easing: Easing.out(Easing.cubic) }));
    const id = setTimeout(() => {
      exit.value = withTiming(1, { duration: 520, easing: Easing.in(Easing.quad) }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2900);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const scene = useAnimatedStyle(() => ({ opacity: Math.min(1, enter.value * 1.4) * (1 - exit.value) }));
  const can = useAnimatedStyle(() => {
    const e = Math.min(1, enter.value);
    return {
      transform: [
        { translateX: (1 - e) * -34 },
        { translateY: (1 - e) * -30 - exit.value * 30 },
        { rotate: `${-8 - tilt.value * 21}deg` },
      ],
    };
  });

  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 220, height: 190 }, scene]}>
        {/* soil mound */}
        <View style={{ position: "absolute", bottom: 0, left: 44, width: 132, height: 30, backgroundColor: SOIL, borderWidth: 2.5, borderColor: INK, borderTopLeftRadius: 22, borderTopRightRadius: 22 }} />
        <View style={{ position: "absolute", bottom: 17, left: 62, width: 96, height: 7, backgroundColor: SOIL_DK, borderRadius: 4, opacity: 0.55 }} />

        {/* the seedling that drinks the water in */}
        <Seedling grow={grow} sway={sway} left={LX - 23} bottom={22} />

        {/* splash where the stream lands */}
        {Array.from({ length: 4 }).map((_, i) => (
          <Splash key={i} i={i} flow={flow} />
        ))}

        {/* arcing water stream from the rose */}
        {Array.from({ length: 8 }).map((_, i) => (
          <StreamDrop key={i} i={i} flow={flow} />
        ))}

        {/* the watering can. Group pivots about the rose so it reads as a pour. */}
        <Animated.View style={[{ position: "absolute", left: 8, bottom: 58, width: 104, height: 110, transformOrigin: "84% 24%" }, can]}>
          {/* handle arc */}
          <View style={{ position: "absolute", left: 28, top: 4, width: 44, height: 30, borderWidth: 4, borderBottomWidth: 0, borderColor: INK, borderTopLeftRadius: 22, borderTopRightRadius: 22 }} />
          {/* body */}
          <View style={{ position: "absolute", left: 12, top: 30, width: 60, height: 54, backgroundColor: CAN, borderWidth: 3, borderColor: INK, borderRadius: 14, overflow: "hidden" }}>
            <View style={{ position: "absolute", left: 11, top: 0, width: 7, height: 54, backgroundColor: "rgba(255,255,255,0.2)" }} />
            <View style={{ position: "absolute", left: 0, bottom: 0, width: 60, height: 15, backgroundColor: CAN_DK }} />
          </View>
          {/* top rim */}
          <View style={{ position: "absolute", left: 14, top: 24, width: 56, height: 14, backgroundColor: CAN_DK, borderWidth: 3, borderColor: INK, borderRadius: 7 }} />
          {/* spout */}
          <View style={{ position: "absolute", left: 60, top: 44, width: 38, height: 12, backgroundColor: CAN, borderWidth: 3, borderColor: INK, borderRadius: 6, transformOrigin: "left center", transform: [{ rotate: "-28deg" }] }} />
          {/* rose (sprinkler head) */}
          <View style={{ position: "absolute", left: 80, top: 24, width: 22, height: 16, backgroundColor: CAN_DK, borderWidth: 3, borderColor: INK, borderRadius: 6, transform: [{ rotate: "-28deg" }] }}>
            <View style={{ position: "absolute", left: 4, top: 4, width: 3, height: 3, borderRadius: 2, backgroundColor: INK }} />
            <View style={{ position: "absolute", left: 10, top: 6, width: 3, height: 3, borderRadius: 2, backgroundColor: INK }} />
          </View>
        </Animated.View>
      </Animated.View>
    </View>
  );
}

function StreamDrop({ i, flow }: { i: number; flow: SharedValue<number> }) {
  const style = useAnimatedStyle(() => {
    const t = (flow.value + i / 8) % 1;
    const x = NX + (LX - NX) * t;
    const y = NY - (NY - LY) * t * t; // accelerating fall
    const fade = t > 0.9 ? (1 - t) / 0.1 : 1;
    return { opacity: fade, transform: [{ translateX: x }, { translateY: -y }, { scaleY: 1 + t * 1.4 }] };
  });
  return <Animated.View style={[{ position: "absolute", left: -3, bottom: 0, width: 6, height: 9, borderRadius: 3, backgroundColor: WATER, borderWidth: 1.2, borderColor: WATER_DK }, style]} />;
}

function Splash({ i, flow }: { i: number; flow: SharedValue<number> }) {
  const style = useAnimatedStyle(() => {
    const t = (flow.value + i * 0.25) % 1;
    const hop = Math.sin(t * Math.PI) * 11;
    const out = (i - 1.5) * 7 * t;
    return { opacity: (1 - t) * 0.9, transform: [{ translateX: LX + out }, { translateY: -(LY + hop) }, { scale: 0.5 + t * 0.4 }] };
  });
  return <Animated.View style={[{ position: "absolute", left: -2.5, bottom: 0, width: 5, height: 5, borderRadius: 3, backgroundColor: WATER, borderWidth: 1, borderColor: WATER_DK }, style]} />;
}

// A seedling whose stem grows up and whose two leaves unfurl in a V at the tip,
// riding the top of the stem so it reads like a real sprout (not leaves at the base).
// A little plant: stem grows, a lower pair then an upper pair of leaves unfurl,
// so the full-grown sprout reads as a complete plant (not two bare leaves).
const SEED_STEM = 46;
function Seedling({ grow, sway, left, bottom }: { grow: SharedValue<number>; sway: SharedValue<number>; left: number; bottom: number }) {
  const wrap = useAnimatedStyle(() => ({ transform: [{ rotate: `${sway.value * 5 * Math.min(1, grow.value * 1.6)}deg` }] }));
  const stem = useAnimatedStyle(() => ({ height: interpolate(grow.value, [0, 1], [2, SEED_STEM], "clamp") }));
  const lowRow = useAnimatedStyle(() => ({ transform: [{ translateY: -interpolate(grow.value, [0, 1], [2, SEED_STEM * 0.46], "clamp") }] }));
  const topRow = useAnimatedStyle(() => ({ transform: [{ translateY: -interpolate(grow.value, [0, 1], [2, SEED_STEM], "clamp") }] }));
  const lLow = useAnimatedStyle(() => {
    const s = interpolate(grow.value, [0.26, 0.56], [0, 1], "clamp");
    return { opacity: s, transform: [{ scale: s }, { rotate: "-52deg" }] };
  });
  const rLow = useAnimatedStyle(() => {
    const s = interpolate(grow.value, [0.34, 0.64], [0, 1], "clamp");
    return { opacity: s, transform: [{ scale: s }, { rotate: "52deg" }] };
  });
  const lTop = useAnimatedStyle(() => {
    const s = interpolate(grow.value, [0.54, 0.84], [0, 1], "clamp");
    return { opacity: s, transform: [{ scale: s }, { rotate: "-36deg" }] };
  });
  const rTop = useAnimatedStyle(() => {
    const s = interpolate(grow.value, [0.66, 0.96], [0, 1], "clamp");
    return { opacity: s, transform: [{ scale: s }, { rotate: "36deg" }] };
  });
  return (
    <Animated.View style={[{ position: "absolute", bottom, left, width: 56, height: SEED_STEM + 28, alignItems: "center", transformOrigin: "center bottom" }, wrap]}>
      <Animated.View style={[{ position: "absolute", bottom: 0, width: 5, backgroundColor: SPROUT, borderWidth: 2, borderColor: INK, borderRadius: 3 }, stem]} />
      {/* lower pair of leaves, a little smaller */}
      <Animated.View style={[{ position: "absolute", bottom: 0, width: 56, height: 18 }, lowRow]}>
        <Animated.View style={[{ position: "absolute", bottom: 0, right: 27, transformOrigin: "right bottom" }, lLow]}>
          <SeedLeaf flip small />
        </Animated.View>
        <Animated.View style={[{ position: "absolute", bottom: 0, left: 27, transformOrigin: "left bottom" }, rLow]}>
          <SeedLeaf small />
        </Animated.View>
      </Animated.View>
      {/* upper pair at the tip, the main V */}
      <Animated.View style={[{ position: "absolute", bottom: 0, width: 56, height: 20 }, topRow]}>
        <Animated.View style={[{ position: "absolute", bottom: 0, right: 27, transformOrigin: "right bottom" }, lTop]}>
          <SeedLeaf flip />
        </Animated.View>
        <Animated.View style={[{ position: "absolute", bottom: 0, left: 27, transformOrigin: "left bottom" }, rTop]}>
          <SeedLeaf />
        </Animated.View>
      </Animated.View>
    </Animated.View>
  );
}
function SeedLeaf({ flip, small }: { flip?: boolean; small?: boolean }) {
  const w = small ? 19 : 25;
  const h = small ? 13 : 16;
  const r = h - 2;
  return (
    <View style={{ width: w, height: h }}>
      <View
        style={{
          width: w,
          height: h,
          backgroundColor: LEAF,
          borderWidth: 2,
          borderColor: INK,
          borderTopLeftRadius: flip ? 5 : r,
          borderTopRightRadius: flip ? r : 5,
          borderBottomLeftRadius: flip ? 5 : r,
          borderBottomRightRadius: flip ? r : 5,
        }}
      />
      <View style={{ position: "absolute", left: 3.5, top: h / 2 - 0.75, width: w - 7, height: 1.5, backgroundColor: INK, opacity: 0.5 }} />
    </View>
  );
}

// ---- Crop-spraying drone: rotors blur, banks across, mists the field ----
const DRONE = "#46566b";
const DRONE_DK = "#2f3a4f";
const MIST = "#bfe7d2";
export function Drone({ onDone }: { onDone?: () => void }) {
  const p = useSharedValue(0); // flight across
  const rotor = useSharedValue(0); // blade spin
  const mist = useSharedValue(0); // spray cycle
  useEffect(() => {
    rotor.value = withRepeat(withTiming(1, { duration: 120, easing: Easing.linear }), -1, false);
    mist.value = withRepeat(withTiming(1, { duration: 880, easing: Easing.linear }), -1, false);
    p.value = withTiming(1, { duration: 3400, easing: Easing.inOut(Easing.quad) }, (f) => {
      if (f && onDone) runOnJS(onDone)();
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const group = useAnimatedStyle(() => {
    const x = interpolate(p.value, [0, 1], [-150, W + 150]);
    const wave = Math.sin(p.value * Math.PI * 3);
    return { transform: [{ translateX: x }, { translateY: H * 0.34 + wave * 18 }, { rotate: `${wave * 5}deg` }] };
  });
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { zIndex: 80 }]}>
      <Animated.View style={[{ position: "absolute", width: 150, height: 100 }, group]}>
        {/* booms out to the rotors */}
        <View style={{ position: "absolute", left: 26, top: 36, width: 44, height: 5, backgroundColor: DRONE_DK, borderWidth: 1.5, borderColor: INK, borderRadius: 3, transformOrigin: "right center", transform: [{ rotate: "-20deg" }] }} />
        <View style={{ position: "absolute", left: 80, top: 36, width: 44, height: 5, backgroundColor: DRONE_DK, borderWidth: 1.5, borderColor: INK, borderRadius: 3, transformOrigin: "left center", transform: [{ rotate: "20deg" }] }} />
        {/* rotors (spinning blades + blur disc) */}
        <Rotor rotor={rotor} left={4} top={10} />
        <Rotor rotor={rotor} left={106} top={10} />
        {/* body pod */}
        <View style={{ position: "absolute", left: 45, top: 30, width: 60, height: 26, backgroundColor: DRONE, borderWidth: 3, borderColor: INK, borderRadius: 13 }}>
          <View style={{ position: "absolute", left: 8, top: 6, width: 13, height: 13, borderRadius: 7, backgroundColor: "#cfe8ff", borderWidth: 2, borderColor: INK }} />
          <View style={{ position: "absolute", right: 8, top: 8, width: 14, height: 9, borderRadius: 4, backgroundColor: GOLD, borderWidth: 1.5, borderColor: INK }} />
        </View>
        {/* spray tank under the body */}
        <View style={{ position: "absolute", left: 58, top: 52, width: 34, height: 14, backgroundColor: "rgba(127,208,240,0.45)", borderWidth: 2, borderColor: INK, borderBottomLeftRadius: 8, borderBottomRightRadius: 8 }} />
        {/* landing skids */}
        <View style={{ position: "absolute", left: 52, top: 64, width: 3, height: 14, backgroundColor: INK, transformOrigin: "top center", transform: [{ rotate: "13deg" }] }} />
        <View style={{ position: "absolute", left: 95, top: 64, width: 3, height: 14, backgroundColor: INK, transformOrigin: "top center", transform: [{ rotate: "-13deg" }] }} />
        <View style={{ position: "absolute", left: 44, top: 78, width: 64, height: 4, backgroundColor: INK, borderRadius: 2 }} />
        {/* nozzles + spray mist */}
        <View style={{ position: "absolute", left: 60, top: 64, width: 4, height: 6, backgroundColor: INK }} />
        <View style={{ position: "absolute", left: 86, top: 64, width: 4, height: 6, backgroundColor: INK }} />
        {Array.from({ length: 12 }).map((_, i) => (
          <Mist key={i} i={i} mist={mist} />
        ))}
      </Animated.View>
    </View>
  );
}
function Rotor({ rotor, left, top }: { rotor: SharedValue<number>; left: number; top: number }) {
  const spin = useAnimatedStyle(() => ({ transform: [{ rotate: `${rotor.value * 360}deg` }] }));
  return (
    <View style={{ position: "absolute", left, top, width: 40, height: 40, alignItems: "center", justifyContent: "center" }}>
      <View style={{ position: "absolute", width: 40, height: 12, borderRadius: 6, backgroundColor: "rgba(120,140,160,0.22)", borderWidth: 1, borderColor: "rgba(43,42,38,0.22)" }} />
      <Animated.View style={[{ width: 40, height: 40, alignItems: "center", justifyContent: "center" }, spin]}>
        <View style={{ position: "absolute", width: 40, height: 4, borderRadius: 2, backgroundColor: DRONE_DK, borderWidth: 1, borderColor: INK }} />
        <View style={{ position: "absolute", width: 4, height: 40, borderRadius: 2, backgroundColor: DRONE_DK, borderWidth: 1, borderColor: INK }} />
      </Animated.View>
      <View style={{ width: 9, height: 9, borderRadius: 5, backgroundColor: GOLD, borderWidth: 1.5, borderColor: INK }} />
    </View>
  );
}
function Mist({ i, mist }: { i: number; mist: SharedValue<number> }) {
  const col = i % 2 === 0 ? 60 : 86;
  const spread = ((i * 53) % 16) - 8;
  const style = useAnimatedStyle(() => {
    const t = (mist.value + i / 12) % 1;
    return { opacity: (1 - t) * 0.8, transform: [{ translateX: spread * t }, { translateY: t * 50 }, { scale: 0.5 + t * 0.9 }] };
  });
  return <Animated.View style={[{ position: "absolute", left: col, top: 70, width: 5, height: 5, borderRadius: 3, backgroundColor: MIST }, style]} />;
}

// ---- Farm windmill: lattice tower, the fan spins, head sways into the wind ----
const MILL_WOOD = "#9a7b4f";
const MILL_BLADE = "#eee6d2";
const MILL_N = 16;
export function Windmill({ onDone }: { onDone?: () => void }) {
  const enter = useSharedValue(0);
  const spin = useSharedValue(0);
  const sway = useSharedValue(0);
  useEffect(() => {
    enter.value = withTiming(1, { duration: 480, easing: Easing.out(Easing.back(1.3)) });
    spin.value = withRepeat(withTiming(1, { duration: 2600, easing: Easing.linear }), -1, false);
    sway.value = withRepeat(withSequence(withTiming(1, { duration: 1100 }), withTiming(-1, { duration: 1100 })), -1, true);
    const id = setTimeout(() => {
      enter.value = withTiming(0, { duration: 460 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2700);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const wrap = useAnimatedStyle(() => ({ opacity: Math.min(1, enter.value * 1.3), transform: [{ scale: 0.7 + 0.3 * Math.min(1, enter.value) }] }));
  const head = useAnimatedStyle(() => ({ transform: [{ rotate: `${sway.value * 2.5}deg` }] }));
  const blades = useAnimatedStyle(() => ({ transform: [{ rotate: `${spin.value * 360}deg` }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 170, height: 232 }, wrap]}>
        {/* lattice tower */}
        <View style={{ position: "absolute", bottom: 0, left: 50, width: 70, height: 150 }}>
          <View style={{ position: "absolute", bottom: 0, left: 4, width: 5, height: 150, backgroundColor: MILL_WOOD, borderWidth: 2, borderColor: INK, transformOrigin: "bottom center", transform: [{ rotate: "7deg" }] }} />
          <View style={{ position: "absolute", bottom: 0, right: 4, width: 5, height: 150, backgroundColor: MILL_WOOD, borderWidth: 2, borderColor: INK, transformOrigin: "bottom center", transform: [{ rotate: "-7deg" }] }} />
          {[16, 58, 100].map((b, i) => (
            <View key={i} style={{ position: "absolute", bottom: b, left: 9 + i * 4, width: 52 - i * 8, height: 3, backgroundColor: INK, transform: [{ rotate: i % 2 ? "7deg" : "-7deg" }] }} />
          ))}
        </View>
        {/* head: tail vane + spinning fan, sways into the wind */}
        <Animated.View style={[{ position: "absolute", bottom: 130, left: 35, width: 100, height: 100, alignItems: "center", justifyContent: "center", transformOrigin: "center bottom" }, head]}>
          {/* tail boom + vane */}
          <View style={{ position: "absolute", left: 50, top: 47, width: 34, height: 4, backgroundColor: INK }} />
          <View style={{ position: "absolute", left: 78, top: 38, width: 26, height: 22, backgroundColor: MILL_BLADE, borderWidth: 2, borderColor: INK, borderRadius: 4 }} />
          {/* fan of blades */}
          <Animated.View style={[{ position: "absolute", width: 92, height: 92, alignItems: "center", justifyContent: "center" }, blades]}>
            {Array.from({ length: MILL_N }).map((_, i) => (
              <View key={i} style={{ position: "absolute", width: 92, height: 92, alignItems: "center", transform: [{ rotate: `${i * (360 / MILL_N)}deg` }] }}>
                <View style={{ width: 7, height: 33, backgroundColor: MILL_BLADE, borderWidth: 1.5, borderColor: INK, borderRadius: 2, marginTop: 2, transform: [{ rotate: "13deg" }] }} />
              </View>
            ))}
            <View style={{ width: 15, height: 15, borderRadius: 8, backgroundColor: GOLD, borderWidth: 2.5, borderColor: INK }} />
          </Animated.View>
        </Animated.View>
      </Animated.View>
    </View>
  );
}

// ---- Rain cloud: drifts in, rains, a sprout perks up as it drinks ----
const CLOUD = "#eef1f5";
const CLOUD_DK = "#d4dae2";
export function RainCloud({ onDone }: { onDone?: () => void }) {
  const enter = useSharedValue(0);
  const drift = useSharedValue(0);
  const rain = useSharedValue(0);
  const grow = useSharedValue(0);
  const exit = useSharedValue(0);
  useEffect(() => {
    enter.value = withTiming(1, { duration: 520, easing: Easing.out(Easing.back(1.1)) });
    drift.value = withRepeat(withSequence(withTiming(1, { duration: 1300 }), withTiming(-1, { duration: 1300 })), -1, true);
    rain.value = withRepeat(withTiming(1, { duration: 720, easing: Easing.linear }), -1, false);
    grow.value = withDelay(420, withTiming(1, { duration: 2200, easing: Easing.out(Easing.cubic) }));
    const id = setTimeout(() => {
      exit.value = withTiming(1, { duration: 520 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 3000);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const scene = useAnimatedStyle(() => ({ opacity: Math.min(1, enter.value * 1.4) * (1 - exit.value) }));
  const cloud = useAnimatedStyle(() => ({ transform: [{ translateX: drift.value * 8 }, { translateY: (1 - Math.min(1, enter.value)) * -24 }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 200, height: 210 }, scene]}>
        {/* seedling drinking the rain */}
        <Seedling grow={grow} sway={drift} left={77} bottom={6} />

        {/* rain streaks falling from the cloud base */}
        {Array.from({ length: 11 }).map((_, i) => (
          <RainDrop key={i} i={i} rain={rain} />
        ))}

        {/* the cloud */}
        <Animated.View style={[{ position: "absolute", top: 6, left: 38, width: 124, height: 70 }, cloud]}>
          <View style={{ position: "absolute", left: 0, top: 26, width: 50, height: 44, borderRadius: 24, backgroundColor: CLOUD, borderWidth: 3, borderColor: INK }} />
          <View style={{ position: "absolute", left: 30, top: 4, width: 60, height: 58, borderRadius: 30, backgroundColor: CLOUD, borderWidth: 3, borderColor: INK }} />
          <View style={{ position: "absolute", left: 72, top: 22, width: 52, height: 46, borderRadius: 25, backgroundColor: CLOUD, borderWidth: 3, borderColor: INK }} />
          {/* flat-ish underbelly to hide the inner outlines */}
          <View style={{ position: "absolute", left: 8, top: 44, width: 108, height: 26, borderBottomLeftRadius: 20, borderBottomRightRadius: 20, backgroundColor: CLOUD_DK, borderWidth: 3, borderColor: INK, borderTopWidth: 0 }} />
        </Animated.View>
      </Animated.View>
    </View>
  );
}
function RainDrop({ i, rain }: { i: number; rain: SharedValue<number> }) {
  const x = 44 + (i % 6) * 20 + (i > 5 ? 10 : 0);
  const style = useAnimatedStyle(() => {
    const t = (rain.value + i / 11) % 1;
    return { opacity: t < 0.12 ? t / 0.12 : t > 0.9 ? (1 - t) / 0.1 : 0.95, transform: [{ translateX: x }, { translateY: 70 + t * 96 }, { scaleY: 1.4 }] };
  });
  return <Animated.View style={[{ position: "absolute", top: 0, left: 0, width: 4, height: 12, borderRadius: 2, backgroundColor: WATER, borderWidth: 1, borderColor: WATER_DK }, style]} />;
}

// ---- Hen [PARKED, not in pool]: bobs, marches in place, and pecks at the grain ----
const HEN = "#fbf3e2";
const HEN_DK = "#ecdcc0";
const COMB = "#d6473c";
const BEAK = "#e8a32b";
export function Hen({ onDone }: { onDone?: () => void }) {
  const enter = useSharedValue(0);
  const peck = useSharedValue(0); // head dip to the ground
  const step = useSharedValue(0); // marching legs + body bob
  useEffect(() => {
    enter.value = withTiming(1, { duration: 440, easing: Easing.out(Easing.back(1.4)) });
    peck.value = withRepeat(
      withSequence(
        withTiming(0, { duration: 480 }),
        withTiming(1, { duration: 150, easing: Easing.in(Easing.quad) }),
        withTiming(0, { duration: 240, easing: Easing.out(Easing.quad) }),
      ),
      -1,
      false,
    );
    step.value = withRepeat(withTiming(1, { duration: 250, easing: Easing.inOut(Easing.quad) }), -1, true);
    const id = setTimeout(() => {
      enter.value = withTiming(0, { duration: 420 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 3000);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const wrap = useAnimatedStyle(() => ({ opacity: Math.min(1, enter.value * 1.4), transform: [{ scale: 0.7 + 0.3 * Math.min(1, enter.value) }] }));
  const body = useAnimatedStyle(() => ({ transform: [{ translateY: Math.sin(step.value * Math.PI * 2) * 1.6 }] }));
  const headG = useAnimatedStyle(() => ({ transform: [{ rotate: `${peck.value * 58}deg` }] }));
  const legL = useAnimatedStyle(() => ({ transform: [{ translateY: step.value < 0.5 ? -3 : 0 }] }));
  const legR = useAnimatedStyle(() => ({ transform: [{ translateY: step.value < 0.5 ? 0 : -3 }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 180, height: 150 }, wrap]}>
        {/* grain on the ground */}
        {[110, 122, 132, 118].map((gx, i) => (
          <View key={i} style={{ position: "absolute", bottom: 6 + (i % 2) * 3, left: gx, width: 5, height: 5, borderRadius: 2, backgroundColor: BEAK, borderWidth: 1, borderColor: INK }} />
        ))}

        {/* legs (marching) */}
        <Animated.View style={[{ position: "absolute", bottom: 4, left: 68, alignItems: "center" }, legL]}>
          <View style={{ width: 3, height: 22, backgroundColor: BEAK, borderWidth: 1, borderColor: INK }} />
          <View style={{ width: 14, height: 3, backgroundColor: BEAK, borderWidth: 1, borderColor: INK }} />
        </Animated.View>
        <Animated.View style={[{ position: "absolute", bottom: 4, left: 86, alignItems: "center" }, legR]}>
          <View style={{ width: 3, height: 22, backgroundColor: BEAK, borderWidth: 1, borderColor: INK }} />
          <View style={{ width: 14, height: 3, backgroundColor: BEAK, borderWidth: 1, borderColor: INK }} />
        </Animated.View>

        {/* body group (bobs) */}
        <Animated.View style={[{ position: "absolute", bottom: 24, left: 36, width: 110, height: 96 }, body]}>
          {/* tail feathers */}
          <View style={{ position: "absolute", bottom: 28, left: 0, width: 30, height: 16, backgroundColor: HEN_DK, borderWidth: 2.5, borderColor: INK, borderTopLeftRadius: 14, borderBottomLeftRadius: 6, transformOrigin: "right center", transform: [{ rotate: "24deg" }] }} />
          <View style={{ position: "absolute", bottom: 34, left: 2, width: 26, height: 13, backgroundColor: HEN, borderWidth: 2.5, borderColor: INK, borderTopLeftRadius: 12, transformOrigin: "right center", transform: [{ rotate: "40deg" }] }} />
          {/* body */}
          <View style={{ position: "absolute", bottom: 4, left: 18, width: 76, height: 56, borderRadius: 28, backgroundColor: HEN, borderWidth: 3, borderColor: INK }} />
          {/* wing */}
          <View style={{ position: "absolute", bottom: 16, left: 34, width: 40, height: 30, borderRadius: 16, borderTopRightRadius: 4, backgroundColor: HEN_DK, borderWidth: 2.5, borderColor: INK }} />

          {/* head + neck group, pivots at the shoulder to peck */}
          <Animated.View style={[{ position: "absolute", bottom: 34, left: 74, width: 34, height: 52, transformOrigin: "left bottom" }, headG]}>
            {/* neck */}
            <View style={{ position: "absolute", bottom: 0, left: 2, width: 13, height: 26, backgroundColor: HEN, borderWidth: 2.5, borderColor: INK, borderRadius: 6 }} />
            {/* head */}
            <View style={{ position: "absolute", bottom: 20, left: 0, width: 26, height: 24, borderRadius: 13, backgroundColor: HEN, borderWidth: 3, borderColor: INK }} />
            {/* comb */}
            <View style={{ position: "absolute", bottom: 42, left: 4, width: 8, height: 8, borderRadius: 4, backgroundColor: COMB, borderWidth: 1.5, borderColor: INK }} />
            <View style={{ position: "absolute", bottom: 44, left: 11, width: 9, height: 9, borderRadius: 5, backgroundColor: COMB, borderWidth: 1.5, borderColor: INK }} />
            {/* eye */}
            <View style={{ position: "absolute", bottom: 32, left: 14, width: 4, height: 4, borderRadius: 2, backgroundColor: INK }} />
            {/* beak */}
            <View style={{ position: "absolute", bottom: 26, left: 22, width: 11, height: 7, backgroundColor: BEAK, borderWidth: 1.5, borderColor: INK, borderTopRightRadius: 3, borderBottomRightRadius: 5 }} />
            {/* wattle */}
            <View style={{ position: "absolute", bottom: 18, left: 19, width: 7, height: 9, borderRadius: 3, backgroundColor: COMB, borderWidth: 1.5, borderColor: INK }} />
          </Animated.View>
        </Animated.View>
      </Animated.View>
    </View>
  );
}

// ---- Ladybug: scuttles across, pops its shell open and flutters mid-way ----
const LADY = "#d6473c";
const LADY_DK = "#b8392f";
export function Ladybug({ onDone }: { onDone?: () => void }) {
  const p = useSharedValue(0); // crawl across
  const legs = useSharedValue(0); // scuttle
  useEffect(() => {
    legs.value = withRepeat(withTiming(1, { duration: 150, easing: Easing.inOut(Easing.quad) }), -1, true);
    p.value = withTiming(1, { duration: 3600, easing: Easing.inOut(Easing.quad) }, (f) => {
      if (f && onDone) runOnJS(onDone)();
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const group = useAnimatedStyle(() => {
    const x = interpolate(p.value, [0, 1], [-90, W + 90]);
    const bob = Math.sin(p.value * Math.PI * 16) * 2.5;
    return { transform: [{ translateX: x }, { translateY: H * 0.55 + bob }, { rotate: `${Math.sin(p.value * Math.PI * 8) * 3}deg` }] };
  });
  // elytra open + flutter during the middle of the crossing
  const lShell = useAnimatedStyle(() => {
    const o = openAmt(p.value);
    return { transform: [{ rotate: `${-o * 58}deg` }] };
  });
  const rShell = useAnimatedStyle(() => {
    const o = openAmt(p.value);
    return { transform: [{ rotate: `${o * 58}deg` }] };
  });
  const flutter = useAnimatedStyle(() => {
    const o = openAmt(p.value);
    const f = 0.55 + 0.45 * Math.sin(legs.value * Math.PI * 2);
    return { opacity: o, transform: [{ scaleY: o * f }] };
  });
  const lLegs = useAnimatedStyle(() => ({ transform: [{ rotate: `${(legs.value - 0.5) * 30}deg` }] }));
  const rLegs = useAnimatedStyle(() => ({ transform: [{ rotate: `${(0.5 - legs.value) * 30}deg` }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { zIndex: 80 }]}>
      <Animated.View style={[{ position: "absolute", width: 46, height: 58 }, group]}>
        {/* legs, 3 per side, sticking out and scuttling */}
        <Animated.View style={[{ position: "absolute", left: 0, top: 22, width: 16, height: 26, transformOrigin: "right top" }, lLegs]}>
          {[0, 9, 18].map((ly) => (
            <View key={ly} style={{ position: "absolute", right: 0, top: ly, width: 16, height: 2.5, borderRadius: 2, backgroundColor: INK, transformOrigin: "right center", transform: [{ rotate: "-20deg" }] }} />
          ))}
        </Animated.View>
        <Animated.View style={[{ position: "absolute", left: 30, top: 22, width: 16, height: 26, transformOrigin: "left top" }, rLegs]}>
          {[0, 9, 18].map((ly) => (
            <View key={ly} style={{ position: "absolute", left: 0, top: ly, width: 16, height: 2.5, borderRadius: 2, backgroundColor: INK, transformOrigin: "left center", transform: [{ rotate: "20deg" }] }} />
          ))}
        </Animated.View>

        {/* translucent underwings (revealed when the shell opens) */}
        <Animated.View style={[{ position: "absolute", left: 5, top: 18, width: 17, height: 34, borderRadius: 10, backgroundColor: WING, borderWidth: 1, borderColor: "rgba(43,42,38,0.4)", transformOrigin: "right top" }, flutter]} />
        <Animated.View style={[{ position: "absolute", left: 24, top: 18, width: 17, height: 34, borderRadius: 10, backgroundColor: WING, borderWidth: 1, borderColor: "rgba(43,42,38,0.4)", transformOrigin: "left top" }, flutter]} />

        {/* antennae reach up from the head */}
        <View style={{ position: "absolute", left: 16, top: 0, width: 2, height: 9, borderRadius: 1, backgroundColor: INK, transformOrigin: "bottom center", transform: [{ rotate: "-26deg" }] }} />
        <View style={{ position: "absolute", left: 28, top: 0, width: 2, height: 9, borderRadius: 1, backgroundColor: INK, transformOrigin: "bottom center", transform: [{ rotate: "26deg" }] }} />

        {/* head at the top, centred on the seam (drawn before the shell so it overlaps) */}
        <View style={{ position: "absolute", left: 12, top: 4, width: 22, height: 16, backgroundColor: "#23221f", borderWidth: 2, borderColor: INK, borderTopLeftRadius: 11, borderTopRightRadius: 11, borderBottomLeftRadius: 5, borderBottomRightRadius: 5 }}>
          <View style={{ position: "absolute", left: 4, top: 6, width: 4, height: 4, borderRadius: 2, backgroundColor: PAPER }} />
          <View style={{ position: "absolute", right: 4, top: 6, width: 4, height: 4, borderRadius: 2, backgroundColor: PAPER }} />
        </View>

        {/* shell halves meet at the vertical seam under the head, open outward */}
        <Animated.View style={[{ position: "absolute", left: 3, top: 14, width: 20, height: 40, backgroundColor: LADY, borderWidth: 2.5, borderColor: INK, borderTopLeftRadius: 18, borderBottomLeftRadius: 18, borderTopRightRadius: 4, borderBottomRightRadius: 4, transformOrigin: "right center" }, lShell]}>
          <View style={{ position: "absolute", left: 4, top: 8, width: 5, height: 5, borderRadius: 3, backgroundColor: INK }} />
          <View style={{ position: "absolute", left: 8, top: 20, width: 5, height: 5, borderRadius: 3, backgroundColor: INK }} />
          <View style={{ position: "absolute", left: 3, top: 30, width: 4, height: 4, borderRadius: 2, backgroundColor: INK }} />
        </Animated.View>
        <Animated.View style={[{ position: "absolute", left: 23, top: 14, width: 20, height: 40, backgroundColor: LADY_DK, borderWidth: 2.5, borderColor: INK, borderTopRightRadius: 18, borderBottomRightRadius: 18, borderTopLeftRadius: 4, borderBottomLeftRadius: 4, transformOrigin: "left center" }, rShell]}>
          <View style={{ position: "absolute", right: 4, top: 8, width: 5, height: 5, borderRadius: 3, backgroundColor: INK }} />
          <View style={{ position: "absolute", right: 8, top: 20, width: 5, height: 5, borderRadius: 3, backgroundColor: INK }} />
          <View style={{ position: "absolute", right: 3, top: 30, width: 4, height: 4, borderRadius: 2, backgroundColor: INK }} />
        </Animated.View>
      </Animated.View>
    </View>
  );
}
function openAmt(v: number) {
  "worklet";
  const a = (v - 0.4) / 0.22;
  if (a <= 0 || a >= 1) return 0;
  return Math.sin(a * Math.PI);
}

// ---- Chick [PARKED, not in pool]: the egg wobbles, cracks open, and a chick pops out chirping ----
const EGG = "#fdf6e9";
const EGG_DK = "#e6d8bd";
const CHICK = "#f6c945";
const CHICK_DK = "#e7a72b";
export function Chick({ onDone }: { onDone?: () => void }) {
  const wob = useSharedValue(0); // egg rocks before it cracks
  const crack = useSharedValue(0); // top of the shell flies off
  const pop = useSharedValue(0); // chick rises out
  const flap = useSharedValue(0); // wing flap + happy bob
  const exit = useSharedValue(0);
  useEffect(() => {
    wob.value = withSequence(withRepeat(withSequence(withTiming(1, { duration: 120 }), withTiming(-1, { duration: 120 })), 4, true), withTiming(0, { duration: 90 }));
    crack.value = withDelay(880, withTiming(1, { duration: 360, easing: Easing.out(Easing.quad) }));
    pop.value = withDelay(1020, withTiming(1, { duration: 540, easing: Easing.out(Easing.back(2)) }));
    flap.value = withDelay(1200, withRepeat(withTiming(1, { duration: 170, easing: Easing.inOut(Easing.quad) }), -1, true));
    const id = setTimeout(() => {
      exit.value = withTiming(1, { duration: 460 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2900);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const scene = useAnimatedStyle(() => ({ opacity: 1 - exit.value }));
  const egg = useAnimatedStyle(() => ({ transform: [{ rotate: `${wob.value * 7}deg` }] }));
  const cap = useAnimatedStyle(() => ({ opacity: 1 - crack.value, transform: [{ translateX: crack.value * 16 }, { translateY: -crack.value * 30 }, { rotate: `${crack.value * 38}deg` }] }));
  const chick = useAnimatedStyle(() => {
    const p = Math.min(1, pop.value);
    const bob = Math.sin(flap.value * Math.PI * 2) * 2;
    return { opacity: Math.min(1, pop.value * 2), transform: [{ translateY: -pop.value * 28 + bob }, { scale: 0.5 + 0.5 * p }] };
  });
  const lWing = useAnimatedStyle(() => ({ transform: [{ rotate: `${-18 - flap.value * 34}deg` }] }));
  const rWing = useAnimatedStyle(() => ({ transform: [{ rotate: `${18 + flap.value * 34}deg` }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 130, height: 150, alignItems: "center", justifyContent: "flex-end" }, scene]}>
        <Animated.View style={[{ width: 96, height: 120, alignItems: "center", justifyContent: "flex-end", transformOrigin: "center bottom" }, egg]}>
          {/* chick rising out of the shell */}
          <Animated.View style={[{ position: "absolute", bottom: 34, width: 60, height: 64, alignItems: "center" }, chick]}>
            <Animated.View style={[{ position: "absolute", left: -1, top: 26, width: 17, height: 13, borderRadius: 7, backgroundColor: CHICK, borderWidth: 2, borderColor: INK, transformOrigin: "right center" }, lWing]} />
            <Animated.View style={[{ position: "absolute", right: -1, top: 26, width: 17, height: 13, borderRadius: 7, backgroundColor: CHICK, borderWidth: 2, borderColor: INK, transformOrigin: "left center" }, rWing]} />
            <View style={{ position: "absolute", top: 12, width: 48, height: 46, borderRadius: 23, backgroundColor: CHICK, borderWidth: 3, borderColor: INK }} />
            <View style={{ position: "absolute", top: 0, left: 22, width: 3, height: 10, backgroundColor: CHICK_DK, borderRadius: 2, transform: [{ rotate: "-14deg" }] }} />
            <View style={{ position: "absolute", top: -1, left: 28, width: 3, height: 11, backgroundColor: CHICK_DK, borderRadius: 2 }} />
            <View style={{ position: "absolute", top: 22, left: 15, width: 5, height: 5, borderRadius: 3, backgroundColor: INK }} />
            <View style={{ position: "absolute", top: 22, right: 15, width: 5, height: 5, borderRadius: 3, backgroundColor: INK }} />
            <View style={{ position: "absolute", top: 29, left: 26, width: 9, height: 8, backgroundColor: CHICK_DK, borderWidth: 1.5, borderColor: INK, transform: [{ rotate: "45deg" }] }} />
          </Animated.View>
          {/* bottom half of the shell, a little cup with cracked teeth */}
          <View style={{ position: "absolute", bottom: 6, width: 80, height: 46, backgroundColor: EGG, borderWidth: 3, borderColor: INK, borderBottomLeftRadius: 40, borderBottomRightRadius: 40, borderTopLeftRadius: 12, borderTopRightRadius: 12 }}>
            <View style={{ position: "absolute", left: 16, bottom: 8, width: 11, height: 11, borderRadius: 6, backgroundColor: EGG_DK }} />
            <View style={{ position: "absolute", right: 20, bottom: 14, width: 7, height: 7, borderRadius: 4, backgroundColor: EGG_DK }} />
          </View>
          {[10, 30, 50, 64].map((tx, i) => (
            <View key={i} style={{ position: "absolute", bottom: 46, left: tx, width: 12, height: 12, backgroundColor: EGG, borderWidth: 3, borderColor: INK, transform: [{ rotate: "45deg" }] }} />
          ))}
          {/* top cap of the shell that flies off */}
          <Animated.View style={[{ position: "absolute", bottom: 52, width: 78, height: 40, alignItems: "center", transformOrigin: "center bottom" }, cap]}>
            <View style={{ width: 78, height: 52, backgroundColor: EGG, borderWidth: 3, borderColor: INK, borderTopLeftRadius: 40, borderTopRightRadius: 40, borderBottomLeftRadius: 8, borderBottomRightRadius: 8 }} />
            {[6, 26, 46, 60].map((tx, i) => (
              <View key={i} style={{ position: "absolute", bottom: -7, left: tx, width: 12, height: 12, backgroundColor: EGG, borderWidth: 3, borderColor: INK, transform: [{ rotate: "45deg" }] }} />
            ))}
          </Animated.View>
        </Animated.View>
      </Animated.View>
    </View>
  );
}

// ---- Snail: glides across with a spiral shell and bobbing eye-stalks ----
const SNAIL_FOOT = "#d6a866";
const SNAIL_FOOT_DK = "#bd8e4d";
const SNAIL_SHELL = "#caa15a";
const SNAIL_SHELL_DK = "#a9803f";
export function Snail({ onDone }: { onDone?: () => void }) {
  const p = useSharedValue(0); // glide across
  const pulse = useSharedValue(0); // foot inches + eye-stalk bob
  useEffect(() => {
    pulse.value = withRepeat(withSequence(withTiming(1, { duration: 520 }), withTiming(0, { duration: 520 })), -1, true);
    p.value = withTiming(1, { duration: 4400, easing: Easing.inOut(Easing.quad) }, (f) => {
      if (f && onDone) runOnJS(onDone)();
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const group = useAnimatedStyle(() => {
    const x = interpolate(p.value, [0, 1], [-100, W + 100]);
    return { transform: [{ translateX: x }, { translateY: H * 0.6 + Math.sin(p.value * Math.PI * 22) * 1.5 }] };
  });
  const foot = useAnimatedStyle(() => ({ transform: [{ scaleX: 1 + pulse.value * 0.05 }] }));
  const stalkL = useAnimatedStyle(() => ({ transform: [{ rotate: `${-12 + pulse.value * 8}deg` }] }));
  const stalkR = useAnimatedStyle(() => ({ transform: [{ rotate: `${-2 + pulse.value * 8}deg` }] }));
  const trail = useAnimatedStyle(() => ({ opacity: 0.3 + pulse.value * 0.15 }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { zIndex: 80 }]}>
      <Animated.View style={[{ position: "absolute", width: 78, height: 56 }, group]}>
        {/* slime trail */}
        <Animated.View style={[{ position: "absolute", left: -34, bottom: 2, width: 44, height: 3, borderRadius: 2, backgroundColor: "rgba(150,200,210,0.7)" }, trail]} />
        {/* foot */}
        <Animated.View style={[{ position: "absolute", left: 2, bottom: 2, width: 64, height: 16, transformOrigin: "left center" }, foot]}>
          <View style={{ position: "absolute", left: 0, bottom: 0, width: 64, height: 14, backgroundColor: SNAIL_FOOT, borderWidth: 2.5, borderColor: INK, borderTopLeftRadius: 6, borderBottomLeftRadius: 9, borderTopRightRadius: 14, borderBottomRightRadius: 9 }} />
          <View style={{ position: "absolute", left: 4, bottom: 0, width: 56, height: 4, backgroundColor: SNAIL_FOOT_DK, opacity: 0.5, borderRadius: 2 }} />
        </Animated.View>
        {/* head rising at the front */}
        <View style={{ position: "absolute", left: 48, bottom: 8, width: 22, height: 22, backgroundColor: SNAIL_FOOT, borderWidth: 2.5, borderColor: INK, borderTopLeftRadius: 10, borderTopRightRadius: 14, borderBottomRightRadius: 12, borderBottomLeftRadius: 4 }} />
        {/* eye-stalks */}
        <Animated.View style={[{ position: "absolute", left: 58, bottom: 26, width: 4, height: 18, transformOrigin: "bottom center" }, stalkR]}>
          <View style={{ position: "absolute", bottom: 0, left: 1, width: 2.5, height: 16, backgroundColor: SNAIL_FOOT, borderWidth: 1, borderColor: INK }} />
          <View style={{ position: "absolute", top: 0, left: -1, width: 7, height: 7, borderRadius: 4, backgroundColor: PAPER, borderWidth: 1.5, borderColor: INK }}>
            <View style={{ position: "absolute", top: 1.5, left: 2, width: 2.5, height: 2.5, borderRadius: 2, backgroundColor: INK }} />
          </View>
        </Animated.View>
        <Animated.View style={[{ position: "absolute", left: 50, bottom: 26, width: 4, height: 15, transformOrigin: "bottom center" }, stalkL]}>
          <View style={{ position: "absolute", bottom: 0, left: 1, width: 2.5, height: 13, backgroundColor: SNAIL_FOOT, borderWidth: 1, borderColor: INK }} />
          <View style={{ position: "absolute", top: 0, left: -1, width: 6, height: 6, borderRadius: 3, backgroundColor: PAPER, borderWidth: 1.5, borderColor: INK }} />
        </Animated.View>
        {/* spiral shell on the back */}
        <View style={{ position: "absolute", left: 4, bottom: 8, width: 40, height: 40, borderRadius: 20, backgroundColor: SNAIL_SHELL, borderWidth: 3, borderColor: INK, alignItems: "center", justifyContent: "center" }}>
          <View style={{ position: "absolute", width: 28, height: 28, borderRadius: 14, borderWidth: 2.5, borderColor: SNAIL_SHELL_DK }} />
          <View style={{ position: "absolute", width: 16, height: 16, borderRadius: 8, borderWidth: 2.5, borderColor: INK }} />
          <View style={{ width: 5, height: 5, borderRadius: 3, backgroundColor: SNAIL_SHELL_DK }} />
        </View>
      </Animated.View>
    </View>
  );
}

// ---- Sheep [PARKED, not in pool]: a fluffy sheep bounces across the field ----
const WOOL = "#fbfaf6";
const WOOL_DK = "#e8e5dc";
const SHEEP_FACE = "#3a3733";
export function Sheep({ onDone }: { onDone?: () => void }) {
  const p = useSharedValue(0); // travel across
  const hop = useSharedValue(0); // bounce
  useEffect(() => {
    hop.value = withRepeat(withTiming(1, { duration: 460, easing: Easing.inOut(Easing.quad) }), -1, false);
    p.value = withTiming(1, { duration: 3400, easing: Easing.inOut(Easing.quad) }, (f) => {
      if (f && onDone) runOnJS(onDone)();
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const group = useAnimatedStyle(() => {
    const x = interpolate(p.value, [0, 1], [-110, W + 110]);
    const up = Math.abs(Math.sin(hop.value * Math.PI));
    return { transform: [{ translateX: x }, { translateY: H * 0.52 - up * 26 }] };
  });
  const squash = useAnimatedStyle(() => {
    const up = Math.abs(Math.sin(hop.value * Math.PI));
    return { transform: [{ scaleX: 1 + (1 - up) * 0.06 }, { scaleY: 1 - (1 - up) * 0.06 }] };
  });
  const legF = useAnimatedStyle(() => ({ transform: [{ rotate: `${Math.sin(hop.value * Math.PI) * 26 - 6}deg` }] }));
  const legB = useAnimatedStyle(() => ({ transform: [{ rotate: `${-Math.sin(hop.value * Math.PI) * 26 + 6}deg` }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { zIndex: 80 }]}>
      <Animated.View style={[{ position: "absolute", width: 100, height: 80 }, group]}>
        {/* legs */}
        <Animated.View style={[{ position: "absolute", left: 30, bottom: 0, width: 6, height: 22, backgroundColor: SHEEP_FACE, borderWidth: 2, borderColor: INK, borderRadius: 3, transformOrigin: "top center" }, legB]} />
        <Animated.View style={[{ position: "absolute", left: 56, bottom: 0, width: 6, height: 22, backgroundColor: SHEEP_FACE, borderWidth: 2, borderColor: INK, borderRadius: 3, transformOrigin: "top center" }, legF]} />
        {/* wool body */}
        <Animated.View style={[{ position: "absolute", left: 14, bottom: 16, width: 66, height: 50, transformOrigin: "center bottom" }, squash]}>
          <View style={{ position: "absolute", left: 4, top: 8, width: 58, height: 40, borderRadius: 22, backgroundColor: WOOL, borderWidth: 3, borderColor: INK }} />
          <View style={{ position: "absolute", left: 2, top: 10, width: 22, height: 22, borderRadius: 11, backgroundColor: WOOL, borderWidth: 2.5, borderColor: INK }} />
          <View style={{ position: "absolute", left: 16, top: 0, width: 26, height: 26, borderRadius: 13, backgroundColor: WOOL, borderWidth: 2.5, borderColor: INK }} />
          <View style={{ position: "absolute", left: 36, top: 2, width: 24, height: 24, borderRadius: 12, backgroundColor: WOOL, borderWidth: 2.5, borderColor: INK }} />
          <View style={{ position: "absolute", left: 44, top: 14, width: 20, height: 20, borderRadius: 10, backgroundColor: WOOL, borderWidth: 2.5, borderColor: INK }} />
        </Animated.View>
        {/* head at the front */}
        <View style={{ position: "absolute", left: 66, bottom: 18, width: 28, height: 30, borderRadius: 13, backgroundColor: SHEEP_FACE, borderWidth: 3, borderColor: INK }}>
          <View style={{ position: "absolute", left: -5, top: 6, width: 12, height: 9, borderRadius: 5, backgroundColor: SHEEP_FACE, borderWidth: 2, borderColor: INK, transform: [{ rotate: "-30deg" }] }} />
          <View style={{ position: "absolute", left: 8, top: 12, width: 4, height: 4, borderRadius: 2, backgroundColor: PAPER }} />
          <View style={{ position: "absolute", left: 17, top: 12, width: 4, height: 4, borderRadius: 2, backgroundColor: PAPER }} />
        </View>
      </Animated.View>
    </View>
  );
}

// ---- Fireflies [PARKED, not in pool]: glowing dots drift and blink at dusk ----
const FIREFLY = "#f4e87a";
const FIREFLY_GLOW = "rgba(214,224,120,0.45)";
export function Fireflies({ onDone }: { onDone?: () => void }) {
  const fade = useSharedValue(0);
  useEffect(() => {
    fade.value = withSequence(withTiming(1, { duration: 620 }), withDelay(2200, withTiming(0, { duration: 760 })));
    const id = setTimeout(() => onDone?.(), 3700);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { zIndex: 80 }]}>
      {Array.from({ length: 10 }).map((_, i) => (
        <Firefly key={i} i={i} fade={fade} />
      ))}
    </View>
  );
}
function Firefly({ i, fade }: { i: number; fade: SharedValue<number> }) {
  const t = useSharedValue(0);
  useEffect(() => {
    t.value = withRepeat(withTiming(1, { duration: 2400 + (i % 5) * 480, easing: Easing.linear }), -1, false);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const baseX = W * (0.12 + ((i * 0.157) % 0.76));
  const baseY = H * (0.28 + ((i * 0.123) % 0.4));
  const blinkFreq = 1.4 + (i % 4) * 0.5;
  const style = useAnimatedStyle(() => {
    const wx = Math.sin(t.value * Math.PI * 2 + i) * 28;
    const wy = Math.cos(t.value * Math.PI * 1.6 + i * 1.3) * 24;
    const s = Math.sin(t.value * Math.PI * 2 * blinkFreq + i);
    const blink = 0.15 + 0.85 * s * s;
    return { opacity: blink * fade.value, transform: [{ translateX: baseX + wx }, { translateY: baseY + wy }] };
  });
  return (
    <Animated.View style={[{ position: "absolute", left: 0, top: 0, width: 20, height: 20, alignItems: "center", justifyContent: "center" }, style]}>
      <View style={{ position: "absolute", width: 20, height: 20, borderRadius: 10, backgroundColor: FIREFLY_GLOW }} />
      <View style={{ width: 7, height: 7, borderRadius: 4, backgroundColor: FIREFLY, borderWidth: 1, borderColor: "rgba(120,110,40,0.5)" }} />
    </Animated.View>
  );
}

// ---- Rainbow [PARKED, not in pool]: arcs in after the rain, with little clouds and a sparkle ----
const RAINBOW = ["#e0584b", "#e89a3c", "#f1c84b", "#5fb85a", "#4a8fd4", "#7a5fb8"];
const RB_OUTER = 94;
const RB_BAND = 11;
export function Rainbow({ onDone }: { onDone?: () => void }) {
  const draw = useSharedValue(0);
  const spark = useSharedValue(0);
  const exit = useSharedValue(0);
  useEffect(() => {
    draw.value = withTiming(1, { duration: 720, easing: Easing.out(Easing.back(1.3)) });
    spark.value = withRepeat(withTiming(1, { duration: 900, easing: Easing.linear }), -1, false);
    const id = setTimeout(() => {
      exit.value = withTiming(1, { duration: 620 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2700);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const wrap = useAnimatedStyle(() => ({ opacity: Math.min(1, draw.value * 1.5) * (1 - exit.value), transform: [{ scale: 0.55 + 0.45 * Math.min(1, draw.value) }] }));
  const sparkle = useAnimatedStyle(() => ({ opacity: 0.4 + 0.6 * Math.abs(Math.sin(spark.value * Math.PI)), transform: [{ rotate: `${spark.value * 90}deg` }, { scale: 0.7 + 0.3 * Math.abs(Math.sin(spark.value * Math.PI)) }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: RB_OUTER * 2, height: RB_OUTER + 18, alignItems: "center" }, wrap]}>
        {/* concentric arcs, clipped to the top half */}
        <View style={{ width: RB_OUTER * 2, height: RB_OUTER, overflow: "hidden" }}>
          {RAINBOW.map((c, i) => {
            const r = RB_OUTER - i * RB_BAND;
            return <View key={i} style={{ position: "absolute", top: RB_OUTER - r, left: RB_OUTER - r, width: r * 2, height: r * 2, borderRadius: r, borderWidth: RB_BAND, borderColor: c }} />;
          })}
        </View>
        {/* little clouds at the feet */}
        <Cloudlet style={{ position: "absolute", bottom: 0, left: -10 }} />
        <Cloudlet style={{ position: "absolute", bottom: 0, right: -10 }} />
        {/* sparkle near the crest */}
        <Animated.View style={[{ position: "absolute", top: 2, left: RB_OUTER + 30, width: 18, height: 18, alignItems: "center", justifyContent: "center" }, sparkle]}>
          <View style={{ position: "absolute", width: 3, height: 18, borderRadius: 2, backgroundColor: "#fff7d6" }} />
          <View style={{ position: "absolute", width: 18, height: 3, borderRadius: 2, backgroundColor: "#fff7d6" }} />
        </Animated.View>
      </Animated.View>
    </View>
  );
}
function Cloudlet({ style }: { style: object }) {
  return (
    <View style={[{ width: 46, height: 26 }, style]}>
      <View style={{ position: "absolute", left: 0, top: 8, width: 26, height: 18, borderRadius: 10, backgroundColor: CLOUD, borderWidth: 2.5, borderColor: INK }} />
      <View style={{ position: "absolute", left: 14, top: 0, width: 26, height: 24, borderRadius: 12, backgroundColor: CLOUD, borderWidth: 2.5, borderColor: INK }} />
      <View style={{ position: "absolute", left: 6, top: 12, width: 38, height: 14, borderRadius: 7, backgroundColor: CLOUD, borderTopWidth: 0, borderWidth: 2.5, borderColor: INK }} />
    </View>
  );
}

// ---- Dragonfly: darts and hovers, wings a blur ----
const DFLY = "#2f9e8f";
const DFLY_DK = "#1f7e72";
const DWING = "rgba(196,232,236,0.72)";
export function Dragonfly({ onDone }: { onDone?: () => void }) {
  const p = useSharedValue(0); // dart across
  const flap = useSharedValue(0); // fast wings
  useEffect(() => {
    flap.value = withRepeat(withTiming(1, { duration: 70, easing: Easing.inOut(Easing.quad) }), -1, true);
    p.value = withTiming(1, { duration: 3200, easing: Easing.inOut(Easing.cubic) }, (f) => {
      if (f && onDone) runOnJS(onDone)();
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const group = useAnimatedStyle(() => {
    const x = interpolate(p.value, [0, 1], [-90, W + 90]);
    const dart = Math.sin(p.value * Math.PI * 7);
    const y = H * 0.4 + dart * 26 + Math.sin(p.value * Math.PI * 2) * 44;
    return { transform: [{ translateX: x }, { translateY: y }, { rotate: `${Math.cos(p.value * Math.PI * 7) * 9}deg` }] };
  });
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { zIndex: 80 }]}>
      <Animated.View style={[{ position: "absolute", width: 92, height: 54 }, group]}>
        {/* wings: two long, narrow pairs sweeping back, shimmering as they beat */}
        <DragonWing deg={-30} flap={flap} phase={0} />
        <DragonWing deg={-54} flap={flap} phase={1} />
        <DragonWing deg={30} flap={flap} phase={1} />
        <DragonWing deg={54} flap={flap} phase={0} />
        {/* long abdomen */}
        <View style={{ position: "absolute", left: 2, top: 22, width: 56, height: 9, backgroundColor: DFLY, borderWidth: 2, borderColor: INK, borderRadius: 5 }} />
        <View style={{ position: "absolute", left: 12, top: 24, width: 2, height: 5, backgroundColor: DFLY_DK }} />
        <View style={{ position: "absolute", left: 22, top: 24, width: 2, height: 5, backgroundColor: DFLY_DK }} />
        <View style={{ position: "absolute", left: 32, top: 24, width: 2, height: 5, backgroundColor: DFLY_DK }} />
        {/* thorax */}
        <View style={{ position: "absolute", left: 54, top: 18, width: 18, height: 17, borderRadius: 8, backgroundColor: DFLY_DK, borderWidth: 2, borderColor: INK }} />
        {/* head + big eyes */}
        <View style={{ position: "absolute", left: 70, top: 17, width: 16, height: 18, borderRadius: 8, backgroundColor: DFLY, borderWidth: 2, borderColor: INK }} />
        <View style={{ position: "absolute", left: 78, top: 16, width: 9, height: 9, borderRadius: 5, backgroundColor: "#1b1b1b", borderWidth: 1.5, borderColor: INK }} />
        <View style={{ position: "absolute", left: 78, top: 25, width: 9, height: 9, borderRadius: 5, backgroundColor: "#1b1b1b", borderWidth: 1.5, borderColor: INK }} />
      </Animated.View>
    </View>
  );
}
function DragonWing({ deg, flap, phase }: { deg: number; flap: SharedValue<number>; phase: number }) {
  const flick = useAnimatedStyle(() => ({ opacity: 0.45 + 0.45 * (phase ? flap.value : 1 - flap.value) }));
  return (
    <Animated.View style={[{ position: "absolute", left: 12, top: 22, width: 48, height: 9, transformOrigin: "right center", transform: [{ rotate: `${deg}deg` }] }, flick]}>
      <View style={{ width: 48, height: 9, borderRadius: 5, backgroundColor: DWING, borderWidth: 1.5, borderColor: "rgba(43,42,38,0.45)" }} />
      <View style={{ position: "absolute", top: 4, left: 5, width: 38, height: 1, backgroundColor: "rgba(43,42,38,0.3)" }} />
    </Animated.View>
  );
}

// ---- Carrot harvest: a leafy carrot pops up out of the soil ----
const CARROT = "#e8772e";
const CARROT_DK = "#c8591a";
const CARROT_LEAF = "#4faf5b";
export function CarrotPull({ onDone }: { onDone?: () => void }) {
  const pull = useSharedValue(0); // yanked up out of the ground
  const wob = useSharedValue(0); // wiggles once it is free
  const exit = useSharedValue(0);
  useEffect(() => {
    pull.value = withDelay(520, withTiming(1, { duration: 640, easing: Easing.out(Easing.back(2.2)) }));
    wob.value = withDelay(1140, withRepeat(withSequence(withTiming(1, { duration: 150 }), withTiming(-1, { duration: 150 })), 5, true));
    const id = setTimeout(() => {
      exit.value = withTiming(1, { duration: 480 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2700);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const scene = useAnimatedStyle(() => ({ opacity: 1 - exit.value }));
  const carrot = useAnimatedStyle(() => ({ transform: [{ translateY: interpolate(pull.value, [0, 1], [54, -42], "clamp") }, { rotate: `${wob.value * 4}deg` }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 160, height: 190, alignItems: "center", justifyContent: "flex-end" }, scene]}>
        <Animated.View style={[{ position: "absolute", bottom: 64, width: 64, height: 100, alignItems: "center" }, carrot]}>
          {/* leafy top: a fuller, feathery crown */}
          {[
            { deg: -38, h: 30, c: CARROT_LEAF },
            { deg: -20, h: 40, c: "#63be67" },
            { deg: -3, h: 46, c: CARROT_LEAF },
            { deg: 14, h: 41, c: "#63be67" },
            { deg: 32, h: 32, c: CARROT_LEAF },
          ].map((f, i) => (
            <View key={i} style={{ position: "absolute", top: 0, width: 8, height: f.h, backgroundColor: f.c, borderWidth: 1.5, borderColor: INK, borderTopLeftRadius: 5, borderTopRightRadius: 5, borderBottomLeftRadius: 2, borderBottomRightRadius: 2, transformOrigin: "bottom center", transform: [{ rotate: `${f.deg}deg` }] }} />
          ))}
          {/* body: a plain, slightly wide downward triangle */}
          <View style={{ position: "absolute", top: 30, width: 0, height: 0, borderLeftWidth: 25, borderRightWidth: 25, borderTopWidth: 80, borderLeftColor: "transparent", borderRightColor: "transparent", borderTopColor: INK }} />
          <View style={{ position: "absolute", top: 33, width: 0, height: 0, borderLeftWidth: 20, borderRightWidth: 20, borderTopWidth: 70, borderLeftColor: "transparent", borderRightColor: "transparent", borderTopColor: CARROT }} />
          {[46, 62, 78].map((ty, i) => (
            <View key={i} style={{ position: "absolute", top: ty, width: 28 - i * 7, height: 2, backgroundColor: CARROT_DK, borderRadius: 1 }} />
          ))}
        </Animated.View>
        {/* soil mound, in front, hides the buried carrot */}
        <View style={{ position: "absolute", bottom: 34, width: 132, height: 34, backgroundColor: SOIL, borderWidth: 2.5, borderColor: INK, borderRadius: 16 }} />
        <View style={{ position: "absolute", bottom: 28, left: 14, width: 132, height: 12, backgroundColor: SOIL_DK, opacity: 0.5, borderRadius: 6 }} />
        {Array.from({ length: 7 }).map((_, i) => (
          <SoilFleck key={i} i={i} pull={pull} />
        ))}
      </Animated.View>
    </View>
  );
}
function SoilFleck({ i, pull }: { i: number; pull: SharedValue<number> }) {
  const dir = (i - 3) * 0.5;
  const style = useAnimatedStyle(() => {
    const t = interpolate(pull.value, [0, 0.6], [0, 1], "clamp");
    const hop = Math.sin(Math.PI * Math.min(1, t)) * 24;
    return { opacity: t > 0 && t < 1 ? 1 - t * 0.4 : 0, transform: [{ translateX: dir * 16 * t }, { translateY: -hop + t * t * 18 }] };
  });
  return <Animated.View style={[{ position: "absolute", bottom: 52, left: 78, width: 5, height: 5, borderRadius: 2, backgroundColor: SOIL_DK, borderWidth: 1, borderColor: INK }, style]} />;
}

// ---- Beehive: bees orbit a stacked box hive (apiculture / pollination) ----
const HIVE = "#f1ead6";
const HIVE_DK = "#d8cdb0";
const HIVE_WOOD = "#9a7b4f";
export function Beehive({ onDone }: { onDone?: () => void }) {
  const enter = useSharedValue(0);
  const spin = useSharedValue(0); // bees orbit
  const flap = useSharedValue(0);
  const exit = useSharedValue(0);
  useEffect(() => {
    enter.value = withTiming(1, { duration: 440, easing: Easing.out(Easing.back(1.3)) });
    spin.value = withRepeat(withTiming(1, { duration: 2800, easing: Easing.linear }), -1, false);
    flap.value = withRepeat(withTiming(1, { duration: 90 }), -1, true);
    const id = setTimeout(() => {
      exit.value = withTiming(1, { duration: 460 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2900);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const scene = useAnimatedStyle(() => ({ opacity: Math.min(1, enter.value * 1.4) * (1 - exit.value), transform: [{ scale: 0.7 + 0.3 * Math.min(1, enter.value) }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 180, height: 175 }, scene]}>
        {/* legs + landing board */}
        <View style={{ position: "absolute", bottom: 0, left: 56, width: 6, height: 12, backgroundColor: HIVE_WOOD, borderWidth: 2, borderColor: INK }} />
        <View style={{ position: "absolute", bottom: 0, left: 118, width: 6, height: 12, backgroundColor: HIVE_WOOD, borderWidth: 2, borderColor: INK }} />
        <View style={{ position: "absolute", bottom: 10, left: 44, width: 92, height: 10, backgroundColor: HIVE_WOOD, borderWidth: 2.5, borderColor: INK, borderRadius: 3 }} />
        {/* bottom box (brood chamber) with frame lines */}
        <View style={{ position: "absolute", bottom: 19, left: 52, width: 76, height: 36, backgroundColor: HIVE, borderWidth: 3, borderColor: INK, borderRadius: 4 }}>
          {[16, 30, 44, 58].map((lx) => (
            <View key={lx} style={{ position: "absolute", left: lx, top: 5, width: 2, height: 26, backgroundColor: HIVE_DK }} />
          ))}
        </View>
        {/* entrance slot */}
        <View style={{ position: "absolute", bottom: 21, left: 74, width: 32, height: 7, backgroundColor: "#3a2a1a", borderWidth: 2, borderColor: INK, borderRadius: 2 }} />
        {/* top box (super) with frame lines */}
        <View style={{ position: "absolute", bottom: 55, left: 57, width: 66, height: 30, backgroundColor: HIVE, borderWidth: 3, borderColor: INK, borderRadius: 4 }}>
          {[14, 27, 40, 53].map((lx) => (
            <View key={lx} style={{ position: "absolute", left: lx, top: 5, width: 2, height: 20, backgroundColor: HIVE_DK }} />
          ))}
        </View>
        {/* telescoping lid + gable roof */}
        <View style={{ position: "absolute", bottom: 83, left: 50, width: 80, height: 12, backgroundColor: HIVE_WOOD, borderWidth: 3, borderColor: INK, borderRadius: 3 }} />
        <View style={{ position: "absolute", bottom: 93, left: 62, width: 56, height: 14, backgroundColor: HIVE_WOOD, borderWidth: 3, borderColor: INK, borderTopLeftRadius: 9, borderTopRightRadius: 9 }} />
        {/* orbiting bees */}
        {Array.from({ length: 5 }).map((_, i) => (
          <HiveBee key={i} i={i} spin={spin} flap={flap} />
        ))}
      </Animated.View>
    </View>
  );
}
function HiveBee({ i, spin, flap }: { i: number; spin: SharedValue<number>; flap: SharedValue<number> }) {
  const baseA = (i / 5) * Math.PI * 2;
  const rx = 60 + (i % 2) * 14;
  const ry = 50 + (i % 3) * 8;
  const dir = i % 2 ? 1 : -1;
  const style = useAnimatedStyle(() => {
    const a = baseA + spin.value * Math.PI * 2 * dir;
    return { transform: [{ translateX: Math.cos(a) * rx }, { translateY: -Math.sin(a) * ry }] };
  });
  const wing = useAnimatedStyle(() => ({ opacity: 0.6 + flap.value * 0.4, transform: [{ scaleX: 0.4 + flap.value * 0.6 }] }));
  return (
    <Animated.View style={[{ position: "absolute", left: 84, bottom: 58, width: 14, height: 10 }, style]}>
      <Animated.View style={[{ position: "absolute", left: 2, top: -3, width: 7, height: 5, borderRadius: 3, backgroundColor: WING, borderWidth: 1, borderColor: INK, transformOrigin: "center bottom" }, wing]} />
      <View style={{ position: "absolute", left: 0, top: 2, width: 12, height: 8, borderRadius: 4, backgroundColor: YELLOW, borderWidth: 1.5, borderColor: INK }} />
      <View style={{ position: "absolute", left: 4, top: 2, width: 2, height: 8, backgroundColor: INK }} />
      <View style={{ position: "absolute", left: 8, top: 2, width: 2, height: 8, backgroundColor: INK }} />
    </Animated.View>
  );
}

// ---- Apple with a cheeky caterpillar poking out, smiling ----
const APPLE = "#d83c34";
const APPLE_DK = "#a82a24";
const APPLE_STEM = "#6b4a2a";
const APPLE_LEAF = "#4faf5b";
const CAT = "#7ac74f";
const CAT_DK = "#5fa838";
export function AppleWorm({ onDone }: { onDone?: () => void }) {
  const enter = useSharedValue(0);
  const peek = useSharedValue(0); // caterpillar emerges
  const wig = useSharedValue(0); // head bob and wiggle
  const sway = useSharedValue(0); // apple sways
  const exit = useSharedValue(0);
  useEffect(() => {
    enter.value = withTiming(1, { duration: 440, easing: Easing.out(Easing.back(1.3)) });
    peek.value = withDelay(440, withTiming(1, { duration: 560, easing: Easing.out(Easing.back(2.4)) }));
    wig.value = withDelay(1020, withRepeat(withSequence(withTiming(1, { duration: 330 }), withTiming(-1, { duration: 330 })), -1, true));
    sway.value = withRepeat(withSequence(withTiming(1, { duration: 1000 }), withTiming(-1, { duration: 1000 })), -1, true);
    const id = setTimeout(() => {
      exit.value = withTiming(1, { duration: 460 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2900);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const scene = useAnimatedStyle(() => ({ opacity: Math.min(1, enter.value * 1.4) * (1 - exit.value), transform: [{ scale: 0.7 + 0.3 * Math.min(1, enter.value) }] }));
  const apple = useAnimatedStyle(() => ({ transform: [{ rotate: `${sway.value * 3}deg` }] }));
  const worm = useAnimatedStyle(() => ({ opacity: Math.min(1, peek.value * 1.8), transform: [{ translateY: interpolate(peek.value, [0, 1], [20, 0], "clamp") }] }));
  const head = useAnimatedStyle(() => ({ transform: [{ rotate: `${wig.value * 11}deg` }, { translateY: wig.value * -1 }] }));
  const antL = useAnimatedStyle(() => ({ transform: [{ rotate: `${-20 + wig.value * 12}deg` }] }));
  const antR = useAnimatedStyle(() => ({ transform: [{ rotate: `${20 + wig.value * 12}deg` }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 160, height: 150, alignItems: "center", justifyContent: "center" }, scene]}>
        <Animated.View style={[{ width: 150, height: 120, transformOrigin: "center bottom" }, apple]}>
          {/* stem + leaf, nestled in the top dimple */}
          <View style={{ position: "absolute", top: 2, left: 56, width: 5, height: 20, backgroundColor: APPLE_STEM, borderWidth: 1.5, borderColor: INK, borderRadius: 2, transform: [{ rotate: "-12deg" }] }} />
          <View style={{ position: "absolute", top: 2, left: 60, width: 24, height: 15, backgroundColor: APPLE_LEAF, borderWidth: 2, borderColor: INK, borderTopLeftRadius: 12, borderBottomRightRadius: 12, borderTopRightRadius: 3, borderBottomLeftRadius: 3, transform: [{ rotate: "12deg" }] }} />
          {/* apple body: two lobes give it a dimple at the top, not a perfect circle */}
          <View style={{ position: "absolute", top: 22, left: 16, width: 54, height: 62, borderRadius: 27, backgroundColor: APPLE, borderWidth: 3, borderColor: INK }} />
          <View style={{ position: "absolute", top: 22, left: 48, width: 54, height: 62, borderRadius: 27, backgroundColor: APPLE, borderWidth: 3, borderColor: INK }} />
          <View style={{ position: "absolute", top: 31, left: 33, width: 52, height: 46, borderRadius: 22, backgroundColor: APPLE }} />
          <View style={{ position: "absolute", top: 34, left: 27, width: 15, height: 11, borderRadius: 6, backgroundColor: "rgba(255,255,255,0.45)" }} />
          {/* hole the worm lives in */}
          <View style={{ position: "absolute", top: 44, left: 78, width: 24, height: 24, borderRadius: 12, backgroundColor: APPLE_DK, borderWidth: 2.5, borderColor: INK }} />
          {/* the caterpillar rears up out of the hole */}
          <Animated.View style={[{ position: "absolute", top: 4, left: 78, width: 56, height: 70 }, worm]}>
            {/* body segments curving upward */}
            <View style={{ position: "absolute", left: 8, top: 46, width: 15, height: 15, borderRadius: 8, backgroundColor: CAT_DK, borderWidth: 2, borderColor: INK }} />
            <View style={{ position: "absolute", left: 13, top: 34, width: 16, height: 16, borderRadius: 8, backgroundColor: CAT, borderWidth: 2, borderColor: INK }} />
            <View style={{ position: "absolute", left: 16, top: 22, width: 16, height: 16, borderRadius: 8, backgroundColor: CAT_DK, borderWidth: 2, borderColor: INK }} />
            {/* head at the top, looking up */}
            <Animated.View style={[{ position: "absolute", left: 9, top: 2, width: 26, height: 26, transformOrigin: "center bottom" }, head]}>
              <View style={{ width: 26, height: 26, borderRadius: 13, backgroundColor: CAT, borderWidth: 2.5, borderColor: INK }} />
              <Animated.View style={[{ position: "absolute", top: -8, left: 6, width: 2, height: 10, backgroundColor: INK, borderRadius: 1, transformOrigin: "bottom center" }, antL]} />
              <Animated.View style={[{ position: "absolute", top: -8, left: 18, width: 2, height: 10, backgroundColor: INK, borderRadius: 1, transformOrigin: "bottom center" }, antR]} />
              <View style={{ position: "absolute", top: -10, left: 3, width: 5, height: 5, borderRadius: 3, backgroundColor: INK }} />
              <View style={{ position: "absolute", top: -10, left: 18, width: 5, height: 5, borderRadius: 3, backgroundColor: INK }} />
              <View style={{ position: "absolute", top: 7, left: 6, width: 5, height: 5, borderRadius: 3, backgroundColor: INK }} />
              <View style={{ position: "absolute", top: 7, left: 15, width: 5, height: 5, borderRadius: 3, backgroundColor: INK }} />
              {/* the smile */}
              <View style={{ position: "absolute", top: 14, left: 7, width: 12, height: 7, borderColor: INK, borderBottomWidth: 2.5, borderLeftWidth: 2.5, borderRightWidth: 2.5, borderBottomLeftRadius: 8, borderBottomRightRadius: 8 }} />
            </Animated.View>
          </Animated.View>
        </Animated.View>
      </Animated.View>
    </View>
  );
}

// ---- Corn: a cob of kernels in its husk, swaying ----
const CORN = "#f4c430";
const CORN_DK = "#d49b1e";
const HUSK = "#5fa838";
const HUSK_DK = "#4a8c2e";
export function Corn({ onDone }: { onDone?: () => void }) {
  const enter = useSharedValue(0);
  const sway = useSharedValue(0);
  const exit = useSharedValue(0);
  useEffect(() => {
    enter.value = withTiming(1, { duration: 440, easing: Easing.out(Easing.back(1.3)) });
    sway.value = withRepeat(withSequence(withTiming(1, { duration: 950 }), withTiming(-1, { duration: 950 })), -1, true);
    const id = setTimeout(() => {
      exit.value = withTiming(1, { duration: 460 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2700);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const scene = useAnimatedStyle(() => ({ opacity: Math.min(1, enter.value * 1.4) * (1 - exit.value), transform: [{ scale: 0.7 + 0.3 * Math.min(1, enter.value) }] }));
  const wrap = useAnimatedStyle(() => ({ transform: [{ rotate: `${sway.value * 4}deg` }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 140, height: 180 }, scene]}>
        <Animated.View style={[{ position: "absolute", bottom: 10, left: 50, width: 40, height: 160, alignItems: "center", transformOrigin: "center bottom" }, wrap]}>
          {/* husk leaves */}
          <View style={{ position: "absolute", bottom: 0, left: -10, width: 22, height: 72, backgroundColor: HUSK, borderWidth: 2, borderColor: INK, borderRadius: 10, transformOrigin: "bottom right", transform: [{ rotate: "-16deg" }] }} />
          <View style={{ position: "absolute", bottom: 0, right: -10, width: 22, height: 72, backgroundColor: HUSK, borderWidth: 2, borderColor: INK, borderRadius: 10, transformOrigin: "bottom left", transform: [{ rotate: "16deg" }] }} />
          <View style={{ position: "absolute", bottom: 0, left: 10, width: 20, height: 62, backgroundColor: HUSK_DK, borderWidth: 2, borderColor: INK, borderRadius: 9 }} />
          {/* the cob with a kernel grid */}
          <View style={{ position: "absolute", bottom: 38, left: 3, width: 34, height: 98, backgroundColor: CORN, borderWidth: 2.5, borderColor: INK, borderRadius: 17, overflow: "hidden" }}>
            {[0, 1, 2].map((c) => (
              <View key={`v${c}`} style={{ position: "absolute", left: 8 + c * 9, top: 0, width: 1.5, height: 98, backgroundColor: CORN_DK, opacity: 0.55 }} />
            ))}
            {[0, 1, 2, 3, 4, 5, 6].map((r) => (
              <View key={`h${r}`} style={{ position: "absolute", top: 8 + r * 13, left: 0, width: 34, height: 1.5, backgroundColor: CORN_DK, opacity: 0.55 }} />
            ))}
          </View>
          {/* silk tuft */}
          {[-8, 0, 8].map((x, i) => (
            <View key={i} style={{ position: "absolute", bottom: 130, left: 18 + x, width: 2, height: 14, backgroundColor: "#caa15a", borderRadius: 1, transformOrigin: "bottom center", transform: [{ rotate: `${x * 2}deg` }] }} />
          ))}
        </Animated.View>
      </Animated.View>
    </View>
  );
}

// ---- Grapes: a bunch hangs from the vine and sways ----
const GRAPE = "#8160a8";
const GRAPE_DK = "#664a87";
const GRAPE_LEAF = "#5fa838";
const GRAPE_ROWS = [4, 3, 2, 1];
export function Grapes({ onDone }: { onDone?: () => void }) {
  const enter = useSharedValue(0);
  const sway = useSharedValue(0);
  const exit = useSharedValue(0);
  useEffect(() => {
    enter.value = withTiming(1, { duration: 440, easing: Easing.out(Easing.back(1.2)) });
    sway.value = withRepeat(withSequence(withTiming(1, { duration: 1000, easing: Easing.inOut(Easing.sin) }), withTiming(-1, { duration: 1000, easing: Easing.inOut(Easing.sin) })), -1, true);
    const id = setTimeout(() => {
      exit.value = withTiming(1, { duration: 460 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2800);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const scene = useAnimatedStyle(() => ({ opacity: Math.min(1, enter.value * 1.4) * (1 - exit.value), transform: [{ scale: 0.75 + 0.25 * Math.min(1, enter.value) }] }));
  const hang = useAnimatedStyle(() => ({ transform: [{ rotate: `${sway.value * 6}deg` }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 150, height: 180 }, scene]}>
        {/* stem, then a leaf attached at its top */}
        <View style={{ position: "absolute", top: 20, left: 70, width: 5, height: 22, backgroundColor: "#6b4a2a", borderWidth: 1.5, borderColor: INK, borderRadius: 2 }} />
        <View style={{ position: "absolute", top: 8, left: 73, width: 28, height: 16, borderRadius: 9, borderBottomLeftRadius: 3, backgroundColor: GRAPE_LEAF, borderWidth: 2, borderColor: INK, transformOrigin: "left bottom", transform: [{ rotate: "28deg" }] }} />
        <View style={{ position: "absolute", top: 16, left: 74, width: 12, height: 1.5, backgroundColor: INK, opacity: 0.4, transformOrigin: "left center", transform: [{ rotate: "28deg" }] }} />
        {/* hanging bunch */}
        <Animated.View style={[{ position: "absolute", top: 40, left: 39, width: 72, alignItems: "center", transformOrigin: "top center" }, hang]}>
          {GRAPE_ROWS.map((count, r) => (
            <View key={r} style={{ flexDirection: "row", justifyContent: "center", marginTop: r === 0 ? 0 : -7 }}>
              {Array.from({ length: count }).map((_, c) => (
                <View key={c} style={{ width: 19, height: 19, borderRadius: 10, backgroundColor: (r + c) % 2 ? GRAPE : GRAPE_DK, borderWidth: 2, borderColor: INK, marginHorizontal: -2 }} />
              ))}
            </View>
          ))}
        </Animated.View>
      </Animated.View>
    </View>
  );
}

// ---- Pumpkin: a ridged gourd with a stem and a curly tendril ----
const PUMPKIN = "#e8772e";
const PUMPKIN_DK = "#cf5f1c";
const PUMPKIN_STEM = "#6b4a2a";
const PUMPKIN_VINE = "#5fa838";
export function Pumpkin({ onDone }: { onDone?: () => void }) {
  const enter = useSharedValue(0);
  const sway = useSharedValue(0);
  const exit = useSharedValue(0);
  useEffect(() => {
    enter.value = withTiming(1, { duration: 460, easing: Easing.out(Easing.back(1.3)) });
    sway.value = withRepeat(withSequence(withTiming(1, { duration: 1050, easing: Easing.inOut(Easing.sin) }), withTiming(-1, { duration: 1050, easing: Easing.inOut(Easing.sin) })), -1, true);
    const id = setTimeout(() => {
      exit.value = withTiming(1, { duration: 460 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2700);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const scene = useAnimatedStyle(() => ({ opacity: Math.min(1, enter.value * 1.4) * (1 - exit.value), transform: [{ scale: 0.7 + 0.3 * Math.min(1, enter.value) }] }));
  const wrap = useAnimatedStyle(() => ({ transform: [{ rotate: `${sway.value * 3}deg` }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 160, height: 140 }, scene]}>
        <Animated.View style={[{ position: "absolute", bottom: 10, left: 15, width: 130, height: 118, transformOrigin: "center bottom" }, wrap]}>
          {/* stem */}
          <View style={{ position: "absolute", top: 8, left: 60, width: 9, height: 20, backgroundColor: PUMPKIN_STEM, borderWidth: 2, borderColor: INK, borderRadius: 3, transform: [{ rotate: "-8deg" }] }} />
          {/* curly tendril */}
          <View style={{ position: "absolute", top: 6, left: 72, width: 14, height: 14, borderRadius: 8, borderWidth: 2.5, borderColor: PUMPKIN_VINE, borderRightColor: "transparent", borderBottomColor: "transparent", transform: [{ rotate: "20deg" }] }} />
          {/* body: side lobes then a wider centre lobe for the ridges */}
          <View style={{ position: "absolute", bottom: 0, left: 8, width: 56, height: 78, borderRadius: 30, backgroundColor: PUMPKIN_DK, borderWidth: 2.5, borderColor: INK }} />
          <View style={{ position: "absolute", bottom: 0, right: 8, width: 56, height: 78, borderRadius: 30, backgroundColor: PUMPKIN_DK, borderWidth: 2.5, borderColor: INK }} />
          <View style={{ position: "absolute", bottom: 0, left: 26, width: 78, height: 88, borderRadius: 40, backgroundColor: PUMPKIN, borderWidth: 2.5, borderColor: INK }} />
          {/* ridge lines on the centre lobe */}
          <View style={{ position: "absolute", bottom: 10, left: 49, width: 2.5, height: 66, backgroundColor: PUMPKIN_DK, opacity: 0.7, borderRadius: 2 }} />
          <View style={{ position: "absolute", bottom: 10, left: 79, width: 2.5, height: 66, backgroundColor: PUMPKIN_DK, opacity: 0.7, borderRadius: 2 }} />
          {/* highlight */}
          <View style={{ position: "absolute", bottom: 52, left: 40, width: 16, height: 11, borderRadius: 6, backgroundColor: "rgba(255,255,255,0.35)" }} />
        </Animated.View>
      </Animated.View>
    </View>
  );
}

// ---- Mushrooms: edible brown-capped mushrooms pop up from the soil in sequence ----
const MUSH_CAP = "#b07a45";
const MUSH_CAP_DK = "#946134";
const MUSH_STEM = "#f1ead6";
const MUSH_SET = [
  { x: 100, capW: 46, capH: 26, stemW: 16, stemH: 22, delay: 0 },
  { x: 140, capW: 34, capH: 20, stemW: 12, stemH: 16, delay: 0.22 },
  { x: 62, capW: 30, capH: 18, stemW: 11, stemH: 15, delay: 0.42 },
];
export function Mushrooms({ onDone }: { onDone?: () => void }) {
  const pop = useSharedValue(0);
  useEffect(() => {
    pop.value = withTiming(1, { duration: 1200, easing: Easing.out(Easing.back(2)) });
    const id = setTimeout(() => {
      // Retract back down into the soil the way they popped up (#14) — a little
      // anticipation, then sink — instead of just fading away.
      pop.value = withTiming(0, { duration: 720, easing: Easing.in(Easing.back(1.5)) }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2700);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  // Opacity tracks pop so the scene fades in on the way up and out as they sink.
  const scene = useAnimatedStyle(() => ({ opacity: Math.min(1, pop.value * 3) }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 200, height: 150 }, scene]}>
        <View style={{ position: "absolute", bottom: 0, left: 12, width: 176, height: 26, backgroundColor: SOIL, borderWidth: 2.5, borderColor: INK, borderTopLeftRadius: 14, borderTopRightRadius: 14 }} />
        {MUSH_SET.map((m, i) => (
          <Mushroom key={i} m={m} pop={pop} />
        ))}
      </Animated.View>
    </View>
  );
}
function Mushroom({ m, pop }: { m: (typeof MUSH_SET)[number]; pop: SharedValue<number> }) {
  const style = useAnimatedStyle(() => {
    const t = interpolate(pop.value, [m.delay, m.delay + 0.5], [0, 1], "clamp");
    return { transform: [{ scale: t }] };
  });
  return (
    <Animated.View style={[{ position: "absolute", bottom: 18, left: m.x - m.capW / 2, width: m.capW, height: m.capH + m.stemH, alignItems: "center", transformOrigin: "center bottom" }, style]}>
      <View style={{ position: "absolute", bottom: 0, width: m.stemW, height: m.stemH + 6, backgroundColor: MUSH_STEM, borderWidth: 2, borderColor: INK, borderRadius: m.stemW / 2 }} />
      <View style={{ position: "absolute", bottom: m.stemH, width: m.capW, height: m.capH, backgroundColor: MUSH_CAP, borderWidth: 2.5, borderColor: INK, borderTopLeftRadius: m.capW / 2, borderTopRightRadius: m.capW / 2, borderBottomLeftRadius: 6, borderBottomRightRadius: 6, alignItems: "center", justifyContent: "flex-end", overflow: "hidden" }}>
        {/* darker gills band along the underside */}
        <View style={{ width: m.capW, height: 5, backgroundColor: MUSH_CAP_DK }} />
        {/* soft highlight on the cap */}
        <View style={{ position: "absolute", top: 4, left: 6, width: m.capW * 0.32, height: 5, borderRadius: 3, backgroundColor: "rgba(255,255,255,0.28)" }} />
      </View>
    </Animated.View>
  );
}

// ---- Fruits ----------------------------------------------------------
const FRUIT_LEAF = "#4faf5b";
const FRUIT_STEM = "#6b4a2a";

// A leaf pinned at its base (bottom-left point) so it always attaches to the stem.
function FruitLeaf({ left, top, deg, w = 24, h = 14 }: { left: number; top: number; deg: number; w?: number; h?: number }) {
  return (
    <View style={{ position: "absolute", left, top, width: w, height: h, backgroundColor: FRUIT_LEAF, borderWidth: 2, borderColor: INK, borderTopLeftRadius: h, borderBottomRightRadius: h, borderTopRightRadius: 3, borderBottomLeftRadius: 3, transformOrigin: "left bottom", transform: [{ rotate: `${deg}deg` }] }}>
      <View style={{ position: "absolute", left: 3, top: h / 2 - 0.75, width: w - 7, height: 1.5, backgroundColor: INK, opacity: 0.4 }} />
    </View>
  );
}
// A juice/seed droplet sprayed out of the cut. Flies outward radially, spins,
// then falls with gravity and fades.
// A little hand-drawn kitchen knife: steel blade + wooden handle.
function Knife() {
  return (
    <View style={{ width: 30, height: 104 }}>
      <View style={{ position: "absolute", top: 0, left: 9, width: 13, height: 64, backgroundColor: "#dfe4e8", borderWidth: 2.5, borderColor: INK, borderTopLeftRadius: 3, borderTopRightRadius: 9, borderBottomRightRadius: 4, borderBottomLeftRadius: 2 }} />
      <View style={{ position: "absolute", top: 9, left: 12, width: 3, height: 42, backgroundColor: "rgba(255,255,255,0.75)", borderRadius: 2 }} />
      <View style={{ position: "absolute", top: 62, left: 5, width: 20, height: 9, backgroundColor: "#c2c8cd", borderWidth: 2.5, borderColor: INK, borderRadius: 3 }} />
      <View style={{ position: "absolute", top: 69, left: 7, width: 16, height: 33, backgroundColor: "#8a5a32", borderWidth: 2.5, borderColor: INK, borderRadius: 6 }} />
      <View style={{ position: "absolute", top: 76, left: 13, width: 3.5, height: 3.5, borderRadius: 2, backgroundColor: INK }} />
      <View style={{ position: "absolute", top: 85, left: 13, width: 3.5, height: 3.5, borderRadius: 2, backgroundColor: INK }} />
    </View>
  );
}

// A round fruit that a little knife slowly, deliberately slices in two — you see
// the blade glide down through the middle and the halves gently fall open. Calm
// and satisfying, never a sudden burst.
function SlicedFruit({ bodyW, bodyH, flesh, draw, onDone }: { bodyW: number; bodyH: number; flesh: string; draw: React.ReactNode; onDone?: () => void }) {
  const appear = useSharedValue(0);
  const knife = useSharedValue(0); // 0 = above the fruit, 1 = passed below it
  const part = useSharedValue(0); // the two halves fall open
  const fade = useSharedValue(0);

  useEffect(() => {
    appear.value = withTiming(1, { duration: 520, easing: Easing.out(Easing.back(1.3)) });
    knife.value = withDelay(640, withTiming(1, { duration: 1600, easing: Easing.inOut(Easing.quad) }));
    part.value = withDelay(1150, withTiming(1, { duration: 1500, easing: Easing.out(Easing.cubic) }));
    fade.value = withDelay(2950, withTiming(1, { duration: 700 }, (f) => {
      if (f && onDone) runOnJS(onDone)();
    }));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const scene = useAnimatedStyle(() => ({ opacity: Math.min(1, appear.value * 2) * (1 - fade.value), transform: [{ scale: 0.55 + 0.45 * appear.value }] }));
  // The knife glides down through the centre at a slight angle, easing in and out.
  const knifeStyle = useAnimatedStyle(() => ({
    opacity: Math.min(1, knife.value * 8, (1 - knife.value) * 8),
    transform: [
      { translateX: bodyW / 2 - 4 },
      { translateY: -bodyH * 0.75 + knife.value * bodyH * 1.85 },
      { rotate: "-15deg" },
    ],
  }));
  const leftHalf = useAnimatedStyle(() => ({ transform: [{ translateX: -part.value * 15 }, { translateY: part.value * 14 }, { rotate: `${-part.value * 19}deg` }] }));
  const rightHalf = useAnimatedStyle(() => ({ transform: [{ translateX: part.value * 15 }, { translateY: part.value * 14 }, { rotate: `${part.value * 19}deg` }] }));
  const cut = useAnimatedStyle(() => ({ opacity: Math.min(1, part.value * 2.4) }));

  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: bodyW, height: bodyH }, scene]}>
        <Animated.View style={[{ position: "absolute", left: 0, top: 0, width: bodyW / 2, height: bodyH, overflow: "hidden" }, leftHalf]}>
          <View style={{ position: "absolute", left: 0, top: 0, width: bodyW, height: bodyH }}>{draw}</View>
          <Animated.View style={[{ position: "absolute", right: 0, top: bodyH * 0.16, bottom: bodyH * 0.16, width: 7, backgroundColor: flesh, borderTopRightRadius: 5, borderBottomRightRadius: 5 }, cut]} />
        </Animated.View>
        <Animated.View style={[{ position: "absolute", left: bodyW / 2, top: 0, width: bodyW / 2, height: bodyH, overflow: "hidden" }, rightHalf]}>
          <View style={{ position: "absolute", left: -bodyW / 2, top: 0, width: bodyW, height: bodyH }}>{draw}</View>
          <Animated.View style={[{ position: "absolute", left: 0, top: bodyH * 0.16, bottom: bodyH * 0.16, width: 7, backgroundColor: flesh, borderTopLeftRadius: 5, borderBottomLeftRadius: 5 }, cut]} />
        </Animated.View>
        <Animated.View style={[{ position: "absolute", left: 0, top: 0 }, knifeStyle]}>
          <Knife />
        </Animated.View>
      </Animated.View>
    </View>
  );
}

// ---- Orange: a round citrus with a leaf ----
const ORANGE_F = "#f5982f";
const ORANGE_DK = "#dd7a1a";
function OrangeBody() {
  return (
    <View style={{ width: 100, height: 110 }}>
      <View style={{ position: "absolute", top: 8, left: 47, width: 5, height: 14, backgroundColor: FRUIT_STEM, borderWidth: 1.5, borderColor: INK, borderRadius: 2, transform: [{ rotate: "-10deg" }] }} />
      <FruitLeaf left={51} top={4} deg={-26} />
      <View style={{ position: "absolute", top: 20, left: 16, width: 68, height: 68, borderRadius: 34, backgroundColor: ORANGE_F, borderWidth: 3, borderColor: INK }} />
      <View style={{ position: "absolute", top: 30, left: 28, width: 16, height: 11, borderRadius: 6, backgroundColor: "rgba(255,255,255,0.4)" }} />
      <View style={{ position: "absolute", top: 52, left: 56, width: 4, height: 4, borderRadius: 2, backgroundColor: ORANGE_DK }} />
      <View style={{ position: "absolute", top: 64, left: 40, width: 4, height: 4, borderRadius: 2, backgroundColor: ORANGE_DK }} />
    </View>
  );
}
export function Orange({ onDone }: { onDone?: () => void }) {
  return <SlicedFruit bodyW={100} bodyH={110} flesh="#ffb24d" draw={<OrangeBody />} onDone={onDone} />;
}

// ---- Lemon: an oval citrus with little nubs ----
const LEMON = "#f4d23c";
const LEMON_DK = "#d9b62a";
function LemonBody() {
  return (
    <View style={{ width: 110, height: 90 }}>
      {/* nubs at both ends */}
      <View style={{ position: "absolute", top: 40, left: 8, width: 12, height: 12, borderRadius: 6, backgroundColor: LEMON_DK, borderWidth: 2.5, borderColor: INK }} />
      <View style={{ position: "absolute", top: 40, right: 8, width: 12, height: 12, borderRadius: 6, backgroundColor: LEMON_DK, borderWidth: 2.5, borderColor: INK }} />
      {/* body */}
      <View style={{ position: "absolute", top: 24, left: 14, width: 82, height: 46, borderRadius: 26, backgroundColor: LEMON, borderWidth: 3, borderColor: INK }} />
      <View style={{ position: "absolute", top: 31, left: 28, width: 18, height: 9, borderRadius: 5, backgroundColor: "rgba(255,255,255,0.4)" }} />
      {/* leaf at the top */}
      <FruitLeaf left={56} top={6} deg={-22} />
      <View style={{ position: "absolute", top: 18, left: 52, width: 4, height: 12, backgroundColor: FRUIT_STEM, borderWidth: 1.5, borderColor: INK, borderRadius: 2, transform: [{ rotate: "-6deg" }] }} />
    </View>
  );
}
export function Lemon({ onDone }: { onDone?: () => void }) {
  return <SlicedFruit bodyW={110} bodyH={90} flesh="#fbe6a0" draw={<LemonBody />} onDone={onDone} />;
}

// ---- Kiwi: a slice showing the seed ring ----
const KIWI_SKIN = "#8a6a3e";
const KIWI_FLESH = "#7cb342";
const KIWI_CORE = "#eef3df";
function KiwiBody() {
  return (
    <View style={{ width: 80, height: 80, alignItems: "center", justifyContent: "center" }}>
      <View style={{ position: "absolute", width: 80, height: 80, borderRadius: 40, backgroundColor: KIWI_SKIN, borderWidth: 3, borderColor: INK }} />
      <View style={{ position: "absolute", width: 70, height: 70, borderRadius: 35, backgroundColor: KIWI_FLESH }} />
      <View style={{ position: "absolute", width: 18, height: 18, borderRadius: 9, backgroundColor: KIWI_CORE }} />
      {Array.from({ length: 11 }).map((_, i) => {
        const a = (i / 11) * Math.PI * 2;
        return <View key={i} style={{ position: "absolute", width: 4, height: 6, borderRadius: 2, backgroundColor: INK, transform: [{ translateX: Math.cos(a) * 23 }, { translateY: Math.sin(a) * 23 }] }} />;
      })}
    </View>
  );
}
export function Kiwi({ onDone }: { onDone?: () => void }) {
  return <SlicedFruit bodyW={80} bodyH={80} flesh={KIWI_FLESH} draw={<KiwiBody />} onDone={onDone} />;
}

// ---- Feijoa: a green egg-shaped fruit with a little crown ----
const FEIJOA = "#86a85c";
const FEIJOA_DK = "#6e8f47";
function FeijoaBody() {
  return (
    <View style={{ width: 90, height: 120, alignItems: "center" }}>
      {/* dried calyx crown at the top */}
      {[-22, 0, 22].map((d, i) => (
        <View key={i} style={{ position: "absolute", top: 6, width: 4, height: 9, backgroundColor: FEIJOA_DK, borderWidth: 1.5, borderColor: INK, borderRadius: 2, transformOrigin: "bottom center", transform: [{ rotate: `${d}deg` }] }} />
      ))}
      {/* egg-shaped body */}
      <View style={{ position: "absolute", top: 16, width: 64, height: 88, borderRadius: 32, backgroundColor: FEIJOA, borderWidth: 3, borderColor: INK }} />
      <View style={{ position: "absolute", top: 30, left: 22, width: 14, height: 10, borderRadius: 6, backgroundColor: "rgba(255,255,255,0.28)" }} />
      {/* a leaf to the side */}
      <FruitLeaf left={58} top={20} deg={-18} />
    </View>
  );
}
export function Feijoa({ onDone }: { onDone?: () => void }) {
  return <SlicedFruit bodyW={90} bodyH={120} flesh="#e3edc6" draw={<FeijoaBody />} onDone={onDone} />;
}

// ---- Watermelon: a whole striped melon ----
const WM_BODY = "#6fb84f";
const WM_STRIPE = "#3a7a33";
function WatermelonBody() {
  return (
    <View style={{ width: 110, height: 100 }}>
      {/* little stem + leaf */}
      <View style={{ position: "absolute", top: 8, left: 52, width: 5, height: 12, backgroundColor: FRUIT_STEM, borderWidth: 1.5, borderColor: INK, borderRadius: 2, transform: [{ rotate: "-12deg" }] }} />
      <FruitLeaf left={56} top={4} deg={-24} />
      {/* body: green oval with dark stripes clipped to it */}
      <View style={{ position: "absolute", top: 18, left: 9, width: 92, height: 78, borderRadius: 40, backgroundColor: WM_BODY, borderWidth: 3, borderColor: INK, overflow: "hidden" }}>
        {[12, 28, 44, 60, 76].map((lx, i) => (
          <View key={i} style={{ position: "absolute", top: -6, left: lx, width: 7, height: 90, borderRadius: 4, backgroundColor: WM_STRIPE }} />
        ))}
        <View style={{ position: "absolute", top: 12, left: 16, width: 18, height: 11, borderRadius: 6, backgroundColor: "rgba(255,255,255,0.25)" }} />
      </View>
    </View>
  );
}
export function Watermelon({ onDone }: { onDone?: () => void }) {
  return <SlicedFruit bodyW={110} bodyH={100} flesh="#e8455a" draw={<WatermelonBody />} onDone={onDone} />;
}

// ---- Cherries: a pair on a stem, swaying ----
const CHERRY = "#d6273c";
const CHERRY_DK = "#b51f31";
export function Cherries({ onDone }: { onDone?: () => void }) {
  const enter = useSharedValue(0);
  const pop = useSharedValue(0);
  useEffect(() => {
    enter.value = withTiming(1, { duration: 520, easing: Easing.out(Easing.back(1.6)) });
    const id = setTimeout(() => {
      pop.value = withTiming(1, { duration: 720, easing: Easing.out(Easing.cubic) }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 880);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  // drop in with a full spin, then the two cherries burst off the stem,
  // spinning and falling apart.
  const scene = useAnimatedStyle(() => ({
    opacity: Math.min(1, enter.value * 2.2),
    transform: [{ translateY: (1 - enter.value) * -170 }, { rotate: `${(1 - enter.value) * 380}deg` }, { scale: 0.4 + 0.6 * enter.value }],
  }));
  const stem = useAnimatedStyle(() => ({ opacity: 1 - pop.value }));
  const c1 = useAnimatedStyle(() => ({ opacity: 1 - pop.value * 0.65, transform: [{ translateX: -pop.value * 62 }, { translateY: pop.value * pop.value * 120 }, { rotate: `${-pop.value * 460}deg` }] }));
  const c2 = useAnimatedStyle(() => ({ opacity: 1 - pop.value * 0.65, transform: [{ translateX: pop.value * 58 }, { translateY: pop.value * pop.value * 130 }, { rotate: `${pop.value * 460}deg` }] }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 130, height: 150 }, scene]}>
        <Animated.View style={[{ position: "absolute", top: 12, left: 30, width: 70, height: 120 }, stem]}>
          <FruitLeaf left={36} top={0} deg={-24} w={26} h={14} />
          <View style={{ position: "absolute", top: 8, left: 33, width: 4, height: 52, backgroundColor: FRUIT_STEM, borderWidth: 1.5, borderColor: INK, borderRadius: 2, transformOrigin: "top center", transform: [{ rotate: "-20deg" }] }} />
          <View style={{ position: "absolute", top: 8, left: 33, width: 4, height: 62, backgroundColor: FRUIT_STEM, borderWidth: 1.5, borderColor: INK, borderRadius: 2, transformOrigin: "top center", transform: [{ rotate: "20deg" }] }} />
        </Animated.View>
        <Animated.View style={[{ position: "absolute", top: 76, left: 32, width: 36, height: 36 }, c1]}>
          <View style={{ width: 36, height: 36, borderRadius: 18, backgroundColor: CHERRY, borderWidth: 3, borderColor: INK }}>
            <View style={{ position: "absolute", top: 7, left: 7, width: 9, height: 6, borderRadius: 4, backgroundColor: "rgba(255,255,255,0.4)" }} />
          </View>
        </Animated.View>
        <Animated.View style={[{ position: "absolute", top: 84, left: 66, width: 34, height: 34 }, c2]}>
          <View style={{ width: 34, height: 34, borderRadius: 17, backgroundColor: CHERRY_DK, borderWidth: 3, borderColor: INK }}>
            <View style={{ position: "absolute", top: 7, left: 7, width: 8, height: 5, borderRadius: 3, backgroundColor: "rgba(255,255,255,0.35)" }} />
          </View>
        </Animated.View>
      </Animated.View>
    </View>
  );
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
// Crop / field / beneficial-insect delights. Farm-animal and ambient ones
// (Hen, Chick, Sheep, Rainbow, Fireflies) are parked below; re-add them here to
// re-enable. The components are kept in this file for later.
// ---- SeedSprout: a seed drops into the soil, then a two-leaf sprout unfurls ----
const SEED_BROWN = "#8a5a2b";
export function SeedSprout({ onDone }: { onDone?: () => void }) {
  const drop = useSharedValue(0);
  const grow = useSharedValue(0);
  const exit = useSharedValue(0);
  useEffect(() => {
    drop.value = withTiming(1, { duration: 520, easing: Easing.in(Easing.cubic) });
    grow.value = withDelay(540, withTiming(1, { duration: 1000, easing: Easing.out(Easing.back(1.6)) }));
    const id = setTimeout(() => {
      exit.value = withTiming(1, { duration: 460 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2600);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const scene = useAnimatedStyle(() => ({ opacity: 1 - exit.value }));
  const seedS = useAnimatedStyle(() => ({ opacity: 1 - Math.min(1, grow.value * 2.5), transform: [{ translateY: interpolate(drop.value, [0, 1], [-70, 0]) }] }));
  const stemS = useAnimatedStyle(() => ({ transform: [{ scaleY: grow.value }] }));
  const leafL = useAnimatedStyle(() => ({
    opacity: interpolate(grow.value, [0.45, 0.85], [0, 1], "clamp"),
    transform: [{ scale: interpolate(grow.value, [0.45, 1], [0, 1], "clamp") }, { rotate: "-38deg" }],
  }));
  const leafR = useAnimatedStyle(() => ({
    opacity: interpolate(grow.value, [0.45, 0.85], [0, 1], "clamp"),
    transform: [{ scale: interpolate(grow.value, [0.45, 1], [0, 1], "clamp") }, { rotate: "38deg" }],
  }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 140, height: 150, alignItems: "center", justifyContent: "flex-end" }, scene]}>
        <View style={{ position: "absolute", bottom: 0, width: 130, height: 24, backgroundColor: SOIL, borderWidth: 2.5, borderColor: INK, borderTopLeftRadius: 12, borderTopRightRadius: 12 }} />
        {/* the falling seed */}
        <Animated.View style={[{ position: "absolute", bottom: 14, width: 16, height: 22, backgroundColor: SEED_BROWN, borderWidth: 2.5, borderColor: INK, borderRadius: 8 }, seedS]} />
        {/* the sprout, growing from the soil line */}
        <Animated.View style={[{ position: "absolute", bottom: 20, width: 8, height: 74, backgroundColor: LEAF, borderWidth: 2, borderColor: INK, borderRadius: 4, transformOrigin: "center bottom", alignItems: "center" }, stemS]}>
          <Animated.View style={[{ position: "absolute", top: -4, left: -22, width: 30, height: 18, backgroundColor: LEAF, borderWidth: 2, borderColor: INK, borderTopLeftRadius: 18, borderBottomRightRadius: 18, borderTopRightRadius: 4, borderBottomLeftRadius: 4, transformOrigin: "right bottom" }, leafL]} />
          <Animated.View style={[{ position: "absolute", top: -4, right: -22, width: 30, height: 18, backgroundColor: LEAF, borderWidth: 2, borderColor: INK, borderTopRightRadius: 18, borderBottomLeftRadius: 18, borderTopLeftRadius: 4, borderBottomRightRadius: 4, transformOrigin: "left bottom" }, leafR]} />
        </Animated.View>
      </Animated.View>
    </View>
  );
}

// ---- HoneyDrip: a golden honey drop swells on a dipper and falls into a jar ----
const HONEY = "#f0a92b";
const HONEY_DK = "#d68a13";
export function HoneyDrip({ onDone }: { onDone?: () => void }) {
  const enter = useSharedValue(0);
  const swell = useSharedValue(0);
  const fall = useSharedValue(0);
  const exit = useSharedValue(0);
  useEffect(() => {
    enter.value = withTiming(1, { duration: 420, easing: Easing.out(Easing.back(1.5)) });
    swell.value = withDelay(480, withTiming(1, { duration: 700, easing: Easing.out(Easing.cubic) }));
    fall.value = withDelay(1220, withTiming(1, { duration: 620, easing: Easing.in(Easing.quad) }));
    const id = setTimeout(() => {
      exit.value = withTiming(1, { duration: 440 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2500);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const scene = useAnimatedStyle(() => ({ opacity: Math.min(1, enter.value * 1.6) * (1 - exit.value), transform: [{ scale: 0.7 + 0.3 * enter.value }] }));
  const dropS = useAnimatedStyle(() => ({
    opacity: interpolate(fall.value, [0.9, 1], [1, 0], "clamp"),
    transform: [{ translateY: interpolate(fall.value, [0, 1], [0, 78]) }, { scaleY: 0.4 + 0.6 * swell.value }],
  }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 150, height: 150, alignItems: "center" }, scene]}>
        {/* dipper handle */}
        <View style={{ position: "absolute", top: 4, width: 8, height: 40, backgroundColor: SEED_BROWN, borderWidth: 2, borderColor: INK, borderRadius: 4 }} />
        {/* dipper head */}
        <View style={{ position: "absolute", top: 40, width: 34, height: 26, backgroundColor: HONEY, borderWidth: 2.5, borderColor: INK, borderRadius: 8 }} />
        {/* the falling honey drop */}
        <Animated.View style={[{ position: "absolute", top: 64, width: 16, height: 22, backgroundColor: HONEY, borderWidth: 2.5, borderColor: INK, borderBottomLeftRadius: 9, borderBottomRightRadius: 9, borderTopLeftRadius: 9, borderTopRightRadius: 9 }, dropS]} />
        {/* the jar */}
        <View style={{ position: "absolute", bottom: 6, width: 62, height: 52, backgroundColor: HONEY_DK, borderWidth: 3, borderColor: INK, borderRadius: 12, alignItems: "center" }}>
          <View style={{ position: "absolute", top: -8, width: 40, height: 12, backgroundColor: PAPER, borderWidth: 2.5, borderColor: INK, borderRadius: 5 }} />
        </View>
      </Animated.View>
    </View>
  );
}

// ---- SunflowerGrow: a sunflower shoots up, petals fan out, the face smiles ----
const SUN_PETAL = "#f4c430";
const SUN_CENTER = "#7a4a28";
export function SunflowerGrow({ onDone }: { onDone?: () => void }) {
  const grow = useSharedValue(0);
  const bloom = useSharedValue(0);
  const sway = useSharedValue(0);
  const exit = useSharedValue(0);
  useEffect(() => {
    grow.value = withTiming(1, { duration: 780, easing: Easing.out(Easing.back(1.4)) });
    bloom.value = withDelay(700, withTiming(1, { duration: 620, easing: Easing.out(Easing.back(2)) }));
    sway.value = withDelay(1300, withRepeat(withSequence(withTiming(1, { duration: 900 }), withTiming(-1, { duration: 900 })), -1, true));
    const id = setTimeout(() => {
      exit.value = withTiming(1, { duration: 460 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2800);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const scene = useAnimatedStyle(() => ({ opacity: 1 - exit.value }));
  const stemS = useAnimatedStyle(() => ({ transform: [{ scaleY: grow.value }] }));
  const headS = useAnimatedStyle(() => ({
    opacity: interpolate(grow.value, [0.7, 1], [0, 1], "clamp"),
    transform: [{ scale: bloom.value }, { rotate: `${sway.value * 6}deg` }],
  }));
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}>
      <Animated.View style={[{ width: 160, height: 180, alignItems: "center", justifyContent: "flex-end" }, scene]}>
        <View style={{ position: "absolute", bottom: 0, width: 130, height: 22, backgroundColor: SOIL, borderWidth: 2.5, borderColor: INK, borderTopLeftRadius: 12, borderTopRightRadius: 12 }} />
        <Animated.View style={[{ position: "absolute", bottom: 18, width: 9, height: 108, backgroundColor: LEAF, borderWidth: 2, borderColor: INK, borderRadius: 4, transformOrigin: "center bottom", alignItems: "center" }, stemS]}>
          <View style={{ position: "absolute", bottom: 34, left: -26, width: 30, height: 16, backgroundColor: LEAF, borderWidth: 2, borderColor: INK, borderTopLeftRadius: 16, borderBottomRightRadius: 16, transform: [{ rotate: "-28deg" }] }} />
          {/* flower head, anchored to the top of the stem */}
          <Animated.View style={[{ position: "absolute", top: -58, width: 96, height: 96, alignItems: "center", justifyContent: "center" }, headS]}>
            {Array.from({ length: 12 }).map((_, i) => (
              <View key={i} style={{ position: "absolute", width: 96, height: 96, alignItems: "center", transform: [{ rotate: `${i * 30}deg` }] }}>
                <View style={{ width: 16, height: 30, backgroundColor: SUN_PETAL, borderWidth: 2, borderColor: INK, borderTopLeftRadius: 9, borderTopRightRadius: 9, borderBottomLeftRadius: 4, borderBottomRightRadius: 4 }} />
              </View>
            ))}
            <View style={{ width: 46, height: 46, borderRadius: 23, backgroundColor: SUN_CENTER, borderWidth: 3, borderColor: INK, alignItems: "center", justifyContent: "center", flexDirection: "row", gap: 8 }}>
              <View style={{ width: 5, height: 5, borderRadius: 3, backgroundColor: PAPER }} />
              <View style={{ width: 5, height: 5, borderRadius: 3, backgroundColor: PAPER }} />
            </View>
          </Animated.View>
        </Animated.View>
      </Animated.View>
    </View>
  );
}

export const DELIGHT_POOL = [
  TractorDriveBy, LeafBurst, GrowingPlant, Bee, Butterfly, Sun, WateringCan, Wheat,
  Drone, Windmill, RainCloud, Ladybug, Snail, Dragonfly,
  CarrotPull, Beehive, AppleWorm,
  Corn, Grapes, Pumpkin, Mushrooms,
  // New delights (#15):
  SeedSprout, HoneyDrip, SunflowerGrow,
  // Removed by request (#13): Orange, Lemon, Kiwi, Feijoa, Watermelon, Cherries.
  // Parked for later: Hen, Chick, Sheep, Rainbow, Fireflies,
];

export function RandomCelebration({ onDone }: { onDone?: () => void }) {
  const [Pick] = useState(() => DELIGHT_POOL[Math.floor(Math.random() * DELIGHT_POOL.length)]);
  return <Pick onDone={onDone} />;
}
