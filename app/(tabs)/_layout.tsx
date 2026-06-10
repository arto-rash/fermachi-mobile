import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { Tabs, useRouter } from "expo-router";
import { Pressable, View, Text } from "react-native";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { NotificationApi } from "@/lib/services";
import { colors, font } from "@/theme";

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

function NotificationBell() {
  const router = useRouter();
  const { data } = useQuery({
    queryKey: qk.notifications,
    queryFn: () => NotificationApi.list(),
    refetchInterval: 60_000,
  });
  const unread = data?.unread_count ?? 0;
  return (
    <Pressable
      onPress={() => router.push("/notifications")}
      hitSlop={10}
      style={{ marginRight: 16 }}
    >
      <Ionicons name="notifications-outline" size={24} color={colors.foreground} />
      {unread > 0 && (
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
          <Text style={{ color: "#fff", fontSize: 10, fontWeight: "700" }}>
            {unread > 9 ? "9+" : unread}
          </Text>
        </View>
      )}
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
        },
        tabBarLabelStyle: { fontSize: font.xs, fontWeight: "600" },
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
      <Tabs.Screen
        name="messages"
        options={{
          title: t("tabs.messages"),
          tabBarIcon: ({ color, size }) => <Ionicons name="chatbubbles-outline" size={size} color={color} />,
        }}
      />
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
