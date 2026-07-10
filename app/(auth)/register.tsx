import { Ionicons, MaterialCommunityIcons } from "@expo/vector-icons";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { Link, useRouter } from "expo-router";
import { useEffect, useRef, useState } from "react";
import { ActivityIndicator, Pressable, ScrollView, Text, View } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { AvatarPicker } from "@/components/AvatarPicker";
import { MapPicker, type PointResult } from "@/components/MapPicker";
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

const TOTAL_STEPS = 4;

export default function RegisterScreen() {
  const { signUp, updateProfile } = useAuth();
  const { beginWelcome } = useTour();
  const t = useT();
  const { locale } = useLocale();
  const router = useRouter();
  const insets = useSafeAreaInsets();
  const qc = useQueryClient();

  const [step, setStep] = useState(1);

  // Step 1 — credentials
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [phone, setPhone] = useState("");
  const [password, setPassword] = useState("");
  const [confirm, setConfirm] = useState("");
  const [accepted, setAccepted] = useState(false);
  // Optional profile photo (local uri until the account exists, then uploaded).
  const [avatarUri, setAvatarUri] = useState<string | null>(null);

  // Step 2 — sectors
  const sectorsQuery = useQuery({ queryKey: ["sectors"], queryFn: SectorApi.list });
  const [picked, setPicked] = useState<number[]>([]);
  const toggle = (id: number) =>
    setPicked((p) => (p.includes(id) ? p.filter((x) => x !== id) : [...p, id]));

  // Step 3 — location
  const [center, setCenter] = useState<LngLat>(DEFAULT_CENTER);
  const [point, setPoint] = useState<PointResult | null>(null);
  const [region, setRegion] = useState<string | null>(null);
  const [locating, setLocating] = useState(false);
  const [locatedOnce, setLocatedOnce] = useState(false);
  const [mapActive, setMapActive] = useState(false);

  const [submitting, setSubmitting] = useState(false);
  const [checking, setChecking] = useState(false);
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [topError, setTopError] = useState<string | null>(null);

  // Auto-locate the first time the user reaches the location step.
  useEffect(() => {
    if (step !== 4 || locatedOnce) return;
    setLocatedOnce(true);
    setLocating(true);
    let cancelled = false;
    (async () => {
      const loc = await getCurrentLocation();
      if (cancelled) return;
      setCenter(loc.center);
      if (loc.fromDevice) setPoint({ lat: loc.lat, lng: loc.lng });
      setLocating(false);
    })();
    return () => {
      cancelled = true;
    };
  }, [step, locatedOnce]);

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
    if (!email.trim()) next.email = t("common.required");
    if (password.length < 8) next.password = t("auth.minPassword");
    if (password !== confirm) next.password_confirmation = t("auth.passwordsDontMatch");
    if (!accepted) next.accept = t("legal.mustAccept");
    setErrors(next);
    return Object.keys(next).length === 0;
  }

  async function goNext() {
    setTopError(null);
    if (step === 1) {
      if (!validateStep1()) return;
      // Block a taken email/phone right here on step 1 instead of only at the
      // final submit (#4). The server owns uniqueness; errors come back localized.
      setChecking(true);
      try {
        await AuthApi.checkAvailability(email.trim(), phone.trim() || undefined);
      } catch (e) {
        if (e instanceof ApiError && e.errors) {
          const mapped: Record<string, string> = {};
          for (const [k, v] of Object.entries(e.errors)) mapped[k] = v[0];
          setErrors((prev) => ({ ...prev, ...mapped }));
        } else {
          setTopError(e instanceof Error ? e.message : t("auth.couldNotRegister"));
        }
        return;
      } finally {
        setChecking(false);
      }
      setStep(2);
    } else if (step < TOTAL_STEPS) {
      setStep((s) => s + 1);
    } else {
      finish(true);
    }
  }

  function headerBack() {
    setTopError(null);
    if (step === 1) router.back();
    else setStep((s) => s - 1);
  }

  // Creates the account (and the təsərrüfat, unless skipped). The account is
  // only created here at the end, so a failure bounces back to step 1 cleanly.
  async function finish(withFarm: boolean) {
    setSubmitting(true);
    setTopError(null);
    try {
      await signUp({
        name: name.trim(),
        email: email.trim(),
        password,
        password_confirmation: confirm,
        phone: phone.trim() || undefined,
        country: DEFAULT_COUNTRY,
        locale,
        accept_terms: true,
      });
    } catch (e) {
      setStep(1);
      setSubmitting(false);
      if (e instanceof ApiError && e.errors) {
        const mapped: Record<string, string> = {};
        for (const [k, v] of Object.entries(e.errors)) mapped[k] = v[0];
        setErrors(mapped);
        setTopError(e.message);
      } else {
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
        const { url } = await UploadApi.image(avatarUri);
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

  const title =
    step === 1
      ? t("auth.createYourAccount")
      : step === 2
        ? t("auth.photoTitle")
        : step === 3
          ? t("auth.sectorsTitle")
          : t("auth.locationTitle");
  const subtitle =
    step === 1
      ? t("auth.registerIntro")
      : step === 2
        ? t("auth.photoHint")
        : step === 3
          ? t("auth.sectorsHint")
          : t("auth.locationHint");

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
          {step > 1 && (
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

      <ScrollView
        contentContainerStyle={{ paddingHorizontal: spacing.xl, paddingBottom: insets.bottom + 130 }}
        keyboardShouldPersistTaps="handled"
        scrollEnabled={!mapActive}
        automaticallyAdjustKeyboardInsets
      >
        {step === 1 && (
          <StepPane key="s1">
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
              <PhoneField label={t("auth.phone")} value={phone} onChangeE164={setPhone} error={errors.phone} />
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
          <StepPane key="s2photo">
            <View style={{ alignItems: "center", gap: spacing.md, marginTop: spacing.xxl }}>
              <AvatarPicker uri={avatarUri} name={name} onPick={setAvatarUri} size={132} />
              <Muted>{t("imagePicker.addPhoto")}</Muted>
            </View>
          </StepPane>
        )}

        {step === 3 && (
          <StepPane key="s3">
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

        {step === 4 && (
          <StepPane key="s4">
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
      </ScrollView>

      <WizardBar
        nextLabel={step < TOTAL_STEPS ? t("common.continue") : t("auth.createAccount")}
        nextIcon={step < TOTAL_STEPS ? "arrow-forward" : "checkmark"}
        nextLoading={submitting || checking}
        onNext={goNext}
      />
    </View>
  );
}
