import { Ionicons } from "@expo/vector-icons";
import { useEffect } from "react";
import { Text, View } from "react-native";
import Animated, {
  useAnimatedStyle,
  useSharedValue,
  withRepeat,
  withSequence,
  withTiming,
} from "react-native-reanimated";
import { Bouncy } from "@/components/Bouncy";
import { useT } from "@/lib/locale";
import { colors, font, radius, shadow, spacing } from "@/theme";

/**
 * The gold FermachiAI panel with the bobbing mascot. Extracted from the old
 * home screen so Home (now the marketplace) can keep it above the listings.
 */
export function AiBanner({ onPress }: { onPress: () => void }) {
  const t = useT();
  return (
    <Bouncy
      onPress={onPress}
      accessibilityRole="button"
      style={{
        backgroundColor: colors.accent,
        borderRadius: radius.xl,
        padding: spacing.lg,
        flexDirection: "row",
        alignItems: "center",
        gap: spacing.md,
        overflow: "hidden",
        ...shadow.card,
      }}
    >
      <View style={{ flex: 1, gap: 2 }}>
        <Text style={{ fontSize: font.lg, fontWeight: "800", color: "#33240a" }}>{t("ai.title")}</Text>
        <Text style={{ fontSize: font.sm, color: "#52400f" }}>{t("ai.subtitle")}</Text>
      </View>
      <MiniBot />
      <Ionicons name="chevron-forward" size={20} color="#52400f" />
    </Bouncy>
  );
}

/** Tiny geometric robot with a gentle bob and a blink — the app's guide mascot. */
function MiniBot() {
  const bob = useSharedValue(0);
  const eye = useSharedValue(1);

  useEffect(() => {
    bob.value = withRepeat(
      withSequence(withTiming(-4, { duration: 1000 }), withTiming(0, { duration: 1000 })),
      -1,
      true,
    );
    eye.value = withRepeat(
      withSequence(
        withTiming(1, { duration: 2400 }),
        withTiming(0.12, { duration: 90 }),
        withTiming(1, { duration: 140 }),
      ),
      -1,
      false,
    );
  }, [bob, eye]);

  const bodyStyle = useAnimatedStyle(() => ({ transform: [{ translateY: bob.value }] }));
  const eyeStyle = useAnimatedStyle(() => ({ transform: [{ scaleY: eye.value }] }));

  const shell = "#fffdf6";
  const dark = "#33240a";

  return (
    <Animated.View style={[{ alignItems: "center" }, bodyStyle]}>
      {/* antenna */}
      <View style={{ width: 7, height: 7, borderRadius: 4, backgroundColor: dark, marginBottom: 1 }} />
      <View style={{ width: 3, height: 7, backgroundColor: dark, borderRadius: 2, marginBottom: 1 }} />
      {/* head */}
      <View
        style={{
          width: 46,
          height: 34,
          borderRadius: 11,
          backgroundColor: shell,
          alignItems: "center",
          justifyContent: "center",
          flexDirection: "row",
          gap: 9,
        }}
      >
        <Animated.View style={[{ width: 8, height: 13, borderRadius: 4, backgroundColor: dark }, eyeStyle]} />
        <Animated.View style={[{ width: 8, height: 13, borderRadius: 4, backgroundColor: dark }, eyeStyle]} />
      </View>
      {/* body */}
      <View
        style={{
          width: 34,
          height: 16,
          borderBottomLeftRadius: 9,
          borderBottomRightRadius: 9,
          borderTopLeftRadius: 4,
          borderTopRightRadius: 4,
          backgroundColor: shell,
          marginTop: 2,
          alignItems: "center",
          justifyContent: "center",
        }}
      >
        <View style={{ width: 14, height: 4, borderRadius: 2, backgroundColor: colors.accent }} />
      </View>
    </Animated.View>
  );
}
