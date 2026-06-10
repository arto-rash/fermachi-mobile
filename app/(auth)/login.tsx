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
import { BrandMark } from "@/components/Brand";
import { Body, Button, Card, Field, Muted } from "@/components/ui";
import { ApiError } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { colors, font, spacing } from "@/theme";

const DEMO = [
  // Two members (a seller with listings + a buyer with a farm) so you can emulate
  // the order flow, matching the web demo logins. All passwords are `password`.
  { labelKey: "auth.roleSeller", email: "owner@fermachi.test" },
  { labelKey: "auth.roleBuyer", email: "farmer@fermachi.test" },
  { labelKey: "auth.roleOperator", email: "operator@fermachi.test" },
  { labelKey: "auth.roleAdmin", email: "admin@fermachi.test" },
];

export default function LoginScreen() {
  const { signIn } = useAuth();
  const t = useT();
  const insets = useSafeAreaInsets();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function onSubmit() {
    setError(null);
    if (!email || !password) {
      setError(t("auth.enterCredentials"));
      return;
    }
    setSubmitting(true);
    try {
      await signIn(email.trim(), password);
      // RootNavigator handles the redirect on auth state change.
    } catch (e) {
      const msg =
        e instanceof ApiError
          ? e.errors?.email?.[0] ?? e.message
          : t("auth.couldNotSignIn");
      setError(msg);
    } finally {
      setSubmitting(false);
    }
  }

  function fillDemo(demoEmail: string) {
    setEmail(demoEmail);
    setPassword("password");
    setError(null);
  }

  return (
    <KeyboardAvoidingView
      style={{ flex: 1, backgroundColor: colors.background }}
      behavior={Platform.OS === "ios" ? "padding" : undefined}
    >
      <ScrollView
        contentContainerStyle={{
          flexGrow: 1,
          justifyContent: "center",
          padding: spacing.xl,
          paddingTop: insets.top + spacing.xl,
          gap: spacing.xl,
        }}
        keyboardShouldPersistTaps="handled"
      >
        <View style={{ alignItems: "center", gap: spacing.md }}>
          <BrandMark size={56} stacked />
          <Muted style={{ textAlign: "center", maxWidth: 280 }}>
            {t("auth.intro")}
          </Muted>
        </View>

        <Card style={{ gap: spacing.lg }}>
          <Text style={{ fontSize: font.lg, fontWeight: "700", color: colors.foreground }}>
            {t("auth.signIn")}
          </Text>

          <Field
            label={t("auth.email")}
            placeholder="you@example.com"
            autoCapitalize="none"
            keyboardType="email-address"
            autoComplete="email"
            value={email}
            onChangeText={setEmail}
            returnKeyType="next"
          />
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

        <View style={{ gap: spacing.sm }}>
          <Muted style={{ textAlign: "center" }}>{t("auth.demoAccounts")}</Muted>
          <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm, justifyContent: "center" }}>
            {DEMO.map((d) => (
              <Pressable
                key={d.email}
                onPress={() => fillDemo(d.email)}
                style={{
                  backgroundColor: colors.card,
                  borderWidth: 1,
                  borderColor: colors.border,
                  borderRadius: 999,
                  paddingVertical: 7,
                  paddingHorizontal: 14,
                }}
              >
                <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>
                  {t(d.labelKey)}
                </Text>
              </Pressable>
            ))}
          </View>
        </View>
        <Body style={{ textAlign: "center", color: colors.mutedSoft, fontSize: font.xs }}>
          {t("auth.apiHint")}
        </Body>
      </ScrollView>
    </KeyboardAvoidingView>
  );
}
