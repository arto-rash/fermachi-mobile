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
import Animated, { FadeInDown } from "react-native-reanimated";
import { Button, Card, Field, Muted } from "@/components/ui";
import { ApiError, WEB_BASE } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { useLocale, useT } from "@/lib/locale";
import { localizedCountries, DEFAULT_COUNTRY, countryName } from "@/lib/countries";
import { colors, font, radius, shadow, spacing } from "@/theme";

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
  const [accepted, setAccepted] = useState(false);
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
    if (!accepted) next.accept = t("legal.mustAccept");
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
        locale,
        accept_terms: true,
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
      behavior={Platform.OS === "ios" ? "padding" : "height"}
    >
      <ScrollView
        contentContainerStyle={{ paddingBottom: insets.bottom + spacing.xxl }}
        keyboardShouldPersistTaps="handled"
      >
        {/* Green hero band, same voice as Home and Login. */}
        <View
          style={{
            backgroundColor: colors.primary,
            paddingTop: insets.top + spacing.md,
            paddingHorizontal: spacing.xl,
            paddingBottom: 40 + spacing.lg,
            borderBottomLeftRadius: 30,
            borderBottomRightRadius: 30,
            overflow: "hidden",
          }}
        >
          <View style={{ position: "absolute", top: -50, right: -40, width: 170, height: 170, borderRadius: 85, backgroundColor: "rgba(255,255,255,0.07)" }} />
          <Pressable onPress={() => router.back()} hitSlop={8} style={{ flexDirection: "row", alignItems: "center", gap: 4 }}>
            <Ionicons name="chevron-back" size={20} color="rgba(255,255,255,0.85)" />
            <Text style={{ color: "rgba(255,255,255,0.85)", fontSize: font.sm }}>{t("common.back")}</Text>
          </Pressable>
          <Text style={{ marginTop: spacing.lg, fontSize: font.xxl, fontWeight: "800", color: "#fff", letterSpacing: -0.4 }}>
            {t("auth.createYourAccount")}
          </Text>
          <Text style={{ marginTop: 4, fontSize: font.sm, color: "rgba(255,255,255,0.8)" }}>
            {t("auth.registerIntro")}
          </Text>
        </View>

        <Animated.View entering={FadeInDown.duration(320)} style={{ paddingHorizontal: spacing.xl, marginTop: -40, gap: spacing.lg }}>
        <Card style={{ gap: spacing.md, ...shadow.raised }}>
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
          {/* Explicit, required consent. Tapping the row toggles; tapping a link
              opens it. Gates the submit and the API enforces it too. */}
          <Pressable
            onPress={() => setAccepted((v) => !v)}
            style={{ flexDirection: "row", alignItems: "flex-start", gap: spacing.sm }}
          >
            <Ionicons
              name={accepted ? "checkbox" : "square-outline"}
              size={22}
              color={accepted ? colors.primary : errors.accept ? colors.danger : colors.muted}
              style={{ marginTop: 1 }}
            />
            <Text style={{ flex: 1, fontSize: font.xs, color: colors.muted, lineHeight: 18 }}>
              {t("legal.acceptPrefix") ? t("legal.acceptPrefix") + " " : ""}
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
              {t("legal.acceptSuffix")}
            </Text>
          </Pressable>
          {errors.accept && <Text style={{ color: colors.danger, fontSize: font.xs }}>{errors.accept}</Text>}
          {topError && <Text style={{ color: colors.danger, fontSize: font.sm }}>{topError}</Text>}
          <Button title={t("auth.createAccount")} onPress={onSubmit} loading={submitting} full />
        </Card>

        <View style={{ flexDirection: "row", justifyContent: "center", gap: 6 }}>
          <Muted>{t("auth.alreadyHaveAccount")}</Muted>
          <Link href="/(auth)/login" asChild>
            <Pressable>
              <Text style={{ color: colors.primary, fontWeight: "700", fontSize: font.sm }}>{t("auth.signIn")}</Text>
            </Pressable>
          </Link>
        </View>
        </Animated.View>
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
