import { Ionicons, MaterialCommunityIcons } from "@expo/vector-icons";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { Link, useRouter } from "expo-router";
import { useEffect, useRef, useState } from "react";
import { ActivityIndicator, Pressable, Text, View } from "react-native";
import { KeyboardAwareScroll } from "@/components/KeyboardAwareScroll";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { type AvatarCrop } from "@/components/AvatarCropModal";
import { AvatarPicker } from "@/components/AvatarPicker";
import { MapPicker, type PointResult } from "@/components/MapPicker";
import { OtpField, ResendTimer } from "@/components/OtpField";
import { PhoneField } from "@/components/PhoneField";
import { StepDots, StepPane, WizardBar } from "@/components/Stepper";
import { Card, Field, Muted } from "@/components/ui";
import { ApiError } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { DEFAULT_COUNTRY } from "@/lib/countries";
import { sectorName } from "@/lib/format";
import { DEFAULT_CENTER, getCurrentLocation, type LngLat, reverseGeocodeRegion } from "@/lib/geo";
import { useLocale, useT } from "@/lib/locale";
import { wasIntroSeenThisSession } from "@/lib/onboarding";
import { AuthApi, FarmApi, SectorApi, UploadApi } from "@/lib/services";
import { useTour } from "@/lib/tour";
import { colors, font, radius, shadow, spacing } from "@/theme";

/** 1 credentials · 2 SMS code · 3 photo · 4 sectors · 5 location. */
const TOTAL_STEPS = 5;

export default function RegisterScreen() {
  const { signUp, updateProfile } = useAuth();
  const { beginWelcome } = useTour();
  const t = useT();
  const { locale } = useLocale();
  const router = useRouter();
  const insets = useSafeAreaInsets();
  const qc = useQueryClient();

  const [step, setStep] = useState(1);

  // Step 1 — credentials. The phone is the account identity; email is optional
  // and can just as well be added later from Profile.
  const [name, setName] = useState("");
  const [phone, setPhone] = useState("");
  const [password, setPassword] = useState("");
  const [confirm, setConfirm] = useState("");
  const [accepted, setAccepted] = useState(false);
  // Optional profile photo (local uri until the account exists, then uploaded).
  const [avatarUri, setAvatarUri] = useState<string | null>(null);
  // Its circular crop, applied server-side when the photo finally uploads.
  const [avatarCrop, setAvatarCrop] = useState<AvatarCrop | null>(null);

  // Step 2 — the SMS code. `otpToken` is the proof that the number is theirs;
  // without it the account cannot be created at all.
  const [code, setCode] = useState("");
  const [otpToken, setOtpToken] = useState<string | null>(null);
  const [resendIn, setResendIn] = useState(60);
  const [verifying, setVerifying] = useState(false);

  // Step 4 — sectors
  const sectorsQuery = useQuery({ queryKey: ["sectors"], queryFn: SectorApi.list });
  const [picked, setPicked] = useState<number[]>([]);
  const toggle = (id: number) =>
    setPicked((p) => (p.includes(id) ? p.filter((x) => x !== id) : [...p, id]));

  // Step 5 — location
  const [center, setCenter] = useState<LngLat>(DEFAULT_CENTER);
  const [point, setPoint] = useState<PointResult | null>(null);
  const [region, setRegion] = useState<string | null>(null);
  const [locating, setLocating] = useState(false);
  // A ref, not state: flipping it must NOT retrigger the auto-locate effect (that
  // re-ran the effect, whose cleanup cancelled the in-flight GPS read, so the
  // spinner hung forever).
  const locatedOnce = useRef(false);
  const [mapActive, setMapActive] = useState(false);

  const [submitting, setSubmitting] = useState(false);
  const [checking, setChecking] = useState(false);
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [topError, setTopError] = useState<string | null>(null);

  // Auto-locate the first time the user reaches the location step.
  useEffect(() => {
    if (step !== 5 || locatedOnce.current) return;
    locatedOnce.current = true;
    setLocating(true);
    let cancelled = false;
    (async () => {
      try {
        const loc = await getCurrentLocation();
        if (cancelled) return;
        setCenter(loc.center);
        if (loc.fromDevice) setPoint({ lat: loc.lat, lng: loc.lng });
      } finally {
        // Always stop the spinner, even if the read was slow or threw — a stuck
        // "yeriniz müəyyən edilir" is worse than a fallback map.
        if (!cancelled) setLocating(false);
      }
    })();
    return () => {
      cancelled = true;
    };
  }, [step]);

  // Reverse-geocode the chosen point to a friendly region name (best-effort).
  const lastGeocoded = useRef<string>("");
  useEffect(() => {
    if (!point) return;
    const key = `${point.lat.toFixed(4)},${point.lng.toFixed(4)}`;
    if (key === lastGeocoded.current) return;
    // The point moved: drop the now-stale region so a wrong one is never saved on
    // the created farm while the fresh lookup is in flight (#21).
    if (lastGeocoded.current !== "") setRegion(null);
    lastGeocoded.current = key;
    let cancelled = false;
    (async () => {
      const r = await reverseGeocodeRegion(point.lat, point.lng, locale);
      if (!cancelled && r) setRegion(r);
    })();
    return () => {
      cancelled = true;
    };
  }, [point?.lat, point?.lng, locale]);

  function validateStep1(): boolean {
    const next: Record<string, string> = {};
    if (!name.trim()) next.name = t("common.required");
    if (!phone.trim()) next.phone = t("common.required");
    if (password.length < 8) next.password = t("auth.minPassword");
    if (password !== confirm) next.password_confirmation = t("auth.passwordsDontMatch");
    if (!accepted) next.accept = t("legal.mustAccept");
    setErrors(next);
    return Object.keys(next).length === 0;
  }

  /**
   * Ask for a code. Doubles as the step-1 gate: the API refuses a number that is
   * already registered (and sends no SMS), so a taken number surfaces here
   * rather than after four more steps. A 422 is also how the resend cooldown and
   * the per-number daily cap come back.
   */
  async function sendCode(): Promise<boolean> {
    setChecking(true);
    try {
      const { resend_in } = await AuthApi.requestOtp(phone, "register");
      setResendIn(resend_in);
      return true;
    } catch (e) {
      if (e instanceof ApiError && e.errors) {
        const mapped: Record<string, string> = {};
        for (const [k, v] of Object.entries(e.errors)) mapped[k] = v[0];
        setErrors((prev) => ({ ...prev, ...mapped }));
        setTopError(e.errors.phone?.[0] ?? null);
      } else {
        setTopError(e instanceof Error ? e.message : t("auth.couldNotRegister"));
      }
      return false;
    } finally {
      setChecking(false);
    }
  }

  async function verifyCode(entered: string) {
    setVerifying(true);
    setErrors((p) => ({ ...p, code: "" }));
    try {
      setOtpToken(await AuthApi.verifyOtp(phone, entered, "register"));
      setStep(3);
    } catch (e) {
      setCode("");
      const msg =
        e instanceof ApiError ? e.errors?.code?.[0] ?? e.message : t("auth.otpInvalid");
      setErrors((p) => ({ ...p, code: msg }));
    } finally {
      setVerifying(false);
    }
  }

  async function goNext() {
    setTopError(null);
    if (step === 1) {
      if (!validateStep1()) return;
      if (await sendCode()) setStep(2);
    } else if (step === 2) {
      if (code.length === 6) await verifyCode(code);
    } else if (step < TOTAL_STEPS) {
      setStep((s) => s + 1);
    } else {
      finish(true);
    }
  }

  function headerBack() {
    setTopError(null);
    if (step === 1) router.back();
    else if (step === 2) {
      // Going back to edit the number invalidates the code that was sent to the
      // old one, so drop it rather than leave a stale digit in the boxes.
      setCode("");
      setErrors((p) => ({ ...p, code: "" }));
      setStep(1);
    } else setStep((s) => s - 1);
  }

  // Creates the account (and the təsərrüfat, unless skipped). The account is
  // only created here at the end, so a failure bounces back to step 1 cleanly.
  async function finish(withFarm: boolean) {
    // Unreachable via the UI (Skip only shows from step 3, which is past the
    // code), but the account must never be attempted without proof of the
    // number, so fail loudly rather than send a request that cannot succeed.
    if (!otpToken) {
      setStep(2);
      return;
    }
    setSubmitting(true);
    setTopError(null);
    try {
      await signUp({
        name: name.trim(),
        phone,
        otp_token: otpToken,
        password,
        password_confirmation: confirm,
        country: DEFAULT_COUNTRY,
        locale,
        accept_terms: true,
      });
    } catch (e) {
      setSubmitting(false);
      if (e instanceof ApiError && e.errors) {
        const mapped: Record<string, string> = {};
        for (const [k, v] of Object.entries(e.errors)) mapped[k] = v[0];
        setErrors(mapped);
        setTopError(e.message);
        // An expired or spent token means the number has to be proven again;
        // bouncing to step 1 would only make them retype everything.
        setStep(mapped.otp_token ? 2 : 1);
        if (mapped.otp_token) {
          setOtpToken(null);
          setCode("");
        }
      } else {
        setStep(1);
        setTopError(e instanceof Error ? e.message : t("auth.couldNotRegister"));
      }
      return;
    }
    // Account created — the root navigator now takes the user to the tabs. Arm
    // the first-run experience: re-run the coach-mark tour, and (unless they
    // just saw the intro on the pre-login onboarding screen) replay the intro
    // slides first via the root <WelcomeIntro> (#12).
    beginWelcome(!wasIntroSeenThisSession());
    // The photo + farm below run in the background; both are non-fatal.
    if (avatarUri) {
      try {
        const { url } = await UploadApi.image(avatarUri, avatarCrop ?? undefined);
        await updateProfile({ avatar_url: url });
      } catch {
        /* member can add a photo later in profile */
      }
    }
    if (withFarm && point) {
      try {
        await FarmApi.create({
          name: t("auth.farmNameAuto", { name: name.trim() }),
          latitude: point.lat,
          longitude: point.lng,
          region: region ?? undefined,
          sector_ids: picked,
        });
        qc.invalidateQueries({ queryKey: ["farms"] });
      } catch {
        /* member can add a təsərrüfat later */
      }
    }
  }

  const TITLES: Record<number, { title: string; subtitle: string }> = {
    1: { title: t("auth.createYourAccount"), subtitle: t("auth.registerIntro") },
    2: { title: t("auth.otpTitle"), subtitle: t("auth.otpSentTo", { phone }) },
    3: { title: t("auth.photoTitle"), subtitle: t("auth.photoHint") },
    4: { title: t("auth.sectorsTitle"), subtitle: t("auth.sectorsHint") },
    5: { title: t("auth.locationTitle"), subtitle: t("auth.locationHint") },
  };
  const { title, subtitle } = TITLES[step];

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      {/* Green header: back + skip + step title. */}
      <View
        style={{
          backgroundColor: colors.primary,
          paddingTop: insets.top + spacing.md,
          paddingHorizontal: spacing.xl,
          paddingBottom: spacing.lg,
          borderBottomLeftRadius: 26,
          borderBottomRightRadius: 26,
          overflow: "hidden",
        }}
      >
        <View style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between" }}>
          <Pressable onPress={headerBack} hitSlop={8} style={{ flexDirection: "row", alignItems: "center", gap: 4 }}>
            <Ionicons name="chevron-back" size={20} color="rgba(255,255,255,0.9)" />
            <Text style={{ color: "rgba(255,255,255,0.9)", fontSize: font.sm }}>{t("common.back")}</Text>
          </Pressable>
          {/* Only past the code: everything from step 3 on is optional polish,
              but the number is not skippable. */}
          {step > 2 && (
            <Pressable onPress={() => finish(false)} hitSlop={8} disabled={submitting}>
              <Text style={{ color: "#fff", fontSize: font.sm, fontWeight: "700" }}>{t("onboarding.skip")}</Text>
            </Pressable>
          )}
        </View>
        <Text style={{ marginTop: spacing.md, fontSize: font.xxl, fontWeight: "800", color: "#fff", letterSpacing: -0.4 }}>
          {title}
        </Text>
        <Text style={{ marginTop: 4, fontSize: font.sm, color: "rgba(255,255,255,0.85)" }}>{subtitle}</Text>
      </View>

      <StepDots step={step} total={TOTAL_STEPS} />

      <KeyboardAwareScroll
        contentContainerStyle={{ paddingHorizontal: spacing.xl, paddingBottom: insets.bottom + 130 }}
        scrollEnabled={!mapActive}
        bottomClearance={130}
      >
        {step === 1 && (
          <StepPane key="s1">
            <Card style={{ gap: spacing.md, ...shadow.raised }}>
              <Field label={t("auth.fullName")} placeholder="Aysel Məmmədova" value={name} onChangeText={setName} error={errors.name} required />
              <PhoneField label={t("auth.phone")} value={phone} onChangeE164={setPhone} error={errors.phone} />
              <Muted style={{ fontSize: font.xs }}>{t("auth.phoneHint")}</Muted>
              <Field label={t("auth.password")} placeholder="••••••••" secureTextEntry value={password} onChangeText={setPassword} error={errors.password} required />
              <Field label={t("auth.confirmPassword")} placeholder="••••••••" secureTextEntry value={confirm} onChangeText={setConfirm} error={errors.password_confirmation} required />

              {/* Explicit, required consent. Tapping a link opens it. */}
              <Pressable onPress={() => setAccepted((v) => !v)} style={{ flexDirection: "row", alignItems: "flex-start", gap: spacing.sm }}>
                <Ionicons name={accepted ? "checkbox" : "square-outline"} size={22} color={accepted ? colors.primary : errors.accept ? colors.danger : colors.muted} style={{ marginTop: 1 }} />
                <Text style={{ flex: 1, fontSize: font.xs, color: colors.muted, lineHeight: 18 }}>
                  {t("legal.acceptPrefix") ? t("legal.acceptPrefix") + " " : ""}
                  <Text style={{ color: colors.primary, fontWeight: "600", textDecorationLine: "underline" }} onPress={() => router.push("/legal/terms")}>
                    {t("legal.terms")}
                  </Text>{" "}
                  {t("legal.agreeAnd")}{" "}
                  <Text style={{ color: colors.primary, fontWeight: "600", textDecorationLine: "underline" }} onPress={() => router.push("/legal/privacy")}>
                    {t("legal.privacy")}
                  </Text>
                  {t("legal.acceptSuffix")}
                </Text>
              </Pressable>
              {errors.accept && <Text style={{ color: colors.danger, fontSize: font.xs }}>{errors.accept}</Text>}
              {topError && <Text style={{ color: colors.danger, fontSize: font.sm }}>{topError}</Text>}
            </Card>

            <View style={{ flexDirection: "row", justifyContent: "center", gap: 6, marginTop: spacing.lg }}>
              <Muted>{t("auth.alreadyHaveAccount")}</Muted>
              <Link href="/(auth)/login" asChild>
                <Pressable>
                  <Text style={{ color: colors.primary, fontWeight: "700", fontSize: font.sm }}>{t("auth.signIn")}</Text>
                </Pressable>
              </Link>
            </View>
          </StepPane>
        )}

        {step === 2 && (
          <StepPane key="s2otp">
            <Card style={{ gap: spacing.lg, marginTop: spacing.lg, ...shadow.raised }}>
              <OtpField
                value={code}
                onChange={setCode}
                error={errors.code || undefined}
                // Six digits in means there is nothing left to decide, so submit
                // rather than make them reach for Continue.
                onComplete={verifyCode}
              />
              <ResendTimer
                seconds={resendIn}
                onResend={async () => {
                  setCode("");
                  setErrors((p) => ({ ...p, code: "" }));
                  await sendCode();
                }}
              />
              {topError && <Text style={{ color: colors.danger, fontSize: font.sm, textAlign: "center" }}>{topError}</Text>}
            </Card>
            <Pressable onPress={headerBack} hitSlop={8} style={{ marginTop: spacing.lg }}>
              <Text style={{ color: colors.primary, fontWeight: "600", fontSize: font.sm, textAlign: "center" }}>
                {t("auth.otpWrongNumber")}
              </Text>
            </Pressable>
          </StepPane>
        )}

        {step === 3 && (
          <StepPane key="s3photo">
            <View style={{ alignItems: "center", gap: spacing.md, marginTop: spacing.xxl }}>
              <AvatarPicker
                uri={avatarUri}
                crop={avatarCrop}
                name={name}
                onPick={(u, c) => {
                  setAvatarUri(u);
                  setAvatarCrop(c ?? null);
                }}
                size={132}
              />
              <Muted>{t("imagePicker.addPhoto")}</Muted>
            </View>
          </StepPane>
        )}

        {step === 4 && (
          <StepPane key="s4">
            {sectorsQuery.isLoading ? (
              <View style={{ paddingVertical: spacing.xxl, alignItems: "center" }}>
                <ActivityIndicator color={colors.primary} />
              </View>
            ) : (
              <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm, marginTop: spacing.sm }}>
                {(sectorsQuery.data ?? []).map((s) => {
                  const on = picked.includes(s.id);
                  return (
                    <Pressable
                      key={s.id}
                      onPress={() => toggle(s.id)}
                      style={{
                        flexGrow: 1,
                        flexBasis: "46%",
                        backgroundColor: colors.card,
                        borderWidth: 2,
                        borderColor: on ? colors.primary : colors.border,
                        borderRadius: radius.xl,
                        paddingVertical: spacing.lg,
                        paddingHorizontal: spacing.md,
                        alignItems: "center",
                        gap: spacing.sm,
                        ...(on ? shadow.card : null),
                      }}
                    >
                      {on && (
                        <View style={{ position: "absolute", top: 8, right: 8, width: 22, height: 22, borderRadius: 11, backgroundColor: colors.primary, alignItems: "center", justifyContent: "center" }}>
                          <Ionicons name="checkmark" size={14} color="#fff" />
                        </View>
                      )}
                      <View style={{ width: 54, height: 54, borderRadius: 27, backgroundColor: on ? colors.primary : colors.primarySoft, alignItems: "center", justifyContent: "center" }}>
                        <MaterialCommunityIcons
                          name={(s.icon ?? "leaf") as keyof typeof MaterialCommunityIcons.glyphMap}
                          size={28}
                          color={on ? "#fff" : colors.primary}
                        />
                      </View>
                      <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.foreground, textAlign: "center" }} numberOfLines={2}>
                        {sectorName(s.name, s.slug)}
                      </Text>
                    </Pressable>
                  );
                })}
              </View>
            )}
          </StepPane>
        )}

        {step === 5 && (
          <StepPane key="s5">
            <View style={{ gap: spacing.sm, marginTop: spacing.sm }}>
              {locating && (
                <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
                  <ActivityIndicator color={colors.primary} size="small" />
                  <Muted>{t("auth.locating")}</Muted>
                </View>
              )}
              <MapPicker
                mode="point"
                center={center}
                initialPoint={point}
                onChange={setPoint}
                onInteractingChange={setMapActive}
                style={{ height: 360, borderRadius: radius.lg, overflow: "hidden" }}
              />
              {point && (
                <Muted>
                  {t("map.locationSelected")}: {point.lat.toFixed(4)}, {point.lng.toFixed(4)}
                </Muted>
              )}
              {region && (
                <Muted>
                  {t("farms.region")}: {region}
                </Muted>
              )}
              {topError && <Text style={{ color: colors.danger, fontSize: font.sm }}>{topError}</Text>}
            </View>
          </StepPane>
        )}
      </KeyboardAwareScroll>

      <WizardBar
        nextLabel={step === 2 ? t("auth.otpConfirm") : step < TOTAL_STEPS ? t("common.continue") : t("auth.createAccount")}
        nextIcon={step < TOTAL_STEPS ? "arrow-forward" : "checkmark"}
        nextLoading={submitting || checking || verifying}
        onNext={goNext}
      />
    </View>
  );
}
