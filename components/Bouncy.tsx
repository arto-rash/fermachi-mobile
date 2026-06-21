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
  scaleTo = 0.98,
  ...rest
}: PressableProps & { scaleTo?: number; style?: StyleProp<ViewStyle> }) {
  const scale = useSharedValue(1);
  const animStyle = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));

  return (
    <AnimatedPressable
      // Gentle, high-damping press (barely any overshoot) so it feels premium,
      // not jumpy.
      onPressIn={() => {
        scale.value = withSpring(scaleTo, { damping: 26, stiffness: 300 });
      }}
      onPressOut={() => {
        scale.value = withSpring(1, { damping: 24, stiffness: 280 });
      }}
      style={[style, animStyle]}
      {...rest}
    >
      {children as ReactNode}
    </AnimatedPressable>
  );
}
