import { useRouter } from "expo-router";
import { useState } from "react";
import { Platform, KeyboardAvoidingView, ScrollView, Text, View } from "react-native";
import Animated, { FadeInDown } from "react-native-reanimated";
import { OtpField, ResendTimer } from "@/components/OtpField";
import { PhoneField } from "@/components/PhoneField";
import { Button, Card, Field } from "@/components/ui";
import { ApiError } from "@/lib/api";
import { useT } from "@/lib/locale";
import { AuthApi } from "@/lib/services";
import { colors, font, shadow, spacing } from "@/theme";
import { AuthHero } from "./login";

/**
 * Forgotten password, over SMS.
 *
 * With email optional, a code to the number is the only recovery path that works
 * for every member. Three panes in one screen: number, code, new password.
 *
 * Note the number pane always advances, even for a number with no account — the
 * API answers the same either way so this screen cannot be used to find out who
 * is registered.
 */
export default function ForgotPasswordScreen() {
  const t = useT();
  const router = useRouter();

  const [pane, setPane] = useState<"phone" | "code" | "password">("phone");
  const [phone, setPhone] = useState("");
  const [code, setCode] = useState("");
  const [token, setToken] = useState<string | null>(null);
  const [password, setPassword] = useState("");
  const [confirm, setConfirm] = useState("");
  const [resendIn, setResendIn] = useState(60);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [codeError, setCodeError] = useState<string | null>(null);

  async function sendCode(): Promise<boolean> {
    setBusy(true);
    setError(null);
    try {
      const { resend_in } = await AuthApi.requestOtp(phone, "password_reset");
      setResendIn(resend_in);
      return true;
    } catch (e) {
      setError(e instanceof ApiError ? e.errors?.phone?.[0] ?? e.message : t("auth.couldNotSignIn"));
      return false;
    } finally {
      setBusy(false);
    }
  }

  async function verifyCode(entered: string) {
    setBusy(true);
    setCodeError(null);
    try {
      setToken(await AuthApi.verifyOtp(phone, entered, "password_reset"));
      setPane("password");
    } catch (e) {
      setCode("");
      setCodeError(e instanceof ApiError ? e.errors?.code?.[0] ?? e.message : t("auth.otpInvalid"));
    } finally {
      setBusy(false);
    }
  }

  async function submitPassword() {
    if (password.length < 8) return setError(t("auth.minPassword"));
    if (password !== confirm) return setError(t("auth.passwordsDontMatch"));
    if (!token) return setPane("code");

    setBusy(true);
    setError(null);
    try {
      await AuthApi.resetPassword({
        phone,
        otp_token: token,
        password,
        password_confirmation: confirm,
      });
      // Every session was just revoked server-side, so there is nothing to
      // resume: send them to sign in with the new password.
      router.replace("/(auth)/login");
    } catch (e) {
      setError(e instanceof ApiError ? e.message : t("auth.couldNotSignIn"));
    } finally {
      setBusy(false);
    }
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
        <AuthHero subtitle={t("auth.resetIntro")} />

        <View style={{ paddingHorizontal: spacing.xl, marginTop: -44 }}>
          <Animated.View entering={FadeInDown.duration(320)}>
            <Card style={{ gap: spacing.lg, ...shadow.raised }}>
              <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground }}>
                {t("auth.resetTitle")}
              </Text>

              {pane === "phone" && (
                <>
                  <PhoneField label={t("auth.phone")} value={phone} onChangeE164={setPhone} />
                  <Button
                    title={t("common.continue")}
                    loading={busy}
                    full
                    onPress={async () => {
                      if (!phone) return setError(t("common.required"));
                      if (await sendCode()) setPane("code");
                    }}
                  />
                </>
              )}

              {pane === "code" && (
                <>
                  <Text style={{ fontSize: font.sm, color: colors.muted, textAlign: "center" }}>
                    {t("auth.otpSentTo", { phone })}
                  </Text>
                  <OtpField value={code} onChange={setCode} error={codeError ?? undefined} onComplete={verifyCode} />
                  <ResendTimer
                    seconds={resendIn}
                    onResend={async () => {
                      setCode("");
                      setCodeError(null);
                      await sendCode();
                    }}
                  />
                </>
              )}

              {pane === "password" && (
                <>
                  <Field
                    label={t("auth.resetNewPassword")}
                    placeholder="••••••••"
                    secureTextEntry
                    value={password}
                    onChangeText={setPassword}
                  />
                  <Field
                    label={t("auth.confirmPassword")}
                    placeholder="••••••••"
                    secureTextEntry
                    value={confirm}
                    onChangeText={setConfirm}
                    onSubmitEditing={submitPassword}
                    returnKeyType="go"
                  />
                  <Button title={t("auth.resetSubmit")} loading={busy} full onPress={submitPassword} />
                </>
              )}

              {error && <Text style={{ color: colors.danger, fontSize: font.sm }}>{error}</Text>}
            </Card>
          </Animated.View>
        </View>
      </ScrollView>
    </KeyboardAvoidingView>
  );
}
