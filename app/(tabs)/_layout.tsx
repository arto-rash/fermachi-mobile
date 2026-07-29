import { Ionicons } from "@expo/vector-icons";
import { Tabs, useRouter } from "expo-router";
import { useState } from "react";
import { Platform, Pressable, View, Text } from "react-native";
import Animated, { Easing, useAnimatedStyle, useSharedValue, withSpring, withTiming } from "react-native-reanimated";
import { ServicesSheet } from "@/components/ServicesSheet";
import { WhatsAppHeaderButton } from "@/components/WhatsAppFab";
import { useT } from "@/lib/locale";
import { useTourTarget } from "@/lib/tour";
import { useUnreadMessages, useUnreadNotifications } from "@/lib/unread";
import { colors, shadow } from "@/theme";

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

function MessagesButton() {
  const router = useRouter();
  const t = useT();
  const unread = useUnreadMessages();
  return (
    <Pressable
      onPress={() => router.push("/(tabs)/messages")}
      hitSlop={10}
      accessibilityRole="button"
      accessibilityLabel={t("tabs.messages")}
      style={{ marginRight: 18 }}
    >
      <Ionicons name="chatbubbles-outline" size={23} color={colors.foreground} />
      <CountBadge count={unread} />
    </Pressable>
  );
}

function NotificationBell() {
  const router = useRouter();
  const unread = useUnreadNotifications();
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

/** The big raised "+" in the middle of the tab bar. Opens the services sheet. */
function CreateButton({ open, onPress }: { open: boolean; onPress: () => void }) {
  const targetRef = useTourTarget("create");
  const pressed = useSharedValue(0);
  const style = useAnimatedStyle(() => ({
    transform: [
      { scale: 1 - pressed.value * 0.08 },
      { rotate: withTiming(open ? "45deg" : "0deg", { duration: 200, easing: Easing.out(Easing.cubic) }) },
    ],
  }));
  return (
    <Pressable
      onPress={onPress}
      onPressIn={() => (pressed.value = withSpring(1, { damping: 20, stiffness: 300 }))}
      onPressOut={() => (pressed.value = withSpring(0, { damping: 20, stiffness: 300 }))}
      accessibilityRole="button"
      accessibilityLabel="+"
      style={{ flex: 1, alignItems: "center" }}
    >
      <View ref={targetRef} collapsable={false} style={{ marginTop: -20 }}>
        <Animated.View
          style={[
            {
              width: 58,
              height: 58,
              borderRadius: 29,
              backgroundColor: colors.primary,
              alignItems: "center",
              justifyContent: "center",
              borderWidth: 4,
              borderColor: colors.card,
            },
            shadow.primary,
            style,
          ]}
        >
          <Ionicons name="add" size={32} color="#fff" />
        </Animated.View>
      </View>
    </Pressable>
  );
}

export default function TabsLayout() {
  const t = useT();
  const [sheetOpen, setSheetOpen] = useState(false);

  const screen = {
    headerStyle: { backgroundColor: colors.background },
    headerShadowVisible: false,
    headerTitleStyle: { fontWeight: "700" as const },
    headerRight: () => (
      <View style={{ flexDirection: "row", alignItems: "center" }}>
        <MessagesButton />
        <NotificationBell />
      </View>
    ),
  };

  return (
    <View style={{ flex: 1 }}>
      <Tabs
        screenOptions={{
          tabBarActiveTintColor: colors.primary,
          tabBarInactiveTintColor: colors.muted,
          tabBarStyle: {
            backgroundColor: colors.card,
            borderTopColor: colors.border,
            // On web the bar reserves a bottom safe-area inset (e.g. the iPhone
            // home-indicator gap in device emulation), which shows as an empty
            // white strip. Browsers don't need it – pin a compact flush height.
            ...(Platform.OS === "web" ? { height: 58, paddingBottom: 6 } : null),
          },
          tabBarLabelStyle: { fontSize: 11, fontWeight: "600" },
          tabBarItemStyle: { paddingHorizontal: 2 },
          ...screen,
        }}
      >
        {/* Home IS the marketplace now (FermachiAI + the listings), so it uses
            the stock header like every other tab. */}
        <Tabs.Screen
          name="index"
          options={{
            title: t("tabs.home"),
            // WhatsApp sits here, on the screen people land on, instead of
            // floating over every screen next to the tab bar's "+".
            headerRight: () => (
              <View style={{ flexDirection: "row", alignItems: "center" }}>
                <WhatsAppHeaderButton />
                <MessagesButton />
                <NotificationBell />
              </View>
            ),
            tabBarIcon: ({ color, size }) => <Ionicons name="home-outline" size={size} color={color} />,
          }}
        />
        <Tabs.Screen
          name="listings"
          options={{
            title: t("tabs.listings"),
            tabBarIcon: ({ color, size }) => <Ionicons name="pricetags-outline" size={size} color={color} />,
          }}
        />
        {/* The center "+" is not a screen: it opens the services sheet. */}
        <Tabs.Screen
          name="create"
          options={{
            title: "",
            tabBarButton: () => <CreateButton open={sheetOpen} onPress={() => setSheetOpen((v) => !v)} />,
          }}
        />
        <Tabs.Screen
          name="bookings"
          options={{
            title: t("tabs.orders"),
            tabBarIcon: ({ color, size }) => <Ionicons name="receipt-outline" size={size} color={color} />,
          }}
        />
        <Tabs.Screen
          name="profile"
          options={{
            title: t("tabs.profile"),
            tabBarIcon: ({ color, size }) => <Ionicons name="person-circle-outline" size={size} color={color} />,
          }}
        />
        {/* Reachable from the services sheet / profile / home, not the bar.
            Discover keeps its route for deep links (?type=…) even though Home
            renders the same browser. */}
        <Tabs.Screen name="discover" options={{ href: null, title: t("tabs.discover") }} />
        <Tabs.Screen name="messages" options={{ href: null, title: t("tabs.messages") }} />
        <Tabs.Screen name="farms" options={{ href: null, title: t("tabs.farms") }} />
      </Tabs>
      <ServicesSheet open={sheetOpen} onClose={() => setSheetOpen(false)} />
    </View>
  );
}
