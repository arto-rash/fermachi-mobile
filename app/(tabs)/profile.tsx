import { Ionicons } from "@expo/vector-icons";
import { useRouter } from "expo-router";
import { useEffect, useRef, useState } from "react";
import { Alert, Linking, type NativeScrollEvent, type NativeSyntheticEvent, Pressable, ScrollView, Text, View } from "react-native";
import { KeyboardAwareScroll } from "@/components/KeyboardAwareScroll";
import { AppleWorm, Bee, Beehive, Butterfly, CarrotPull, Corn, Dragonfly, Drone, Grapes, HoneyDrip, Ladybug, Mushrooms, Pumpkin, RainCloud, RandomCelebration, SeedSprout, Snail, Sun, SunflowerGrow, WateringCan, Wheat, Windmill } from "@/components/Delights";
import { GrowingPlant } from "@/components/GrowingPlant";
import { LeafBurst } from "@/components/LeafBurst";
import { TractorDriveBy } from "@/components/TractorDriveBy";
import { AvatarPicker } from "@/components/AvatarPicker";
import { Body, Button, Card, Field, Muted, SectionHeader, Stars } from "@/components/ui";
import { ApiError, WEB_BASE } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { AuthApi, SellerApi, UploadApi } from "@/lib/services";
import { LOCALE_LABEL, LOCALES, type Locale } from "@/lib/i18n";
import { useLocale } from "@/lib/locale";
import { useTour, useTourTarget } from "@/lib/tour";
import { colors, font, radius, shadow, spacing } from "@/theme";

export default function ProfileScreen() {
  const { user, signOut, hasRole, updateProfile, refresh } = useAuth();
  const [avatarBusy, setAvatarBusy] = useState(false);
  // Optional email, added whenever the member feels like it (usually never).
  const [emailDraft, setEmailDraft] = useState(user?.email ?? "");
  const [emailBusy, setEmailBusy] = useState(false);
  const [emailError, setEmailError] = useState<string | null>(null);
  const [emailSaved, setEmailSaved] = useState(false);
  // Seller (təchizatçı) business identity, shown only to selling members. The
  // place a member adds the VÖEN their first sale needs.
  const [sellerName, setSellerName] = useState("");
  const [sellerVoen, setSellerVoen] = useState("");
  const [sellerOrig, setSellerOrig] = useState({ name: "", voen: "" });
  const [sellerBusy, setSellerBusy] = useState(false);
  const [sellerError, setSellerError] = useState<string | null>(null);
  const [sellerSaved, setSellerSaved] = useState(false);
  const [demo, setDemo] = useState<
    | null
    | "tractor"
    | "plant"
    | "leaf"
    | "bee"
    | "butterfly"
    | "sun"
    | "watering"
    | "wheat"
    | "drone"
    | "windmill"
    | "rain"
    | "ladybug"
    | "snail"
    | "dragonfly"
    | "carrot"
    | "beehive"
    | "apple"
    | "corn"
    | "grapes"
    | "pumpkin"
    | "mushrooms"
    | "seedsprout"
    | "honeydrip"
    | "sunflower"
    | "random"
  >(null);
  const { locale, setLocale, t } = useLocale();
  const { start: startTour } = useTour();
  const router = useRouter();
  const isAdmin = hasRole("admin");
  // Tour targets in this scroll view register the scroller so off-screen sections
  // (e.g. Language) scroll into view before they're spotlit.
  const scrollRef = useRef<ScrollView>(null);
  const scrollY = useRef(0);
  const scroll = { ref: scrollRef, offsetRef: scrollY };
  const languageRef = useTourTarget("profile.language", scroll);

  // Load the seller profile once for selling members (the global user object
  // from register/login does not carry it). Prefills the editor below.
  useEffect(() => {
    if (!user?.is_seller) return;
    let cancelled = false;
    (async () => {
      try {
        const fresh = await SellerApi.get();
        if (cancelled) return;
        const name = fresh.seller_profile?.business_name ?? "";
        const voen = fresh.seller_profile?.voen ?? "";
        setSellerName(name);
        setSellerVoen(voen);
        setSellerOrig({ name, voen });
      } catch {
        /* editor still works; it just starts blank */
      }
    })();
    return () => {
      cancelled = true;
    };
  }, [user?.is_seller]);

  if (!user) return null;

  function onScroll(e: NativeSyntheticEvent<NativeScrollEvent>) {
    scrollY.current = e.nativeEvent.contentOffset.y;
  }

  function replayTour() {
    router.navigate("/(tabs)");
    startTour();
  }

  function confirmSignOut() {
    Alert.alert(t("profile.signOut"), t("profile.signOutConfirm"), [
      { text: t("common.cancel"), style: "cancel" },
      { text: t("profile.signOut"), style: "destructive", onPress: () => signOut() },
    ]);
  }

  function confirmDeleteAccount() {
    Alert.alert(t("profile.deleteAccount"), t("profile.deleteAccountConfirm"), [
      { text: t("common.cancel"), style: "cancel" },
      {
        text: t("profile.deleteAccount"),
        style: "destructive",
        onPress: async () => {
          try {
            await AuthApi.deleteAccount();
            await signOut();
          } catch (e) {
            Alert.alert(t("profile.deleteAccountFailed"), e instanceof Error ? e.message : t("common.error"));
          }
        },
      },
    ]);
  }

  async function onPickAvatar(uri: string, crop?: { x: number; y: number; w: number; h: number }) {
    setAvatarBusy(true);
    try {
      const { url } = await UploadApi.image(uri, crop);
      await updateProfile({ avatar_url: url });
    } catch (e) {
      Alert.alert(t("imagePicker.uploadFailed"), e instanceof Error ? e.message : t("common.failed"));
    } finally {
      setAvatarBusy(false);
    }
  }

  async function saveEmail() {
    setEmailBusy(true);
    setEmailError(null);
    try {
      // Empty clears it: the field is optional, so removing it must be possible.
      await updateProfile({ email: emailDraft.trim() || null });
      setEmailSaved(true);
    } catch (e) {
      setEmailError(
        e instanceof ApiError ? e.errors?.email?.[0] ?? e.message : t("common.failed"),
      );
    } finally {
      setEmailBusy(false);
    }
  }

  async function saveSeller() {
    setSellerBusy(true);
    setSellerError(null);
    try {
      await SellerApi.upsert({ business_name: sellerName.trim(), voen: sellerVoen.trim() || null });
      setSellerOrig({ name: sellerName.trim(), voen: sellerVoen.trim() });
      setSellerSaved(true);
      // Keep the app-wide user fresh so can_sell_goods flips on immediately.
      refresh();
    } catch (e) {
      setSellerError(
        e instanceof ApiError ? e.errors?.voen?.[0] ?? e.errors?.business_name?.[0] ?? e.message : t("common.failed"),
      );
    } finally {
      setSellerBusy(false);
    }
  }

  const sellerDirty = sellerName.trim() !== sellerOrig.name || sellerVoen.trim() !== sellerOrig.voen;

  return (
    <>
    <KeyboardAwareScroll ref={scrollRef} onScroll={onScroll} contentContainerStyle={{ padding: spacing.lg, paddingBottom: spacing.xxl, gap: spacing.lg }}>
      {/* Who am I — one glance: photo, name, rating. */}
      <View style={{ alignItems: "center", gap: spacing.sm, paddingVertical: spacing.md }}>
        <AvatarPicker uri={user.avatar_url} name={user.name} size={98} uploading={avatarBusy} onPick={onPickAvatar} />
        <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.foreground }}>{user.name}</Text>
        {/* The number, not the email: it is what the account actually is, and
            most members have no email at all. */}
        <Muted>{user.phone ?? "–"}</Muted>
        {(user.rating_count ?? 0) > 0 && <Stars value={user.rating_avg} count={user.rating_count} />}
      </View>

      {/* Contact — the one place the optional email gets filled in, long after
          signing up. Never required; the account works fine without it. */}
      <Card style={{ gap: spacing.sm }}>
        <SectionHeader>{t("profile.contact")}</SectionHeader>
        <Field
          label={t("auth.emailOptional")}
          hint={t("auth.emailOptionalHint")}
          placeholder="you@example.com"
          autoCapitalize="none"
          keyboardType="email-address"
          autoComplete="email"
          value={emailDraft}
          onChangeText={(v) => {
            setEmailDraft(v);
            setEmailError(null);
            setEmailSaved(false);
          }}
          error={emailError ?? undefined}
        />
        {emailDraft.trim() !== (user.email ?? "") && (
          <Button title={t("common.save")} onPress={saveEmail} loading={emailBusy} full />
        )}
        {emailSaved && <Muted style={{ color: colors.primary }}>{t("profile.contactSaved")}</Muted>}
      </Card>

      {/* Seller details — only for selling members. The VÖEN gates the first
          Goods sale, so a missing one is called out. */}
      {user.is_seller && (
        <Card style={{ gap: spacing.sm }}>
          <SectionHeader>{t("auth.sellerTitle")}</SectionHeader>
          <Field
            label={t("auth.businessName")}
            placeholder="AqroTexnika MMC"
            value={sellerName}
            onChangeText={(v) => {
              setSellerName(v);
              setSellerError(null);
              setSellerSaved(false);
            }}
          />
          <Field
            label={t("auth.voen")}
            hint={t("auth.voenHint")}
            placeholder="1234567890"
            keyboardType="number-pad"
            value={sellerVoen}
            onChangeText={(v) => {
              setSellerVoen(v.replace(/\D/g, "").slice(0, 10));
              setSellerError(null);
              setSellerSaved(false);
            }}
            error={sellerError ?? undefined}
          />
          {!sellerVoen.trim() && !sellerDirty && (
            <Muted style={{ color: colors.amber }}>{t("auth.voenNeededToSell")}</Muted>
          )}
          {sellerDirty && sellerName.trim().length > 0 && (
            <Button title={t("common.save")} onPress={saveSeller} loading={sellerBusy} full />
          )}
          {sellerSaved && <Muted style={{ color: colors.primary }}>{t("profile.contactSaved")}</Muted>}
        </Card>
      )}

      {/* Language — big, obvious, always one tap away. */}
      <View ref={languageRef}>
        <Card style={{ gap: spacing.sm }}>
          <SectionHeader>{t("profile.language")}</SectionHeader>
          <View style={{ flexDirection: "row", backgroundColor: colors.borderSoft, borderRadius: radius.pill, padding: 4 }}>
            {LOCALES.map((loc: Locale) => {
            const active = locale === loc;
            return (
              <Pressable
                key={loc}
                onPress={() => setLocale(loc)}
                style={{
                  flex: 1,
                  alignItems: "center",
                  justifyContent: "center",
                  paddingVertical: 9,
                  borderRadius: radius.pill,
                  backgroundColor: active ? colors.card : "transparent",
                }}
              >
                <Text style={{ fontWeight: "700", fontSize: font.sm, color: active ? colors.primary : colors.muted }}>
                  {LOCALE_LABEL[loc]}
                </Text>
              </Pressable>
            );
          })}
        </View>
        </Card>
      </View>

      {isAdmin && (
        <Card style={{ gap: 0, paddingVertical: spacing.xs }}>
          <LinkRow icon="shield-checkmark" label={t("admin.panel")} onPress={() => router.push("/admin")} />
        </Card>
      )}

      {/* My things */}
      <Card style={{ gap: 0, paddingVertical: spacing.xs }}>
        <LinkRow icon="pricetags" label={t("profile.myListings")} onPress={() => router.push("/(tabs)/listings")} />
        <LinkRow icon="map" label={t("profile.myFarms")} onPress={() => router.push("/(tabs)/farms")} />
        <LinkRow icon="construct" label={t("equipment.myEquipment")} onPress={() => router.push("/equipment")} />
        <LinkRow icon="card" label={t("profile.billing")} onPress={() => router.push("/billing")} />
        <LinkRow icon="notifications" label={t("profile.notifications")} onPress={() => router.push("/notifications")} />
      </Card>

      {/* Help & about */}
      <Card style={{ gap: 0, paddingVertical: spacing.xs }}>
        <LinkRow icon="chatbubble-ellipses" label={t("support.title")} onPress={() => router.push("/support")} />
        <LinkRow icon="compass" label={t("tour.replay")} onPress={replayTour} />
        <LinkRow
          icon="document-text"
          label={t("legal.terms")}
          onPress={() => router.push("/legal/terms")}
        />
        <LinkRow
          icon="shield-checkmark"
          label={t("legal.privacy")}
          onPress={() => router.push("/legal/privacy")}
        />
      </Card>

      {isAdmin && (
        <Card style={{ gap: 0, paddingVertical: spacing.xs }}>
          <LinkRow
            icon="globe"
            label={t("profile.openWebDashboard")}
            onPress={() => Linking.openURL(WEB_BASE).catch(() => undefined)}
          />
          <LinkRow icon="play-circle" label={t("tour.demoReplay")} onPress={() => router.push("/demo-walkthrough")} />
        </Card>
      )}

      {isAdmin && (
        <Card style={{ gap: spacing.sm }}>
          <SectionHeader>Demo animations</SectionHeader>
          <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
            <View style={{ width: "48%" }}><Button title="🚜 Tractor" variant="outline" size="sm" full onPress={() => setDemo("tractor")} /></View>
            <View style={{ width: "48%" }}><Button title="🌱 Plant" variant="outline" size="sm" full onPress={() => setDemo("plant")} /></View>
            <View style={{ width: "48%" }}><Button title="🍃 Leaves" variant="outline" size="sm" full onPress={() => setDemo("leaf")} /></View>
            <View style={{ width: "48%" }}><Button title="🐝 Bee" variant="outline" size="sm" full onPress={() => setDemo("bee")} /></View>
            <View style={{ width: "48%" }}><Button title="🦋 Butterfly" variant="outline" size="sm" full onPress={() => setDemo("butterfly")} /></View>
            <View style={{ width: "48%" }}><Button title="☀️ Sun" variant="outline" size="sm" full onPress={() => setDemo("sun")} /></View>
            <View style={{ width: "48%" }}><Button title="💧 Watering" variant="outline" size="sm" full onPress={() => setDemo("watering")} /></View>
            <View style={{ width: "48%" }}><Button title="🌾 Wheat" variant="outline" size="sm" full onPress={() => setDemo("wheat")} /></View>
            <View style={{ width: "48%" }}><Button title="🚁 Drone" variant="outline" size="sm" full onPress={() => setDemo("drone")} /></View>
            <View style={{ width: "48%" }}><Button title="🌬️ Windmill" variant="outline" size="sm" full onPress={() => setDemo("windmill")} /></View>
            <View style={{ width: "48%" }}><Button title="🌧️ Rain" variant="outline" size="sm" full onPress={() => setDemo("rain")} /></View>
            <View style={{ width: "48%" }}><Button title="🐞 Ladybug" variant="outline" size="sm" full onPress={() => setDemo("ladybug")} /></View>
            <View style={{ width: "48%" }}><Button title="🐌 Snail" variant="outline" size="sm" full onPress={() => setDemo("snail")} /></View>
            <View style={{ width: "48%" }}><Button title="🪰 Dragonfly" variant="outline" size="sm" full onPress={() => setDemo("dragonfly")} /></View>
            <View style={{ width: "48%" }}><Button title="🥕 Carrot" variant="outline" size="sm" full onPress={() => setDemo("carrot")} /></View>
            <View style={{ width: "48%" }}><Button title="🐝 Beehive" variant="outline" size="sm" full onPress={() => setDemo("beehive")} /></View>
            <View style={{ width: "48%" }}><Button title="🍎 Apple" variant="outline" size="sm" full onPress={() => setDemo("apple")} /></View>
            <View style={{ width: "48%" }}><Button title="🌽 Corn" variant="outline" size="sm" full onPress={() => setDemo("corn")} /></View>
            <View style={{ width: "48%" }}><Button title="🍇 Grapes" variant="outline" size="sm" full onPress={() => setDemo("grapes")} /></View>
            <View style={{ width: "48%" }}><Button title="🎃 Pumpkin" variant="outline" size="sm" full onPress={() => setDemo("pumpkin")} /></View>
            <View style={{ width: "48%" }}><Button title="🍄 Mushrooms" variant="outline" size="sm" full onPress={() => setDemo("mushrooms")} /></View>
            <View style={{ width: "48%" }}><Button title="🌱 Seedling" variant="outline" size="sm" full onPress={() => setDemo("seedsprout")} /></View>
            <View style={{ width: "48%" }}><Button title="🍯 Honey" variant="outline" size="sm" full onPress={() => setDemo("honeydrip")} /></View>
            <View style={{ width: "48%" }}><Button title="🌻 Sunflower" variant="outline" size="sm" full onPress={() => setDemo("sunflower")} /></View>
            <View style={{ width: "100%" }}><Button title="🎲 Random" variant="outline" size="sm" full onPress={() => setDemo("random")} /></View>
          </View>
        </Card>
      )}

      {/* Sign out — unmissable, SmartCustoms-style red row. */}
      <Pressable
        onPress={confirmSignOut}
        accessibilityRole="button"
        style={({ pressed }) => ({
          flexDirection: "row",
          alignItems: "center",
          gap: spacing.md,
          backgroundColor: colors.dangerSoft,
          borderRadius: radius.xl,
          padding: spacing.lg,
          opacity: pressed ? 0.7 : 1,
          ...shadow.card,
        })}
      >
        <Ionicons name="log-out-outline" size={22} color={colors.danger} />
        <Text style={{ flex: 1, fontSize: font.md, fontWeight: "700", color: colors.danger }}>
          {t("profile.signOut")}
        </Text>
      </Pressable>

      {/* Danger zone: soft-close the account (#5). Boxed + labelled so account
          deletion is a clear, discoverable path (App Store / Google Play both
          require one in-app). */}
      <View
        style={{
          borderWidth: 1,
          borderColor: colors.danger,
          borderRadius: radius.xl,
          padding: spacing.lg,
          gap: spacing.sm,
        }}
      >
        <Text
          style={{
            fontSize: font.sm,
            fontWeight: "800",
            color: colors.danger,
            textTransform: "uppercase",
            letterSpacing: 0.5,
          }}
        >
          {t("profile.dangerZone")}
        </Text>
        <Muted>{t("profile.deleteAccountConfirm")}</Muted>
        <Pressable
          onPress={confirmDeleteAccount}
          accessibilityRole="button"
          style={({ pressed }) => ({
            flexDirection: "row",
            alignItems: "center",
            justifyContent: "center",
            gap: spacing.sm,
            backgroundColor: colors.danger,
            borderRadius: radius.lg,
            paddingVertical: spacing.md,
            opacity: pressed ? 0.85 : 1,
          })}
        >
          <Ionicons name="trash-outline" size={18} color="#fff" />
          <Text style={{ fontSize: font.md, fontWeight: "700", color: "#fff" }}>
            {t("profile.deleteAccount")}
          </Text>
        </Pressable>
      </View>

      <Muted style={{ textAlign: "center" }}>{t("profile.version")}</Muted>
    </KeyboardAwareScroll>
      {demo === "tractor" && <TractorDriveBy onDone={() => setDemo(null)} />}
      {demo === "plant" && <GrowingPlant onDone={() => setDemo(null)} />}
      {demo === "leaf" && <LeafBurst onDone={() => setDemo(null)} />}
      {demo === "bee" && <Bee onDone={() => setDemo(null)} />}
      {demo === "butterfly" && <Butterfly onDone={() => setDemo(null)} />}
      {demo === "sun" && <Sun onDone={() => setDemo(null)} />}
      {demo === "watering" && <WateringCan onDone={() => setDemo(null)} />}
      {demo === "wheat" && <Wheat onDone={() => setDemo(null)} />}
      {demo === "drone" && <Drone onDone={() => setDemo(null)} />}
      {demo === "windmill" && <Windmill onDone={() => setDemo(null)} />}
      {demo === "rain" && <RainCloud onDone={() => setDemo(null)} />}
      {demo === "ladybug" && <Ladybug onDone={() => setDemo(null)} />}
      {demo === "snail" && <Snail onDone={() => setDemo(null)} />}
      {demo === "dragonfly" && <Dragonfly onDone={() => setDemo(null)} />}
      {demo === "carrot" && <CarrotPull onDone={() => setDemo(null)} />}
      {demo === "beehive" && <Beehive onDone={() => setDemo(null)} />}
      {demo === "apple" && <AppleWorm onDone={() => setDemo(null)} />}
      {demo === "corn" && <Corn onDone={() => setDemo(null)} />}
      {demo === "grapes" && <Grapes onDone={() => setDemo(null)} />}
      {demo === "pumpkin" && <Pumpkin onDone={() => setDemo(null)} />}
      {demo === "mushrooms" && <Mushrooms onDone={() => setDemo(null)} />}
      {demo === "seedsprout" && <SeedSprout onDone={() => setDemo(null)} />}
      {demo === "honeydrip" && <HoneyDrip onDone={() => setDemo(null)} />}
      {demo === "sunflower" && <SunflowerGrow onDone={() => setDemo(null)} />}
      {demo === "random" && <RandomCelebration onDone={() => setDemo(null)} />}
    </>
  );
}

function LinkRow({ icon, label, onPress }: { icon: keyof typeof Ionicons.glyphMap; label: string; onPress: () => void }) {
  return (
    <Pressable
      onPress={onPress}
      accessibilityRole="button"
      style={({ pressed }) => ({
        flexDirection: "row",
        alignItems: "center",
        gap: spacing.md,
        paddingVertical: 11,
        opacity: pressed ? 0.6 : 1,
      })}
    >
      <View
        style={{
          width: 40,
          height: 40,
          borderRadius: radius.lg,
          backgroundColor: colors.primarySoft,
          alignItems: "center",
          justifyContent: "center",
        }}
      >
        <Ionicons name={icon} size={19} color={colors.primary} />
      </View>
      <Text style={{ flex: 1, fontSize: font.md, color: colors.foreground, fontWeight: "600" }}>{label}</Text>
      <Ionicons name="chevron-forward" size={18} color={colors.mutedSoft} />
    </Pressable>
  );
}
