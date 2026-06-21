import { useEffect, useState } from "react";
import { StyleSheet } from "react-native";
import Animated, {
  runOnJS,
  useAnimatedStyle,
  useSharedValue,
  withRepeat,
  withSequence,
  withSpring,
  withTiming,
} from "react-native-reanimated";

const STAGES = ["🌱", "🌿", "🪴"];

/**
 * A cheerful seedling that grows through stages (sprout → leaf → potted plant)
 * with a springy pop and a gentle sway. Emoji-based so it always renders crisp.
 * A warm welcome flourish on app open.
 */
export function GrowingPlant({ onDone }: { onDone?: () => void }) {
  const [stage, setStage] = useState(0);
  const scale = useSharedValue(0);
  const sway = useSharedValue(0);
  const fade = useSharedValue(1);

  useEffect(() => {
    const pop = () => {
      scale.value = withSequence(withSpring(1.18, { damping: 6, stiffness: 210 }), withSpring(1, { damping: 10 }));
    };
    scale.value = withSpring(1, { damping: 9, stiffness: 150 });
    sway.value = withRepeat(withSequence(withTiming(1, { duration: 650 }), withTiming(-1, { duration: 650 })), -1, true);

    const t1 = setTimeout(() => { setStage(1); pop(); }, 650);
    const t2 = setTimeout(() => { setStage(2); pop(); }, 1300);
    const t3 = setTimeout(() => {
      fade.value = withTiming(0, { duration: 480 }, (f) => {
        if (f && onDone) runOnJS(onDone)();
      });
    }, 2300);
    return () => {
      clearTimeout(t1);
      clearTimeout(t2);
      clearTimeout(t3);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const style = useAnimatedStyle(() => ({
    opacity: fade.value,
    transform: [{ scale: scale.value }, { rotate: `${sway.value * 5}deg` }],
  }));

  return (
    <Animated.View
      pointerEvents="none"
      style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center", zIndex: 80 }]}
    >
      <Animated.Text style={[{ fontSize: 104 }, style]}>{STAGES[stage]}</Animated.Text>
    </Animated.View>
  );
}
