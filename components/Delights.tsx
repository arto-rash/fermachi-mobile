import { useEffect, useState } from "react";
import { Dimensions, StyleSheet, View } from "react-native";
import Animated, {
  Easing,
  interpolate,
  runOnJS,
  useAnimatedStyle,
  useSharedValue,
  withTiming,
} from "react-native-reanimated";
import { LeafBurst } from "./LeafBurst";
import { TractorDriveBy } from "./TractorDriveBy";

const { width: W, height: H } = Dimensions.get("window");

// ---- Emoji fly-by (bee / butterfly drift across the screen) -----------
function EmojiFlyBy({
  emoji,
  onDone,
  duration = 2200,
  amp = 36,
  size = 46,
  yFrac = 0.5,
  waves = 3,
}: {
  emoji: string;
  onDone?: () => void;
  duration?: number;
  amp?: number;
  size?: number;
  yFrac?: number;
  waves?: number;
}) {
  const p = useSharedValue(0);
  useEffect(() => {
    p.value = withTiming(1, { duration, easing: Easing.inOut(Easing.quad) }, (f) => {
      if (f && onDone) runOnJS(onDone)();
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const style = useAnimatedStyle(() => {
    const x = interpolate(p.value, [0, 1], [-90, W + 90]);
    const y = H * yFrac + Math.sin(p.value * Math.PI * waves) * amp;
    return { transform: [{ translateX: x }, { translateY: y }] };
  });
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { zIndex: 80 }]}>
      <Animated.Text style={[{ position: "absolute", fontSize: size }, style]}>{emoji}</Animated.Text>
    </View>
  );
}

export function BeeFlyBy({ onDone }: { onDone?: () => void }) {
  return <EmojiFlyBy emoji="🐝" onDone={onDone} duration={2000} amp={46} waves={5} size={40} yFrac={0.44} />;
}
export function ButterflyFlyBy({ onDone }: { onDone?: () => void }) {
  return <EmojiFlyBy emoji="🦋" onDone={onDone} duration={2700} amp={58} waves={3} size={46} yFrac={0.5} />;
}

// ---- Emoji burst (flowers / stars fly out and fall) -------------------
function EmojiBurst({ emojis, onDone, count = 14, size = 30 }: { emojis: string[]; onDone?: () => void; count?: number; size?: number }) {
  useEffect(() => {
    const id = setTimeout(() => onDone?.(), 1800);
    return () => clearTimeout(id);
  }, [onDone]);
  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { zIndex: 80 }]}>
      {Array.from({ length: count }).map((_, i) => (
        <BurstParticle key={i} i={i} total={count} emoji={emojis[i % emojis.length]} size={size} />
      ))}
    </View>
  );
}

function BurstParticle({ i, total, emoji, size }: { i: number; total: number; emoji: string; size: number }) {
  const p = useSharedValue(0);
  useEffect(() => {
    p.value = withTiming(1, { duration: 1300 + (i % 5) * 110, easing: Easing.out(Easing.quad) });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const angle = (i / total) * Math.PI * 2 + (i % 3) * 0.4;
  const dist = 100 + (i % 4) * 42;
  const sx = W / 2;
  const sy = H * 0.42;
  const dir = i % 2 === 0 ? 1 : -1;
  const style = useAnimatedStyle(() => {
    const t = p.value;
    const out = Math.min(t * 2, 1);
    const x = Math.cos(angle) * dist * out;
    const y = Math.sin(angle) * dist * out + t * t * 300;
    return {
      opacity: t < 0.82 ? 1 : Math.max(0, (1 - t) / 0.18),
      transform: [{ translateX: x }, { translateY: y }, { rotate: `${dir * t * 360}deg` }],
    };
  });
  return <Animated.Text style={[{ position: "absolute", left: sx - size / 2, top: sy - size / 2, fontSize: size }, style]}>{emoji}</Animated.Text>;
}

export function FlowerBurst({ onDone }: { onDone?: () => void }) {
  return <EmojiBurst emojis={["🌸", "🌼", "🌻", "🌷", "🌹"]} onDone={onDone} count={14} size={30} />;
}
export function StarBurst({ onDone }: { onDone?: () => void }) {
  return <EmojiBurst emojis={["⭐", "✨", "🌟", "💫"]} onDone={onDone} count={16} size={26} />;
}

// ---- Random pick (a different delight each time) ----------------------
export const DELIGHT_POOL = [TractorDriveBy, LeafBurst, BeeFlyBy, ButterflyFlyBy, FlowerBurst, StarBurst];

export function RandomCelebration({ onDone }: { onDone?: () => void }) {
  const [Pick] = useState(() => DELIGHT_POOL[Math.floor(Math.random() * DELIGHT_POOL.length)]);
  return <Pick onDone={onDone} />;
}
