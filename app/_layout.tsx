import { QueryClientProvider } from "@tanstack/react-query";
import { Stack, useRouter, useSegments } from "expo-router";
import { StatusBar } from "expo-status-bar";
import { useEffect } from "react";
import { Text, View } from "react-native";
import { GestureHandlerRootView } from "react-native-gesture-handler";
import { SafeAreaProvider } from "react-native-safe-area-context";
import { AmbientDelights } from "@/components/AmbientDelights";
import { LoadingDelight } from "@/components/LoadingDelight";
import { TourOverlay } from "@/components/TourOverlay";
import { WelcomeIntro } from "@/components/WelcomeIntro";
import { AuthProvider, useAuth } from "@/lib/auth";
import { LocaleProvider, useT } from "@/lib/locale";
import { startVisitTracking } from "@/lib/visits";
import { OnboardingProvider, useOnboarding } from "@/lib/onboarding";
import { queryClient } from "@/lib/query";
import { RealtimeProvider } from "@/lib/RealtimeProvider";
import { TourProvider } from "@/lib/tour";
import { colors, font } from "@/theme";

export const unstable_settings = {
  initialRouteName: "(tabs)",
};

function RootNavigator() {
  const { user, loading } = useAuth();
  const { onboarded } = useOnboarding();
  const t = useT();
  const segments = useSegments();
  const router = useRouter();

  // Anonymous visit/heartbeat beacon for the admin traffic stats.
  useEffect(() => {
    startVisitTracking();
  }, []);

  useEffect(() => {
    if (loading || onboarded === null) return;
    const onOnboarding = segments[0] === "onboarding";

    // First-time downloaders see the walkthrough before anything else.
    if (!onboarded) {
      if (!onOnboarding) router.replace("/onboarding");
      return;
    }

    // Already onboarded: fall through to the normal auth gate.
    const inAuthGroup = segments[0] === "(auth)";
    if (onOnboarding) {
      // First-time visitors land on the sign-up form (it links to sign-in for
      // returning users); already-signed-in users skip straight to the app.
      router.replace(user ? "/(tabs)" : "/(auth)/register");
    } else if (!user && !inAuthGroup) {
      router.replace("/(auth)/login");
    } else if (user && inAuthGroup) {
      router.replace("/(tabs)");
    }
  }, [user, loading, onboarded, segments, router]);

  if (loading || onboarded === null) {
    // A farm delight instead of a spinner: the wordmark sits low, the animation
    // owns the screen, and a new one starts whenever the last finishes.
    return (
      <View style={{ flex: 1, backgroundColor: colors.background, alignItems: "center", justifyContent: "center" }}>
        <LoadingDelight />
        <Text
          style={{
            position: "absolute",
            bottom: 72,
            fontSize: font.base,
            fontWeight: "700",
            color: colors.muted,
            letterSpacing: 0.5,
          }}
        >
          Fermachi
        </Text>
      </View>
    );
  }

  return (
    <View style={{ flex: 1 }}>
    <Stack
      screenOptions={{
        headerStyle: { backgroundColor: colors.background },
        headerTintColor: colors.foreground,
        headerTitleStyle: { fontWeight: "700" },
        headerShadowVisible: false,
        contentStyle: { backgroundColor: colors.background },
      }}
    >
      <Stack.Screen name="onboarding" options={{ headerShown: false }} />
      <Stack.Screen name="(auth)" options={{ headerShown: false }} />
      <Stack.Screen name="(tabs)" options={{ headerShown: false }} />
      <Stack.Screen name="listing/[id]" options={{ title: t("nav.listing") }} />
      <Stack.Screen name="booking/[id]" options={{ title: t("nav.booking") }} />
      <Stack.Screen name="book" options={{ title: t("nav.placeAnOrder"), presentation: "modal" }} />
      <Stack.Screen name="farm/new" options={{ title: t("nav.addFarm"), presentation: "modal" }} />
      <Stack.Screen name="farm/[id]" options={{ title: t("nav.editFarm"), presentation: "modal" }} />
      <Stack.Screen name="equipment/index" options={{ title: t("equipment.navTitle") }} />
      <Stack.Screen name="equipment/new" options={{ title: t("equipment.navNew"), presentation: "modal" }} />
      <Stack.Screen name="equipment/[id]" options={{ title: t("equipment.navEdit"), presentation: "modal" }} />
      <Stack.Screen name="listings/new" options={{ title: t("nav.newListing"), presentation: "modal" }} />
      <Stack.Screen name="listings/[id]" options={{ title: t("nav.listing") }} />
      <Stack.Screen name="auctions/index" options={{ title: t("auction.title") }} />
      <Stack.Screen name="weather" options={{ title: t("weather.title") }} />
      <Stack.Screen name="auctions/mine" options={{ title: t("auction.mine") }} />
      <Stack.Screen name="auctions/sale/[slug]" options={{ title: t("auction.saleTitle") }} />
      <Stack.Screen name="auction/[id]" options={{ title: t("auction.title") }} />
      <Stack.Screen name="conversation/[id]" options={{ title: t("nav.conversation") }} />
      <Stack.Screen name="ai/index" options={{ title: t("nav.ai") }} />
      <Stack.Screen name="ai/[id]" options={{ title: t("nav.aiChat") }} />
      <Stack.Screen name="notifications" options={{ title: t("nav.notifications") }} />
      <Stack.Screen name="support" options={{ title: t("support.title") }} />
      <Stack.Screen name="requests" options={{ title: t("nav.requests") }} />
      <Stack.Screen name="demo-walkthrough" options={{ headerShown: false, presentation: "modal" }} />
      <Stack.Screen name="admin" options={{ headerShown: false }} />
    </Stack>
      <TourOverlay />
      {/* First-run intro slides, replayed once right after sign-up (above all). */}
      <WelcomeIntro />
      {/* Occasional background life, low on the screen — never blocks touches. */}
      {user && <AmbientDelights />}
    </View>
  );
}

export default function RootLayout() {
  return (
    <GestureHandlerRootView style={{ flex: 1 }}>
      <SafeAreaProvider>
        <QueryClientProvider client={queryClient}>
          <LocaleProvider>
            <OnboardingProvider>
              <AuthProvider>
                <RealtimeProvider>
                  <TourProvider>
                    <StatusBar style="dark" />
                    <RootNavigator />
                  </TourProvider>
                </RealtimeProvider>
              </AuthProvider>
            </OnboardingProvider>
          </LocaleProvider>
        </QueryClientProvider>
      </SafeAreaProvider>
    </GestureHandlerRootView>
  );
}
