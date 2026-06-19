import { useRef, useState } from "react";
import {
  View,
  Text,
  ScrollView,
  Pressable,
  useWindowDimensions,
  type NativeScrollEvent,
  type NativeSyntheticEvent,
} from "react-native";
import { useRouter } from "expo-router";
import { Ionicons } from "@expo/vector-icons";
import { SafeAreaView } from "react-native-safe-area-context";
import { Button } from "@/components/ui";
import { useT } from "@/lib/locale";
import { useOnboarding } from "@/lib/onboarding";
import { colors, spacing, font } from "@/theme";

// Each slide pairs an icon with a localized title/body (onboarding.s{n}Title/Body).
const SLIDES = [
  { key: "s1", icon: "storefront-outline" },
  { key: "s2", icon: "construct-outline" },
  { key: "s3", icon: "cash-outline" },
  { key: "s4", icon: "sparkles-outline" },
] as const;

export default function Onboarding() {
  const t = useT();
  const router = useRouter();
  const { complete } = useOnboarding();
  const { width } = useWindowDimensions();
  const scrollRef = useRef<ScrollView>(null);
  const [index, setIndex] = useState(0);
  const isLast = index >= SLIDES.length - 1;

  async function finish() {
    await complete();
    router.replace("/(auth)/login");
  }

  function next() {
    if (isLast) {
      void finish();
      return;
    }
    const to = index + 1;
    scrollRef.current?.scrollTo({ x: to * width, animated: true });
    setIndex(to);
  }

  function onScroll(e: NativeSyntheticEvent<NativeScrollEvent>) {
    const i = Math.round(e.nativeEvent.contentOffset.x / Math.max(width, 1));
    if (i !== index) setIndex(i);
  }

  return (
    <SafeAreaView style={{ flex: 1, backgroundColor: colors.background }}>
      <View style={{ flexDirection: "row", justifyContent: "flex-end", paddingHorizontal: spacing.lg, paddingTop: spacing.sm }}>
        <Pressable onPress={finish} accessibilityRole="button" hitSlop={10}>
          <Text style={{ color: colors.muted, fontSize: font.md, fontWeight: "600" }}>{t("onboarding.skip")}</Text>
        </Pressable>
      </View>

      <ScrollView
        ref={scrollRef}
        horizontal
        pagingEnabled
        showsHorizontalScrollIndicator={false}
        onScroll={onScroll}
        scrollEventThrottle={16}
        style={{ flex: 1 }}
      >
        {SLIDES.map((s) => (
          <View
            key={s.key}
            style={{ width, alignItems: "center", justifyContent: "center", paddingHorizontal: spacing.xl, gap: spacing.lg }}
          >
            <View
              style={{
                width: 132,
                height: 132,
                borderRadius: 66,
                backgroundColor: colors.primarySoft,
                alignItems: "center",
                justifyContent: "center",
              }}
            >
              <Ionicons name={s.icon} size={60} color={colors.primary} />
            </View>
            <Text style={{ fontSize: font.xxl, fontWeight: "800", color: colors.foreground, textAlign: "center" }}>
              {t(`onboarding.${s.key}Title`)}
            </Text>
            <Text style={{ fontSize: font.md, color: colors.muted, textAlign: "center", lineHeight: 22, maxWidth: 360 }}>
              {t(`onboarding.${s.key}Body`)}
            </Text>
          </View>
        ))}
      </ScrollView>

      <View style={{ flexDirection: "row", justifyContent: "center", gap: 8, paddingVertical: spacing.md }}>
        {SLIDES.map((_, i) => (
          <View
            key={i}
            style={{
              width: i === index ? 22 : 8,
              height: 8,
              borderRadius: 4,
              backgroundColor: i === index ? colors.primary : colors.border,
            }}
          />
        ))}
      </View>

      <View style={{ paddingHorizontal: spacing.lg, paddingBottom: spacing.xl }}>
        <Button title={isLast ? t("onboarding.getStarted") : t("onboarding.next")} icon={isLast ? "arrow-forward" : undefined} full onPress={next} />
      </View>
    </SafeAreaView>
  );
}
