import { Redirect, Stack } from "expo-router";
import { LoadingView } from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { colors } from "@/theme";

/** Admin-only stack. Non-admins are bounced back to the app. */
export default function AdminLayout() {
  const { user, loading, hasRole } = useAuth();
  const t = useT();

  if (loading) return <LoadingView />;
  if (!user || !hasRole("admin")) return <Redirect href="/(tabs)" />;

  return (
    <Stack
      screenOptions={{
        headerStyle: { backgroundColor: colors.background },
        headerTintColor: colors.foreground,
        headerTitleStyle: { fontWeight: "700" },
        headerShadowVisible: false,
        contentStyle: { backgroundColor: colors.background },
      }}
    >
      <Stack.Screen name="index" options={{ title: t("admin.title") }} />
      <Stack.Screen name="listings" options={{ title: t("admin.moderation") }} />
      <Stack.Screen name="listings/[id]" options={{ title: t("admin.moderation") }} />
      <Stack.Screen name="support" options={{ title: t("admin.support") }} />
      <Stack.Screen name="support/[id]" options={{ title: t("admin.supportThreadTitle") }} />
    </Stack>
  );
}
