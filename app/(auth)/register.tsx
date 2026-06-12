import { Ionicons } from "@expo/vector-icons";
import { Link, useRouter } from "expo-router";
import { useMemo, useState } from "react";
import {
  FlatList,
  KeyboardAvoidingView,
  Linking,
  Modal,
  Platform,
  Pressable,
  ScrollView,
  Text,
  View,
} from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { BrandMark } from "@/components/Brand";
import { Button, Card, Field, Muted } from "@/components/ui";
import { ApiError, WEB_BASE } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { useLocale, useT } from "@/lib/locale";
import { localizedCountries, DEFAULT_COUNTRY, countryName } from "@/lib/countries";
import { colors, font, radius, spacing } from "@/theme";

export default function RegisterScreen() {
  const { signUp } = useAuth();
  const t = useT();
  const { locale } = useLocale();
  const countries = useMemo(() => localizedCountries(locale), [locale]);
  const router = useRouter();
  const insets = useSafeAreaInsets();

  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [phone, setPhone] = useState("+994 ");
  const [country, setCountry] = useState(DEFAULT_COUNTRY);
  const [countryOpen, setCountryOpen] = useState(false);
  const [password, setPassword] = useState("");
  const [confirm, setConfirm] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [topError, setTopError] = useState<string | null>(null);

  async function onSubmit() {
    setErrors({});
    setTopError(null);
    const next: Record<string, string> = {};
    if (!name.trim()) next.name = t("common.required");
    if (!email.trim()) next.email = t("common.required");
    if (password.length < 8) next.password = t("auth.minPassword");
    if (password !== confirm) next.password_confirmation = t("auth.passwordsDontMatch");
    if (Object.keys(next).length) {
      setErrors(next);
      return;
    }
    setSubmitting(true);
    try {
      await signUp({
        name: name.trim(),
        email: email.trim(),
        password,
        password_confirmation: confirm,
        phone: phone.trim() || undefined,
        country,
      });
    } catch (e) {
      if (e instanceof ApiError && e.errors) {
        const mapped: Record<string, string> = {};
        for (const [k, v] of Object.entries(e.errors)) mapped[k] = v[0];
        setErrors(mapped);
        setTopError(e.message);
      } else {
        setTopError(e instanceof Error ? e.message : t("auth.couldNotRegister"));
      }
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <KeyboardAvoidingView
      style={{ flex: 1, backgroundColor: colors.background }}
      behavior={Platform.OS === "ios" ? "padding" : undefined}
    >
      <ScrollView
        contentContainerStyle={{
          padding: spacing.xl,
          paddingTop: insets.top + spacing.lg,
          paddingBottom: insets.bottom + spacing.xxl,
          gap: spacing.lg,
        }}
        keyboardShouldPersistTaps="handled"
      >
        <Pressable onPress={() => router.back()} style={{ flexDirection: "row", alignItems: "center", gap: 4 }}>
          <Ionicons name="chevron-back" size={20} color={colors.muted} />
          <Muted>{t("common.back")}</Muted>
        </Pressable>

        <BrandMark size={44} />
        <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.foreground }}>
          {t("auth.createYourAccount")}
        </Text>
        <Muted>
          {t("auth.registerIntro")}
        </Muted>

        <Card style={{ gap: spacing.md }}>
          <Field label={t("auth.fullName")} placeholder="Aysel Məmmədova" value={name} onChangeText={setName} error={errors.name} required />
          <Field
            label={t("auth.email")}
            placeholder="you@example.com"
            autoCapitalize="none"
            keyboardType="email-address"
            value={email}
            onChangeText={setEmail}
            error={errors.email}
            required
          />
          <Field
            label={t("auth.phone")}
            placeholder="+994 50 123 45 67"
            keyboardType="phone-pad"
            value={phone}
            onChangeText={setPhone}
            error={errors.phone}
          />
          <View>
            <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.muted, marginBottom: 6 }}>
              {t("auth.countryLabel")}
            </Text>
            {/* Locked to Azerbaijan for now; re-enable selection by restoring
                onPress={() => setCountryOpen(true)} and removing `disabled`. */}
            <Pressable
              disabled
              style={{
                borderWidth: 1,
                borderColor: colors.border,
                borderRadius: radius.md,
                paddingHorizontal: spacing.md,
                paddingVertical: 12,
                backgroundColor: colors.card,
                flexDirection: "row",
                justifyContent: "space-between",
                alignItems: "center",
                opacity: 0.6,
              }}
            >
              <Text style={{ color: colors.foreground, fontSize: font.md }}>{countryName(country, locale)}</Text>
              <Ionicons name="lock-closed-outline" size={14} color={colors.muted} />
            </Pressable>
          </View>
          <Field label={t("auth.password")} placeholder="••••••••" secureTextEntry value={password} onChangeText={setPassword} error={errors.password} required />
          <Field
            label={t("auth.confirmPassword")}
            placeholder="••••••••"
            secureTextEntry
            value={confirm}
            onChangeText={setConfirm}
            error={errors.password_confirmation}
            required
          />
          {topError && <Text style={{ color: colors.danger, fontSize: font.sm }}>{topError}</Text>}
          <Button title={t("auth.createAccount")} onPress={onSubmit} loading={submitting} full />

          {/* Consent: creating an account implies accepting the legal terms. */}
          <Text style={{ fontSize: font.xs, color: colors.muted, textAlign: "center", lineHeight: 17 }}>
            {t("legal.agreePrefix")}{" "}
            <Text
              style={{ color: colors.primary, fontWeight: "600", textDecorationLine: "underline" }}
              onPress={() => Linking.openURL(`${WEB_BASE}/terms`).catch(() => undefined)}
            >
              {t("legal.terms")}
            </Text>{" "}
            {t("legal.agreeAnd")}{" "}
            <Text
              style={{ color: colors.primary, fontWeight: "600", textDecorationLine: "underline" }}
              onPress={() => Linking.openURL(`${WEB_BASE}/privacy`).catch(() => undefined)}
            >
              {t("legal.privacy")}
            </Text>
            {t("legal.agreeSuffix")}
          </Text>
        </Card>

        <View style={{ flexDirection: "row", justifyContent: "center", gap: 6 }}>
          <Muted>{t("auth.alreadyHaveAccount")}</Muted>
          <Link href="/(auth)/login" asChild>
            <Pressable>
              <Text style={{ color: colors.primary, fontWeight: "700", fontSize: font.sm }}>{t("auth.signIn")}</Text>
            </Pressable>
          </Link>
        </View>
      </ScrollView>

      <Modal
        visible={countryOpen}
        animationType="slide"
        transparent
        onRequestClose={() => setCountryOpen(false)}
      >
        <Pressable
          style={{ flex: 1, backgroundColor: "rgba(0,0,0,0.4)", justifyContent: "flex-end" }}
          onPress={() => setCountryOpen(false)}
        >
          <Pressable
            style={{
              backgroundColor: colors.background,
              borderTopLeftRadius: 18,
              borderTopRightRadius: 18,
              maxHeight: "70%",
              paddingTop: spacing.md,
              paddingBottom: insets.bottom + spacing.md,
            }}
          >
            <Text
              style={{
                fontWeight: "700",
                fontSize: font.lg,
                textAlign: "center",
                marginBottom: spacing.sm,
                color: colors.foreground,
              }}
            >
              {t("auth.countryLabel")}
            </Text>
            <FlatList
              data={countries}
              keyExtractor={(c) => c.code}
              renderItem={({ item }) => (
                <Pressable
                  onPress={() => {
                    setCountry(item.code);
                    setCountryOpen(false);
                  }}
                  style={{
                    paddingVertical: 14,
                    paddingHorizontal: spacing.xl,
                    flexDirection: "row",
                    justifyContent: "space-between",
                    alignItems: "center",
                  }}
                >
                  <Text style={{ color: colors.foreground, fontSize: font.md }}>{item.name}</Text>
                  {country === item.code && <Ionicons name="checkmark" size={18} color={colors.primary} />}
                </Pressable>
              )}
            />
          </Pressable>
        </Pressable>
      </Modal>
    </KeyboardAvoidingView>
  );
}
