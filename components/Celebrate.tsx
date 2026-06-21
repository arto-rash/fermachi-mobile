import { Ionicons } from "@expo/vector-icons";
import { useEffect } from "react";
import { StyleSheet, View } from "react-native";
import Animated, {
  Easing,
  useAnimatedStyle,
  useSharedValue,
  withDelay,
  withSequence,
  withSpring,
  withTiming,
} from "react-native-reanimated";
import { colors } from "@/theme";

const DOTS = [
  { color: "#1f6b3a", angle: -90 },
  { color: "#5fb83d", angle: -30 },
  { color: "#f0a92e", angle: 30 },
  { color: "#2f9ed6", angle: 90 },
  { color: "#199e7e", angle: 150 },
  { color: "#f0a92e", angle: 210 },
  { color: "#5fb83d", angle: -150 },
  { color: "#2f9ed6", angle: 250 },
];

/** A quick checkmark-pop + dot-burst overlay for happy moments. */
export function Celebrate({ onDone }: { onDone?: () => void }) {
  const scale = useSharedValue(0);
  const opacity = useSharedValue(0);

  useEffect(() => {
    opacity.value = withTiming(1, { duration: 120 });
    scale.value = withSequence(withSpring(1.15, { damping: 8, stiffness: 180 }), withSpring(1, { damping: 12 }));
    const id = setTimeout(() => onDone?.(), 950);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const checkStyle = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }], opacity: opacity.value }));

  return (
    <View
      style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 50 }]}
      pointerEvents="none"
    >
      {DOTS.map((d, i) => (
        <Dot key={i} color={d.color} angle={d.angle} />
      ))}
      <Animated.View
        style={[
          {
            width: 96,
            height: 96,
            borderRadius: 48,
            backgroundColor: colors.primary,
            alignItems: "center",
            justifyContent: "center",
            shadowColor: colors.primary,
            shadowOpacity: 0.5,
            shadowRadius: 20,
            shadowOffset: { width: 0, height: 10 },
            elevation: 8,
          },
          checkStyle,
        ]}
      >
        <Ionicons name="checkmark" size={56} color="#fff" />
      </Animated.View>
    </View>
  );
}

function Dot({ color, angle }: { color: string; angle: number }) {
  const p = useSharedValue(0);
  useEffect(() => {
    p.value = withDelay(60, withTiming(1, { duration: 650, easing: Easing.out(Easing.cubic) }));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  const rad = (angle * Math.PI) / 180;
  const dist = 92;
  const style = useAnimatedStyle(() => ({
    opacity: 1 - p.value,
    transform: [
      { translateX: Math.cos(rad) * dist * p.value },
      { translateY: Math.sin(rad) * dist * p.value },
      { scale: 1 - p.value * 0.4 },
    ],
  }));
  return <Animated.View style={[{ position: "absolute", width: 12, height: 12, borderRadius: 6, backgroundColor: color }, style]} />;
}
