import { Ionicons } from "@expo/vector-icons";
import { useRouter } from "expo-router";
import { useRef, useState } from "react";
import { Alert, Linking, type NativeScrollEvent, type NativeSyntheticEvent, Pressable, ScrollView, Text, View } from "react-native";
import { AppleWorm, Bee, Beehive, Butterfly, CarrotPull, Cherries, Corn, Dragonfly, Drone, Feijoa, Grapes, Kiwi, Ladybug, Lemon, Mushrooms, Orange, Pumpkin, RainCloud, RandomCelebration, Snail, Sun, WateringCan, Watermelon, Wheat, Windmill } from "@/components/Delights";
import { GrowingPlant } from "@/components/GrowingPlant";
import { LeafBurst } from "@/components/LeafBurst";
import { TractorDriveBy } from "@/components/TractorDriveBy";
import { AvatarPicker } from "@/components/AvatarPicker";
import { Body, Button, Card, Muted, SectionHeader, Stars } from "@/components/ui";
import { API_BASE, WEB_BASE } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { UploadApi } from "@/lib/services";
import { LOCALE_LABEL, LOCALES, type Locale } from "@/lib/i18n";
import { useLocale } from "@/lib/locale";
import { useTour, useTourTarget } from "@/lib/tour";
import { colors, font, radius, shadow, spacing } from "@/theme";

export default function ProfileScreen() {
  const { user, signOut, hasRole, updateProfile } = useAuth();
  const [avatarBusy, setAvatarBusy] = useState(false);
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
  const isAdmin = hasRole("admin");
  // Tour targets in this scroll view register the scroller so off-screen sections
  // (e.g. Language) scroll into view before they're spotlit.
  const scrollRef = useRef<ScrollView>(null);
  const scrollY = useRef(0);
  const scroll = { ref: scrollRef, offsetRef: scrollY };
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

  async function onPickAvatar(uri: string) {
    setAvatarBusy(true);
    try {
      const { url } = await UploadApi.image(uri);
      await updateProfile({ avatar_url: url });
    } catch (e) {
      Alert.alert(t("imagePicker.uploadFailed"), e instanceof Error ? e.message : t("common.failed"));
    } finally {
      setAvatarBusy(false);
    }
  }

  return (
    <>
    <ScrollView ref={scrollRef} onScroll={onScroll} scrollEventThrottle={16} contentContainerStyle={{ padding: spacing.lg, paddingBottom: spacing.xxl, gap: spacing.lg }}>
      {/* Who am I — one glance: photo, name, rating. */}
      <View style={{ alignItems: "center", gap: spacing.sm, paddingVertical: spacing.md }}>
        <AvatarPicker uri={user.avatar_url} name={user.name} size={98} uploading={avatarBusy} onPick={onPickAvatar} />
        <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.foreground }}>{user.name}</Text>
        <Muted>{user.email}</Muted>
        {(user.rating_count ?? 0) > 0 && <Stars value={user.rating_avg} count={user.rating_count} />}
      </View>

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
        <LinkRow icon="notifications" label={t("profile.notifications")} onPress={() => router.push("/notifications")} />
      </Card>

      {/* Help & about */}
      <Card style={{ gap: 0, paddingVertical: spacing.xs }}>
        <LinkRow icon="chatbubble-ellipses" label={t("support.title")} onPress={() => router.push("/support")} />
        <LinkRow icon="compass" label={t("tour.replay")} onPress={replayTour} />
        <LinkRow
          icon="document-text"
          label={t("legal.terms")}
          onPress={() => Linking.openURL(`${WEB_BASE}/terms`).catch(() => undefined)}
        />
        <LinkRow
          icon="shield-checkmark"
          label={t("legal.privacy")}
          onPress={() => Linking.openURL(`${WEB_BASE}/privacy`).catch(() => undefined)}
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

      {isAdmin && (
        <Card style={{ gap: spacing.sm }}>
          <SectionHeader>{t("profile.connection")}</SectionHeader>
          <Body style={{ color: colors.muted, fontSize: font.sm }}>{t("profile.apiEndpoint")}</Body>
          <Text style={{ fontFamily: "monospace", fontSize: font.xs, color: colors.foreground }}>{API_BASE}</Text>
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
