import { Link } from "expo-router";
import { useState } from "react";
import {
  KeyboardAvoidingView,
  Platform,
  Pressable,
  ScrollView,
  Text,
  View,
} from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import Animated, { FadeInDown } from "react-native-reanimated";
import { LogoMark } from "@/components/LogoMark";
import { PhoneField } from "@/components/PhoneField";
import { Body, Button, Card, Field, Muted } from "@/components/ui";
import { ApiError } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { colors, font, shadow, spacing } from "@/theme";

const DEMO = [
  // Three interchangeable members (anyone can buy and sell) + an admin, matching
  // the web demo logins and the numbers in DemoDataSeeder. All passwords are
  // `password`.
  { label: "Üzv 1", phone: "+994501000001" },
  { label: "Üzv 2", phone: "+994501000002" },
  { label: "Üzv 3", phone: "+994501000003" },
  { label: "Admin", phone: "+994501000000" },
];

/** The green hero canvas shared by the auth screens — same voice as Home. */
export function AuthHero({ subtitle }: { subtitle: string }) {
  const insets = useSafeAreaInsets();
  return (
    <View
      style={{
        backgroundColor: colors.primary,
        paddingTop: insets.top + spacing.xxl,
        paddingHorizontal: spacing.xl,
        paddingBottom: 44 + spacing.xl,
        borderBottomLeftRadius: 30,
        borderBottomRightRadius: 30,
        alignItems: "center",
        overflow: "hidden",
      }}
    >
      {/* Reversed (cream) mark so all tiles read on the green hero. */}
      <LogoMark size={52} reversed />
      <Text style={{ marginTop: spacing.md, fontSize: font.xxl, fontWeight: "800", color: "#fff", letterSpacing: -0.4 }}>
        Fermachi
      </Text>
      <Text style={{ marginTop: 4, fontSize: font.sm, color: "rgba(255,255,255,0.8)", textAlign: "center", maxWidth: 300 }}>
        {subtitle}
      </Text>
    </View>
  );
}

export default function LoginScreen() {
  const { signIn } = useAuth();
  const t = useT();
  const [phone, setPhone] = useState("");
  const [password, setPassword] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function onSubmit() {
    setError(null);
    if (!phone || !password) {
      setError(t("auth.enterCredentials"));
      return;
    }
    setSubmitting(true);
    try {
      await signIn(phone, password);
      // RootNavigator handles the redirect on auth state change.
    } catch (e) {
      const msg =
        e instanceof ApiError
          ? e.errors?.phone?.[0] ?? e.message
          : t("auth.couldNotSignIn");
      setError(msg);
    } finally {
      setSubmitting(false);
    }
  }

  function fillDemo(demoPhone: string) {
    setPhone(demoPhone);
    setPassword("password");
    setError(null);
  }

  return (
    <KeyboardAvoidingView
      style={{ flex: 1, backgroundColor: colors.background }}
      behavior={Platform.OS === "ios" ? "padding" : "height"}
    >
      <ScrollView
        contentContainerStyle={{ flexGrow: 1, paddingBottom: spacing.xxl }}
        keyboardShouldPersistTaps="handled"
      >
        <AuthHero subtitle={t("auth.intro")} />

        <View style={{ paddingHorizontal: spacing.xl, marginTop: -44, gap: spacing.lg }}>
          <Animated.View entering={FadeInDown.duration(320)}>
            <Card style={{ gap: spacing.lg, ...shadow.raised }}>
              <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground }}>
                {t("auth.signIn")}
              </Text>

              <PhoneField label={t("auth.phone")} value={phone} onChangeE164={setPhone} />
              <Field
                label={t("auth.password")}
                placeholder="••••••••"
                secureTextEntry
                value={password}
                onChangeText={setPassword}
                onSubmitEditing={onSubmit}
                returnKeyType="go"
              />

              {error && <Text style={{ color: colors.danger, fontSize: font.sm }}>{error}</Text>}

              <Button title={t("auth.signIn")} onPress={onSubmit} loading={submitting} full />

              <Link href="/(auth)/forgot-password" asChild>
                <Pressable hitSlop={8}>
                  <Text style={{ color: colors.primary, fontWeight: "600", fontSize: font.sm, textAlign: "center" }}>
                    {t("auth.forgotPassword")}
                  </Text>
                </Pressable>
              </Link>

              <View style={{ flexDirection: "row", justifyContent: "center", gap: 6 }}>
                <Muted>{t("auth.newHere")}</Muted>
                <Link href="/(auth)/register" asChild>
                  <Pressable>
                    <Text style={{ color: colors.primary, fontWeight: "700", fontSize: font.sm }}>
                      {t("auth.createAccount")}
                    </Text>
                  </Pressable>
                </Link>
              </View>
            </Card>
          </Animated.View>

          <Animated.View entering={FadeInDown.delay(80).duration(320)} style={{ gap: spacing.sm }}>
            <Muted style={{ textAlign: "center" }}>{t("auth.demoAccounts")}</Muted>
            <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm, justifyContent: "center" }}>
              {DEMO.map((d) => (
                <Pressable
                  key={d.phone}
                  onPress={() => fillDemo(d.phone)}
                  style={{
                    backgroundColor: colors.card,
                    borderWidth: 1,
                    borderColor: colors.border,
                    borderRadius: 999,
                    paddingVertical: 8,
                    paddingHorizontal: 16,
                    ...shadow.card,
                  }}
                >
                  <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>
                    {d.label}
                  </Text>
                </Pressable>
              ))}
            </View>
          </Animated.View>
        </View>
      </ScrollView>
    </KeyboardAvoidingView>
  );
}
