import { Ionicons } from "@expo/vector-icons";
import { useRouter } from "expo-router";
import { useState } from "react";
import { Pressable, ScrollView, Text, View } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { BrandMark } from "@/components/Brand";
import { IntroSlides } from "@/components/IntroSlides";
import { Button, Card, Field, Muted } from "@/components/ui";
import { useT } from "@/lib/locale";
import { colors, font, radius, spacing } from "@/theme";

/**
 * Read-only demo of the first-run experience (intro slides + sign-up form) for an
 * already-signed-in user. Self-contained: it lives outside the (auth)/onboarding
 * route groups so the auth gate never redirects away from it, and it touches no
 * auth state or onboarding flags.
 */
export default function DemoWalkthrough() {
  const t = useT();
  const router = useRouter();
  const [showSignup, setShowSignup] = useState(false);
  const close = () => router.back();

  return (
    <SafeAreaView style={{ flex: 1, backgroundColor: colors.background }}>
      {!showSignup ? (
        <IntroSlides onSkip={close} onFinish={() => setShowSignup(true)} finishLabelKey="tour.demoSeeSignup" />
      ) : (
        <ScrollView contentContainerStyle={{ padding: spacing.xl, gap: spacing.lg }} keyboardShouldPersistTaps="handled">
          <Pressable onPress={close} style={{ flexDirection: "row", alignItems: "center", gap: 4 }}>
            <Ionicons name="chevron-back" size={20} color={colors.muted} />
            <Muted>{t("tour.demoClose")}</Muted>
          </Pressable>

          <BrandMark size={44} />
          <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.foreground }}>{t("tour.demoSignupTitle")}</Text>

          <View style={{ flexDirection: "row", gap: spacing.sm, alignItems: "center", backgroundColor: colors.primarySoft, borderRadius: radius.md, padding: spacing.md }}>
            <Ionicons name="information-circle-outline" size={18} color={colors.primary} />
            <Text style={{ flex: 1, color: colors.primary, fontSize: font.sm, fontWeight: "600" }}>{t("tour.demoSignupNote")}</Text>
          </View>

          {/* Static preview of the real sign-up form (non-editable). */}
          <Card style={{ gap: spacing.md }}>
            <Field label={t("auth.fullName")} placeholder="Aysel Məmmədova" value="" editable={false} />
            <Field label={t("auth.email")} placeholder="you@example.com" value="" editable={false} />
            <Field label={t("auth.phone")} placeholder="+994 50 123 45 67" value="" editable={false} />
            <Field label={t("auth.password")} placeholder="••••••••" value="" editable={false} secureTextEntry />
            <Button title={t("auth.createAccount")} full onPress={() => undefined} />
            <View style={{ flexDirection: "row", justifyContent: "center", gap: 6 }}>
              <Muted>{t("auth.alreadyHaveAccount")}</Muted>
              <Text style={{ color: colors.primary, fontWeight: "700", fontSize: font.sm }} onPress={close}>
                {t("auth.signIn")}
              </Text>
            </View>
          </Card>

          <Button title={t("tour.demoClose")} variant="outline" full onPress={close} />
        </ScrollView>
      )}
    </SafeAreaView>
  );
}
