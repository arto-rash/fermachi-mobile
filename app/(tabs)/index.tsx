import { Ionicons, MaterialCommunityIcons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { Redirect, useRouter } from "expo-router";
import { useEffect, useState, type ReactNode } from "react";
import { Pressable, RefreshControl, ScrollView, Text, View } from "react-native";
import Animated, {
  FadeInDown,
  useAnimatedStyle,
  useSharedValue,
  withRepeat,
  withSequence,
  withSpring,
  withTiming,
} from "react-native-reanimated";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { BannerCarousel } from "@/components/BannerCarousel";
import { GrowingPlant } from "@/components/GrowingPlant";
import { TractorDriveBy } from "@/components/TractorDriveBy";
import { Avatar, SectionHeader } from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { BookingApi } from "@/lib/services";
import { useTour, useTourTarget } from "@/lib/tour";
import { useUnreadMessages, useUnreadNotifications } from "@/lib/unread";
import { colors, font, radius, shadow, spacing } from "@/theme";

// Reset each app launch — the welcome sprout plays only on the first home view.
let plantShownThisLaunch = false;

const ACTIVE_STATUSES = new Set(["pending", "accepted", "in_progress", "scheduled"]);

export default function HomeScreen() {
  const { hasRole } = useAuth();
  const isAdmin = hasRole("admin");
  const [plant, setPlant] = useState(false);
  // Pull-to-refresh drives the tractor across the bottom: refreshing = plowing.
  const [tractor, setTractor] = useState(false);
  const { maybeStart } = useTour();
  const t = useT();
  const router = useRouter();

  // First arrival on home (after intro slides + login) kicks off the tour once,
  // and plays a one-time growing-seedling flourish. Admins skip the consumer home
  // entirely — they go straight to the admin console.
  useEffect(() => {
    if (isAdmin) return;
    maybeStart();
    if (!plantShownThisLaunch) {
      plantShownThisLaunch = true;
      setPlant(true);
    }
  }, [maybeStart, isAdmin]);

  const bookings = useQuery({
    queryKey: qk.bookings({ per_page: 50 }),
    queryFn: () => BookingApi.list({ per_page: 50 }),
    enabled: !isAdmin,
  });
  const activeCount = (bookings.data?.data ?? []).filter((b) => ACTIVE_STATUSES.has(b.status)).length;

  const servicesRef = useTourTarget("services");
  const aiRef = useTourTarget("ai");

  if (isAdmin) return <Redirect href="/admin" />;

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <ScrollView
        contentContainerStyle={{ paddingBottom: spacing.xxl }}
        refreshControl={
          <RefreshControl
            refreshing={bookings.isRefetching}
            onRefresh={() => {
              setTractor(true);
              bookings.refetch();
            }}
            tintColor="#fff"
          />
        }
      >
        <HeroHeader />

        <View style={{ paddingHorizontal: spacing.lg, marginTop: -46, gap: spacing.lg }}>
          <Animated.View entering={FadeInDown.springify().damping(18)}>
            <ActiveOrdersCard
              count={activeCount}
              loaded={!bookings.isLoading}
              onPress={() => router.push("/(tabs)/bookings")}
            />
          </Animated.View>

          <Animated.View ref={aiRef} entering={FadeInDown.delay(60).springify().damping(18)}>
            <AiBanner onPress={() => router.push("/ai")} />
          </Animated.View>

          <Animated.View ref={servicesRef} entering={FadeInDown.delay(120).springify().damping(18)}>
            <SectionHeader>{t("home.services")}</SectionHeader>
            <ServicesGrid />
          </Animated.View>

          <Animated.View entering={FadeInDown.delay(180).springify().damping(18)}>
            <Pressable
              onPress={() => router.push("/requests")}
              style={({ pressed }) => ({
                flexDirection: "row",
                alignItems: "center",
                gap: spacing.md,
                backgroundColor: colors.card,
                borderWidth: 1,
                borderColor: colors.border,
                borderRadius: radius.xl,
                padding: spacing.md,
                opacity: pressed ? 0.7 : 1,
                ...shadow.card,
              })}
            >
              <View
                style={{
                  width: 40,
                  height: 40,
                  borderRadius: radius.lg,
                  backgroundColor: colors.infoSoft,
                  alignItems: "center",
                  justifyContent: "center",
                }}
              >
                <Ionicons name="megaphone" size={19} color={colors.info} />
              </View>
              <View style={{ flex: 1 }}>
                <Text style={{ fontWeight: "700", fontSize: font.base, color: colors.foreground }}>
                  {t("home.nearbyRequests")}
                </Text>
                <Text style={{ fontSize: font.xs, color: colors.muted }}>{t("home.nearbyRequestsHint")}</Text>
              </View>
              <Ionicons name="chevron-forward" size={18} color={colors.mutedSoft} />
            </Pressable>
          </Animated.View>

          <BannerCarousel />
        </View>
      </ScrollView>
      {plant && <GrowingPlant onDone={() => setPlant(false)} />}
      {tractor && (
        <View pointerEvents="none" style={{ position: "absolute", top: 0, right: 0, bottom: 0, left: 0 }}>
          <TractorDriveBy onDone={() => setTractor(false)} />
        </View>
      )}
    </View>
  );
}

// ------------------------------------------------------------- Hero header
function HeroHeader() {
  const { user } = useAuth();
  const t = useT();
  const router = useRouter();
  const insets = useSafeAreaInsets();
  const unreadMsg = useUnreadMessages();
  const unreadNotif = useUnreadNotifications();
  const hour = new Date().getHours();
  const part = hour < 12 ? t("home.goodMorning") : hour < 18 ? t("home.goodAfternoon") : t("home.goodEvening");
  const first = user?.name?.split(" ")[0] ?? t("home.there");

  return (
    <View
      style={{
        backgroundColor: colors.primary,
        paddingTop: insets.top + spacing.md,
        paddingHorizontal: spacing.lg,
        paddingBottom: 46 + spacing.xl,
        borderBottomLeftRadius: 30,
        borderBottomRightRadius: 30,
        overflow: "hidden",
      }}
    >
      {/* Soft decorative field-circles, same trick the LP hero uses. */}
      <View style={{ position: "absolute", top: -50, right: -40, width: 170, height: 170, borderRadius: 85, backgroundColor: "rgba(255,255,255,0.07)" }} />
      <View style={{ position: "absolute", top: 40, right: 60, width: 90, height: 90, borderRadius: 45, backgroundColor: "rgba(255,255,255,0.06)" }} />
      <View style={{ position: "absolute", bottom: -30, left: -30, width: 120, height: 120, borderRadius: 60, backgroundColor: "rgba(255,255,255,0.05)" }} />

      <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.md }}>
        <Pressable onPress={() => router.push("/(tabs)/profile")} accessibilityRole="button">
          <View style={{ borderWidth: 2, borderColor: "rgba(255,255,255,0.55)", borderRadius: 27, padding: 2 }}>
            <Avatar name={user?.name} size={46} />
          </View>
        </Pressable>
        <View style={{ flex: 1 }}>
          <Text style={{ color: "rgba(255,255,255,0.82)", fontSize: font.sm }}>{part},</Text>
          <Text style={{ color: "#fff", fontSize: font.xl, fontWeight: "800", letterSpacing: -0.4 }} numberOfLines={1}>
            {first}!
          </Text>
        </View>
        <HeaderIcon
          icon="chatbubbles-outline"
          count={unreadMsg}
          label={t("tabs.messages")}
          onPress={() => router.push("/(tabs)/messages")}
        />
        <HeaderIcon
          icon="notifications-outline"
          count={unreadNotif}
          label={t("profile.notifications")}
          onPress={() => router.push("/notifications")}
        />
      </View>
    </View>
  );
}

function HeaderIcon({
  icon,
  count,
  label,
  onPress,
}: {
  icon: keyof typeof Ionicons.glyphMap;
  count: number;
  label: string;
  onPress: () => void;
}) {
  return (
    <Pressable
      onPress={onPress}
      hitSlop={8}
      accessibilityRole="button"
      accessibilityLabel={label}
      style={({ pressed }) => ({
        width: 42,
        height: 42,
        borderRadius: 21,
        backgroundColor: "rgba(255,255,255,0.14)",
        alignItems: "center",
        justifyContent: "center",
        opacity: pressed ? 0.7 : 1,
      })}
    >
      <Ionicons name={icon} size={21} color="#fff" />
      {count > 0 && (
        <View
          style={{
            position: "absolute",
            top: 4,
            right: 4,
            minWidth: 16,
            height: 16,
            borderRadius: 8,
            backgroundColor: colors.accent,
            alignItems: "center",
            justifyContent: "center",
            paddingHorizontal: 3,
          }}
        >
          <Text style={{ color: "#3a2a08", fontSize: 10, fontWeight: "800" }}>{count > 9 ? "9+" : count}</Text>
        </View>
      )}
    </Pressable>
  );
}

// ------------------------------------------------------- Active orders card
function ActiveOrdersCard({ count, loaded, onPress }: { count: number; loaded: boolean; onPress: () => void }) {
  const t = useT();
  return (
    <Pressable
      onPress={onPress}
      accessibilityRole="button"
      style={({ pressed }) => ({
        flexDirection: "row",
        alignItems: "center",
        gap: spacing.md,
        backgroundColor: colors.card,
        borderRadius: radius.xl,
        padding: spacing.lg,
        opacity: pressed ? 0.8 : 1,
        ...shadow.raised,
      })}
    >
      <View
        style={{
          width: 62,
          height: 62,
          borderRadius: 31,
          backgroundColor: colors.primarySoft,
          borderWidth: 3,
          borderColor: colors.primary,
          alignItems: "center",
          justifyContent: "center",
        }}
      >
        <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.primary }}>
          {loaded ? (count > 99 ? "99+" : String(count)) : "–"}
        </Text>
      </View>
      <View style={{ flex: 1 }}>
        <Text style={{ fontSize: font.md, fontWeight: "800", color: colors.foreground }}>
          {t("home.activeOrders")}
        </Text>
        <Text style={{ fontSize: font.sm, color: colors.muted }}>
          {count > 0 ? t("home.ordersHint") : t("home.noActiveOrders")}
        </Text>
      </View>
      <View
        style={{
          width: 34,
          height: 34,
          borderRadius: 17,
          backgroundColor: colors.borderSoft,
          alignItems: "center",
          justifyContent: "center",
        }}
      >
        <Ionicons name="chevron-forward" size={18} color={colors.primary} />
      </View>
    </Pressable>
  );
}

// -------------------------------------------------------------- AI banner
function AiBanner({ onPress }: { onPress: () => void }) {
  const t = useT();
  return (
    <Pressable
      onPress={onPress}
      accessibilityRole="button"
      style={({ pressed }) => ({
        backgroundColor: colors.accent,
        borderRadius: radius.xl,
        padding: spacing.lg,
        flexDirection: "row",
        alignItems: "center",
        gap: spacing.md,
        overflow: "hidden",
        opacity: pressed ? 0.85 : 1,
        ...shadow.card,
      })}
    >
      <View style={{ position: "absolute", top: -34, right: 46, width: 110, height: 110, borderRadius: 55, backgroundColor: "rgba(255,255,255,0.16)" }} />
      <View style={{ position: "absolute", bottom: -40, left: -20, width: 100, height: 100, borderRadius: 50, backgroundColor: "rgba(255,255,255,0.10)" }} />
      <View style={{ flex: 1, gap: 2 }}>
        <Text style={{ fontSize: font.lg, fontWeight: "800", color: "#33240a" }}>{t("ai.title")}</Text>
        <Text style={{ fontSize: font.sm, color: "#52400f" }}>{t("ai.subtitle")}</Text>
      </View>
      <MiniBot />
      <Ionicons name="chevron-forward" size={20} color="#52400f" />
    </Pressable>
  );
}

/** Tiny geometric robot with a gentle bob and a blink — the app's guide mascot. */
function MiniBot() {
  const bob = useSharedValue(0);
  const eye = useSharedValue(1);

  useEffect(() => {
    bob.value = withRepeat(
      withSequence(withTiming(-4, { duration: 1000 }), withTiming(0, { duration: 1000 })),
      -1,
      true,
    );
    eye.value = withRepeat(
      withSequence(
        withTiming(1, { duration: 2400 }),
        withTiming(0.12, { duration: 90 }),
        withTiming(1, { duration: 140 }),
      ),
      -1,
      false,
    );
  }, [bob, eye]);

  const bodyStyle = useAnimatedStyle(() => ({ transform: [{ translateY: bob.value }] }));
  const eyeStyle = useAnimatedStyle(() => ({ transform: [{ scaleY: eye.value }] }));

  const shell = "#fffdf6";
  const dark = "#33240a";

  return (
    <Animated.View style={[{ alignItems: "center" }, bodyStyle]}>
      {/* antenna */}
      <View style={{ width: 7, height: 7, borderRadius: 4, backgroundColor: dark, marginBottom: 1 }} />
      <View style={{ width: 3, height: 7, backgroundColor: dark, borderRadius: 2, marginBottom: 1 }} />
      {/* head */}
      <View
        style={{
          width: 46,
          height: 34,
          borderRadius: 11,
          backgroundColor: shell,
          alignItems: "center",
          justifyContent: "center",
          flexDirection: "row",
          gap: 9,
        }}
      >
        <Animated.View style={[{ width: 8, height: 13, borderRadius: 4, backgroundColor: dark }, eyeStyle]} />
        <Animated.View style={[{ width: 8, height: 13, borderRadius: 4, backgroundColor: dark }, eyeStyle]} />
      </View>
      {/* body */}
      <View
        style={{
          width: 34,
          height: 16,
          borderBottomLeftRadius: 9,
          borderBottomRightRadius: 9,
          borderTopLeftRadius: 4,
          borderTopRightRadius: 4,
          backgroundColor: shell,
          marginTop: 2,
          alignItems: "center",
          justifyContent: "center",
        }}
      >
        <View style={{ width: 14, height: 4, borderRadius: 2, backgroundColor: colors.accent }} />
      </View>
    </Animated.View>
  );
}

// ------------------------------------------------------------ Services grid
type Service = {
  key: string;
  labelKey: string;
  render: (color: string) => ReactNode;
  bubble: string;
  fg: string;
  filled?: boolean;
  go: (router: ReturnType<typeof useRouter>) => void;
};

const SERVICES: Service[] = [
  {
    key: "rent",
    labelKey: "home.rentMachinery",
    render: (c) => <MaterialCommunityIcons name="tractor-variant" size={27} color={c} />,
    bubble: colors.primarySoft,
    fg: colors.primary,
    go: (r) => r.push({ pathname: "/(tabs)/discover", params: { type: "rental" } }),
  },
  {
    key: "services",
    labelKey: "home.fieldServices",
    render: (c) => <MaterialCommunityIcons name="sprout" size={27} color={c} />,
    bubble: colors.infoSoft,
    fg: colors.info,
    go: (r) => r.push({ pathname: "/(tabs)/discover", params: { type: "service" } }),
  },
  {
    key: "buy",
    labelKey: "home.buySupplies",
    render: (c) => <MaterialCommunityIcons name="basket-outline" size={26} color={c} />,
    bubble: colors.accentSoft,
    fg: colors.amber,
    go: (r) => r.push({ pathname: "/(tabs)/discover", params: { type: "goods" } }),
  },
  {
    key: "sell",
    labelKey: "home.sellAndEarn",
    render: (c) => <MaterialCommunityIcons name="hand-coin-outline" size={26} color={c} />,
    bubble: "rgba(255,255,255,0.2)",
    fg: "#fff",
    filled: true,
    go: (r) => r.push("/(tabs)/listings"),
  },
];

function ServicesGrid() {
  const router = useRouter();
  return (
    <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.md }}>
      {SERVICES.map((s) => (
        <ServiceCard key={s.key} service={s} onPress={() => s.go(router)} />
      ))}
    </View>
  );
}

function ServiceCard({ service, onPress }: { service: Service; onPress: () => void }) {
  const t = useT();
  const scale = useSharedValue(1);
  const style = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));
  return (
    <Animated.View style={[{ flexGrow: 1, flexBasis: "46%" }, style]}>
      <Pressable
        onPress={onPress}
        onPressIn={() => (scale.value = withSpring(0.97, { damping: 20, stiffness: 300 }))}
        onPressOut={() => (scale.value = withSpring(1, { damping: 20, stiffness: 300 }))}
        accessibilityRole="button"
        style={{
          backgroundColor: service.filled ? colors.primary : colors.card,
          borderWidth: service.filled ? 0 : 1,
          borderColor: colors.border,
          borderRadius: radius.xl,
          padding: spacing.lg,
          minHeight: 128,
          gap: spacing.md,
          ...(service.filled ? shadow.primary : shadow.card),
        }}
      >
        <View
          style={{
            width: 52,
            height: 52,
            borderRadius: 17,
            backgroundColor: service.bubble,
            alignItems: "center",
            justifyContent: "center",
          }}
        >
          {service.render(service.fg)}
        </View>
        <Text
          style={{
            fontSize: font.base,
            fontWeight: "700",
            color: service.filled ? "#fff" : colors.foreground,
          }}
        >
          {t(service.labelKey)}
        </Text>
      </Pressable>
    </Animated.View>
  );
}
