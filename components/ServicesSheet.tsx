import { Ionicons } from "@expo/vector-icons";
import { useRouter } from "expo-router";
import { useEffect, useState } from "react";
import { Pressable, Text, View } from "react-native";
import Animated, {
  Easing,
  runOnJS,
  useAnimatedStyle,
  useSharedValue,
  withTiming,
} from "react-native-reanimated";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { useT } from "@/lib/locale";
import { colors, font, radius, shadow, spacing } from "@/theme";

// One place that lists everything you can do in the app, opened by the big "+"
// in the tab bar. Every row is a single tap to a single destination — the same
// pattern low-tech users already know from banking/government apps.
type SheetRow = {
  key: string;
  labelKey: string;
  icon: keyof typeof Ionicons.glyphMap;
  path: string;
};

const ROWS: SheetRow[] = [
  { key: "order", labelKey: "home.placeAnOrder", icon: "cart", path: "/book" },
  { key: "request", labelKey: "home.postRequest", icon: "megaphone", path: "/book?mode=request" },
  { key: "listing", labelKey: "home.postListing", icon: "pricetag", path: "/listings/new" },
  { key: "auctions", labelKey: "auction.title", icon: "hammer", path: "/auctions" },
  { key: "weather", labelKey: "weather.title", icon: "partly-sunny", path: "/weather" },
  { key: "myAuctions", labelKey: "auction.mine", icon: "ribbon", path: "/auctions/mine" },
  { key: "ai", labelKey: "ai.title", icon: "sparkles", path: "/ai?new=1" },
  { key: "farms", labelKey: "tabs.farms", icon: "map", path: "/(tabs)/farms" },
  { key: "equipment", labelKey: "equipment.myEquipment", icon: "construct", path: "/equipment" },
  { key: "support", labelKey: "support.title", icon: "chatbubbles", path: "/support" },
];

const SHEET_TRAVEL = 560;

export function ServicesSheet({ open, onClose }: { open: boolean; onClose: () => void }) {
  const router = useRouter();
  const t = useT();
  const insets = useSafeAreaInsets();
  // Stay mounted through the closing animation, then unmount for real.
  const [visible, setVisible] = useState(open);
  const progress = useSharedValue(0);

  useEffect(() => {
    if (open) {
      setVisible(true);
      // Pure ease-out, zero bounce: the sheet glides up and stops.
      progress.value = withTiming(1, { duration: 260, easing: Easing.out(Easing.cubic) });
    } else {
      progress.value = withTiming(0, { duration: 190, easing: Easing.in(Easing.quad) }, (done) => {
        if (done) runOnJS(setVisible)(false);
      });
    }
  }, [open, progress]);

  const backdropStyle = useAnimatedStyle(() => ({ opacity: progress.value * 0.45 }));
  const sheetStyle = useAnimatedStyle(() => ({
    transform: [{ translateY: (1 - progress.value) * SHEET_TRAVEL }],
  }));

  if (!visible) return null;

  function go(path: string) {
    onClose();
    router.push(path as never);
  }

  return (
    <View style={{ position: "absolute", top: 0, right: 0, bottom: 0, left: 0, zIndex: 60, elevation: 60 }}>
      <Animated.View
        style={[{ position: "absolute", top: 0, right: 0, bottom: 0, left: 0, backgroundColor: "#0c1710" }, backdropStyle]}
      >
        <Pressable
          accessibilityRole="button"
          accessibilityLabel={t("common.cancel")}
          onPress={onClose}
          style={{ flex: 1 }}
        />
      </Animated.View>

      <Animated.View
        style={[
          {
            position: "absolute",
            left: 0,
            right: 0,
            bottom: 0,
            backgroundColor: colors.card,
            borderTopLeftRadius: 28,
            borderTopRightRadius: 28,
            paddingTop: spacing.sm,
            paddingHorizontal: spacing.lg,
            paddingBottom: insets.bottom + spacing.lg,
          },
          shadow.raised,
          sheetStyle,
        ]}
      >
        <View
          style={{
            alignSelf: "center",
            width: 40,
            height: 4,
            borderRadius: 2,
            backgroundColor: colors.border,
            marginBottom: spacing.md,
          }}
        />
        <Text
          style={{
            fontSize: font.xl,
            fontWeight: "800",
            color: colors.foreground,
            marginBottom: spacing.sm,
          }}
        >
          {t("home.services")}
        </Text>

        {ROWS.map((row, i) => (
          <Pressable
            key={row.key}
            accessibilityRole="button"
            onPress={() => go(row.path)}
            style={({ pressed }) => ({
              flexDirection: "row",
              alignItems: "center",
              gap: spacing.md,
              paddingVertical: 11,
              borderTopWidth: i === 0 ? 0 : 1,
              borderTopColor: colors.borderSoft,
              opacity: pressed ? 0.6 : 1,
            })}
          >
            <View
              style={{
                width: 44,
                height: 44,
                borderRadius: radius.lg,
                backgroundColor: colors.primarySoft,
                alignItems: "center",
                justifyContent: "center",
              }}
            >
              <Ionicons name={row.icon} size={21} color={colors.primary} />
            </View>
            <Text style={{ flex: 1, fontSize: font.md, fontWeight: "600", color: colors.foreground }}>
              {t(row.labelKey)}
            </Text>
            <Ionicons name="chevron-forward" size={18} color={colors.mutedSoft} />
          </Pressable>
        ))}
      </Animated.View>
    </View>
  );
}
