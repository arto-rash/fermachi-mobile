import { useEffect } from "react";
import { Dimensions, StyleSheet, View } from "react-native";
import Animated, { Easing, useAnimatedStyle, useSharedValue, withTiming } from "react-native-reanimated";

const { width: W, height: H } = Dimensions.get("window");
const INK = "#2b2a26";
const COLORS = ["#5fb83d", "#3f9a57", "#7ac74f", "#e0a92e", "#2f8f4f"];
const N = 16;

/**
 * A burst of paper leaves that fly outward, then flutter down and fade — a happy
 * reward for a completed/paid/reviewed booking. Reanimated + Views, ships OTA.
 */
export function LeafBurst({ onDone }: { onDone?: () => void }) {
  useEffect(() => {
    const id = setTimeout(() => onDone?.(), 1700);
    return () => clearTimeout(id);
  }, [onDone]);

  return (
    <View pointerEvents="none" style={[StyleSheet.absoluteFillObject, { zIndex: 90 }]}>
      {Array.from({ length: N }).map((_, i) => (
        <Leaf key={i} i={i} />
      ))}
    </View>
  );
}

function Leaf({ i }: { i: number }) {
  const p = useSharedValue(0);
  useEffect(() => {
    p.value = withTiming(1, { duration: 1300 + (i % 5) * 120, easing: Easing.out(Easing.quad) });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const color = COLORS[i % COLORS.length];
  const angle = (i / N) * Math.PI * 2 + (i % 3) * 0.3;
  const dist = 90 + (i % 4) * 40;
  const startX = W / 2;
  const startY = H * 0.42;
  const dir = i % 2 === 0 ? 1 : -1;

  const style = useAnimatedStyle(() => {
    const t = p.value;
    const out = Math.min(t * 2, 1); // fly out fast in the first half
    const x = Math.cos(angle) * dist * out;
    const y = Math.sin(angle) * dist * out + t * t * 280; // gravity drags them down
    const rot = dir * (t * 540 + Math.sin(t * 12) * 30); // tumbling flutter
    return {
      opacity: t < 0.82 ? 1 : Math.max(0, (1 - t) / 0.18),
      transform: [{ translateX: x }, { translateY: y }, { rotate: `${rot}deg` }],
    };
  });

  return (
    <Animated.View
      style={[
        {
          position: "absolute",
          left: startX - 11,
          top: startY - 7,
          width: 22,
          height: 14,
          backgroundColor: color,
          borderWidth: 1.5,
          borderColor: INK,
          borderTopLeftRadius: 12,
          borderBottomRightRadius: 12,
          borderTopRightRadius: 3,
          borderBottomLeftRadius: 3,
        },
        style,
      ]}
    />
  );
}
