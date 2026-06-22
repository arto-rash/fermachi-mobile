import { Ionicons } from "@expo/vector-icons";
import { useRouter } from "expo-router";
import { useRef, useState } from "react";
import { Alert, Linking, type NativeScrollEvent, type NativeSyntheticEvent, Pressable, ScrollView, Text, View } from "react-native";
import { AppleWorm, Bee, Beehive, Butterfly, CarrotPull, Cherries, Corn, Dragonfly, Drone, Feijoa, Grapes, Kiwi, Ladybug, Lemon, Mushrooms, Orange, Pumpkin, RainCloud, RandomCelebration, Snail, Sun, WateringCan, Watermelon, Wheat, Windmill } from "@/components/Delights";
import { GrowingPlant } from "@/components/GrowingPlant";
import { LeafBurst } from "@/components/LeafBurst";
import { TractorDriveBy } from "@/components/TractorDriveBy";
import { Avatar, Body, Button, Card, InfoRow, Muted, SectionHeader, Stars } from "@/components/ui";
import { API_BASE, WEB_BASE } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { LOCALE_LABEL, LOCALES, type Locale } from "@/lib/i18n";
import { useLocale } from "@/lib/locale";
import { fmtDate, titleCase } from "@/lib/format";
import { useTour, useTourTarget } from "@/lib/tour";
import type { Role } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

// Localized role chips. Without this, raw slugs ("member") render in English
// even when the app is in Azerbaijani/Russian.
const ROLE_KEY: Record<Role, string> = {
  member: "auth.roleMember",
  operator: "auth.roleOperator",
  admin: "auth.roleAdmin",
};

export default function ProfileScreen() {
  const { user, signOut, hasRole } = useAuth();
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
    | "orange"
    | "lemon"
    | "kiwi"
    | "feijoa"
    | "watermelon"
    | "cherries"
    | "random"
  >(null);
  const { locale, setLocale, t } = useLocale();
  const { start: startTour } = useTour();
  const router = useRouter();
  // Tour targets in this scroll view register the scroller so off-screen sections
  // (e.g. Language) scroll into view before they're spotlit.
  const scrollRef = useRef<ScrollView>(null);
  const scrollY = useRef(0);
  const scroll = { ref: scrollRef, offsetRef: scrollY };
  const headerRef = useTourTarget("profile.header", scroll);
  const languageRef = useTourTarget("profile.language", scroll);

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

  return (
    <>
    <ScrollView ref={scrollRef} onScroll={onScroll} scrollEventThrottle={16} contentContainerStyle={{ padding: spacing.lg, paddingBottom: spacing.xxl, gap: spacing.lg }}>
      <View ref={headerRef}>
        <Card style={{ alignItems: "center", gap: spacing.sm }}>
          <Avatar name={user.name} size={76} />
          <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.foreground }}>{user.name}</Text>
          <View style={{ flexDirection: "row", gap: spacing.sm, flexWrap: "wrap", justifyContent: "center" }}>
            {user.roles.map((r) => (
              <View key={r} style={{ backgroundColor: colors.primarySoft, borderRadius: radius.pill, paddingVertical: 4, paddingHorizontal: 12 }}>
                <Text style={{ color: colors.primary, fontWeight: "700", fontSize: font.xs }}>{t(ROLE_KEY[r] ?? "auth.roleMember")}</Text>
              </View>
            ))}
          </View>
          {(user.rating_count ?? 0) > 0 && <Stars value={user.rating_avg} count={user.rating_count} />}
        </Card>
      </View>

      <Card style={{ gap: 2 }}>
        <SectionHeader>{t("profile.account")}</SectionHeader>
        <InfoRow icon="mail-outline" label={t("profile.email")} value={user.email} />
        {user.phone && <InfoRow icon="call-outline" label={t("profile.phone")} value={user.phone} />}
        {user.region && <InfoRow icon="location-outline" label={t("profile.region")} value={titleCase(user.region)} />}
        {user.country && <InfoRow icon="flag-outline" label={t("profile.country")} value={user.country} />}
        <InfoRow icon="calendar-outline" label={t("profile.joined")} value={fmtDate(user.created_at)} />
      </Card>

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

      {hasRole("admin") && (
        <Card style={{ gap: 0, paddingVertical: spacing.xs }}>
          <LinkRow icon="shield-checkmark-outline" label={t("admin.panel")} onPress={() => router.push("/admin")} />
        </Card>
      )}

      <Card style={{ gap: 0, paddingVertical: spacing.xs }}>
        <LinkRow icon="notifications-outline" label={t("profile.notifications")} onPress={() => router.push("/notifications")} />
        <LinkRow icon="chatbubble-ellipses-outline" label={t("support.title")} onPress={() => router.push("/support")} />
        <LinkRow icon="receipt-outline" label={t("profile.ordersAndBookings")} onPress={() => router.push("/(tabs)/bookings")} />
        <LinkRow icon="pricetags-outline" label={t("profile.myListings")} onPress={() => router.push("/(tabs)/listings")} />
        <LinkRow icon="map-outline" label={t("profile.myFarms")} onPress={() => router.push("/(tabs)/farms")} />
        <LinkRow icon="construct-outline" label={t("equipment.myEquipment")} onPress={() => router.push("/equipment")} />
        <LinkRow
          icon="globe-outline"
          label={t("profile.openWebDashboard")}
          onPress={() => Linking.openURL(WEB_BASE).catch(() => undefined)}
        />
        <LinkRow
          icon="document-text-outline"
          label={t("legal.terms")}
          onPress={() => Linking.openURL(`${WEB_BASE}/terms`).catch(() => undefined)}
        />
        <LinkRow
          icon="shield-checkmark-outline"
          label={t("legal.privacy")}
          onPress={() => Linking.openURL(`${WEB_BASE}/privacy`).catch(() => undefined)}
        />
        <LinkRow icon="compass-outline" label={t("tour.replay")} onPress={replayTour} />
        <LinkRow icon="play-circle-outline" label={t("tour.demoReplay")} onPress={() => router.push("/demo-walkthrough")} />
      </Card>

      {hasRole("admin") && (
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
            <View style={{ width: "48%" }}><Button title="🍊 Orange" variant="outline" size="sm" full onPress={() => setDemo("orange")} /></View>
            <View style={{ width: "48%" }}><Button title="🍋 Lemon" variant="outline" size="sm" full onPress={() => setDemo("lemon")} /></View>
            <View style={{ width: "48%" }}><Button title="🥝 Kiwi" variant="outline" size="sm" full onPress={() => setDemo("kiwi")} /></View>
            <View style={{ width: "48%" }}><Button title="🟢 Feijoa" variant="outline" size="sm" full onPress={() => setDemo("feijoa")} /></View>
            <View style={{ width: "48%" }}><Button title="🍉 Watermelon" variant="outline" size="sm" full onPress={() => setDemo("watermelon")} /></View>
            <View style={{ width: "48%" }}><Button title="🍒 Cherries" variant="outline" size="sm" full onPress={() => setDemo("cherries")} /></View>
            <View style={{ width: "100%" }}><Button title="🎲 Random" variant="outline" size="sm" full onPress={() => setDemo("random")} /></View>
          </View>
        </Card>
      )}

      <Card style={{ gap: spacing.sm }}>
        <SectionHeader>{t("profile.connection")}</SectionHeader>
        <Body style={{ color: colors.muted, fontSize: font.sm }}>{t("profile.apiEndpoint")}</Body>
        <Text style={{ fontFamily: "monospace", fontSize: font.xs, color: colors.foreground }}>{API_BASE}</Text>
      </Card>

      <Button title={t("profile.signOut")} icon="log-out-outline" variant="outline" full onPress={confirmSignOut} />
      <Muted style={{ textAlign: "center" }}>{t("profile.version")}</Muted>
    </ScrollView>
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
      {demo === "orange" && <Orange onDone={() => setDemo(null)} />}
      {demo === "lemon" && <Lemon onDone={() => setDemo(null)} />}
      {demo === "kiwi" && <Kiwi onDone={() => setDemo(null)} />}
      {demo === "feijoa" && <Feijoa onDone={() => setDemo(null)} />}
      {demo === "watermelon" && <Watermelon onDone={() => setDemo(null)} />}
      {demo === "cherries" && <Cherries onDone={() => setDemo(null)} />}
      {demo === "random" && <RandomCelebration onDone={() => setDemo(null)} />}
    </>
  );
}

function LinkRow({ icon, label, onPress }: { icon: keyof typeof Ionicons.glyphMap; label: string; onPress: () => void }) {
  return (
    <Pressable onPress={onPress} style={{ flexDirection: "row", alignItems: "center", gap: spacing.md, paddingVertical: spacing.md }}>
      <Ionicons name={icon} size={20} color={colors.primary} />
      <Text style={{ flex: 1, fontSize: font.base, color: colors.foreground, fontWeight: "500" }}>{label}</Text>
      <Ionicons name="chevron-forward" size={18} color={colors.mutedSoft} />
    </Pressable>
  );
}
