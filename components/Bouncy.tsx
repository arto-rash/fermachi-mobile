import type { ReactNode } from "react";
import { Pressable, type PressableProps, type StyleProp, type ViewStyle } from "react-native";
import Animated, { useAnimatedStyle, useSharedValue, withSpring } from "react-native-reanimated";

const AnimatedPressable = Animated.createAnimatedComponent(Pressable);

/**
 * A Pressable that springs down a touch when pressed and bounces back, for a
 * tactile, playful feel. Drop-in replacement for <Pressable> on tappable cards.
 */
export function Bouncy({
  children,
  style,
  scaleTo = 0.96,
  ...rest
}: PressableProps & { scaleTo?: number; style?: StyleProp<ViewStyle> }) {
  const scale = useSharedValue(1);
  const animStyle = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));

  return (
    <AnimatedPressable
      onPressIn={() => {
        scale.value = withSpring(scaleTo, { damping: 18, stiffness: 320 });
      }}
      onPressOut={() => {
        scale.value = withSpring(1, { damping: 13, stiffness: 260 });
      }}
      style={[style, animStyle]}
      {...rest}
    >
      {children as ReactNode}
    </AnimatedPressable>
  );
}
