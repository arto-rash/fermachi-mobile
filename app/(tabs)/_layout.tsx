import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { Tabs, useRouter } from "expo-router";
import { Platform, Pressable, View, Text } from "react-native";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { MessagingApi, NotificationApi } from "@/lib/services";
import { colors } from "@/theme";

// Demo-friendly "instant" updates: Expo Go can't do real push notifications
// (needs a dev build), so the header badges poll fast instead.
const BADGE_POLL_MS = 5_000;

function CountBadge({ count }: { count: number }) {
  if (count <= 0) return null;
  return (
    <View
      style={{
        position: "absolute",
        top: -4,
        right: -6,
        minWidth: 16,
        height: 16,
        borderRadius: 8,
        backgroundColor: colors.danger,
        alignItems: "center",
        justifyContent: "center",
        paddingHorizontal: 3,
      }}
    >
      <Text style={{ color: "#fff", fontSize: 10, fontWeight: "700" }}>{count > 9 ? "9+" : count}</Text>
    </View>
  );
}

function AiButton() {
  const router = useRouter();
  const t = useT();
  return (
    <Pressable
      onPress={() => router.push("/ai")}
      hitSlop={10}
      accessibilityRole="button"
      accessibilityLabel={t("ai.title")}
      style={{ marginRight: 18 }}
    >
      <Ionicons name="sparkles-outline" size={23} color={colors.primary} />
    </Pressable>
  );
}

function MessagesButton() {
  const router = useRouter();
  const t = useT();
  const { data } = useQuery({
    queryKey: qk.conversations,
    queryFn: MessagingApi.conversations,
    refetchInterval: BADGE_POLL_MS,
  });
  const unread = (data ?? []).reduce((sum, c) => sum + (c.unread_count ?? 0), 0);
  return (
    <Pressable
      onPress={() => router.push("/(tabs)/messages")}
      hitSlop={10}
      accessibilityRole="button"
      accessibilityLabel={t("tabs.messages")}
      style={{ marginRight: 16 }}
    >
      <Ionicons name="chatbubbles-outline" size={23} color={colors.foreground} />
      <CountBadge count={unread} />
    </Pressable>
  );
}

function NotificationBell() {
  const router = useRouter();
  const { data } = useQuery({
    queryKey: qk.notifications,
    queryFn: () => NotificationApi.list(),
    refetchInterval: BADGE_POLL_MS,
  });
  const unread = data?.unread_count ?? 0;
  return (
    <Pressable
      onPress={() => router.push("/notifications")}
      hitSlop={10}
      style={{ marginRight: 16 }}
    >
      <Ionicons name="notifications-outline" size={24} color={colors.foreground} />
      <CountBadge count={unread} />
    </Pressable>
  );
}

export default function TabsLayout() {
  const { hasRole } = useAuth();
  const t = useT();
  const isOperator = hasRole("operator");

  const screen = {
    headerStyle: { backgroundColor: colors.background },
    headerShadowVisible: false,
    headerTitleStyle: { fontWeight: "700" as const },
    headerRight: () => (
      <View style={{ flexDirection: "row", alignItems: "center" }}>
        <AiButton />
        <MessagesButton />
        <NotificationBell />
      </View>
    ),
  };

  return (
    <Tabs
      screenOptions={{
        tabBarActiveTintColor: colors.primary,
        tabBarInactiveTintColor: colors.muted,
        tabBarStyle: {
          backgroundColor: colors.card,
          borderTopColor: colors.border,
          // On web the bar reserves a bottom safe-area inset (e.g. the iPhone
          // home-indicator gap in device emulation), which shows as an empty
          // white strip. Browsers don't need it — pin a compact flush height.
          ...(Platform.OS === "web" ? { height: 58, paddingBottom: 6 } : null),
        },
        // 6 tabs share a narrow mobile-web viewport; the web tab bar keeps labels
        // on one line and ellipsizes overflow ("Ana səhifə" → "Ana sa…"). A smaller
        // label + tighter item padding lets the longest Azerbaijani labels fit.
        tabBarLabelStyle: { fontSize: 11, fontWeight: "600" },
        tabBarItemStyle: { paddingHorizontal: 2 },
        ...screen,
      }}
    >
      <Tabs.Screen
        name="index"
        options={{
          title: t("tabs.home"),
          tabBarIcon: ({ color, size }) => <Ionicons name="home-outline" size={size} color={color} />,
        }}
      />
      <Tabs.Screen
        name="discover"
        options={{
          title: t("tabs.discover"),
          tabBarIcon: ({ color, size }) => <Ionicons name="search-outline" size={size} color={color} />,
        }}
      />
      <Tabs.Screen
        name="bookings"
        options={{
          // Members track their orders; operators also see assigned jobs here.
          title: isOperator ? t("tabs.jobs") : t("tabs.orders"),
          tabBarIcon: ({ color, size }) => <Ionicons name="receipt-outline" size={size} color={color} />,
        }}
      />
      <Tabs.Screen
        name="listings"
        options={{
          title: t("tabs.listings"),
          tabBarIcon: ({ color, size }) => <Ionicons name="pricetags-outline" size={size} color={color} />,
        }}
      />
      {/* Messages lives in the header (top-right) instead of the bottom bar to
          keep the tab bar uncrowded on narrow screens; still routable here. */}
      <Tabs.Screen name="messages" options={{ href: null, title: t("tabs.messages") }} />
      <Tabs.Screen
        name="profile"
        options={{
          title: t("tabs.profile"),
          tabBarIcon: ({ color, size }) => <Ionicons name="person-circle-outline" size={size} color={color} />,
        }}
      />
      {/* Farms remain reachable from the booking flow & profile, not a top-level tab. */}
      <Tabs.Screen name="farms" options={{ href: null, title: t("tabs.farms") }} />
    </Tabs>
  );
}
