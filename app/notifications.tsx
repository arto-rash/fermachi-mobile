import { Ionicons } from "@expo/vector-icons";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Stack } from "expo-router";
import { FlatList, Pressable, RefreshControl, Text, View } from "react-native";
import { Divider, EmptyState, LoadingView, Muted } from "@/components/ui";
import { relative } from "@/lib/format";
import { useT, type Translator } from "@/lib/locale";
import { qk } from "@/lib/query";
import { NotificationApi } from "@/lib/services";
import type { AppNotification } from "@/lib/types";
import { colors, font, spacing } from "@/theme";

function describe(n: AppNotification, t: Translator): { title: string; body: string; icon: keyof typeof Ionicons.glyphMap } {
  const d = n.data ?? {};
  const title = (d.title as string) || (d.message as string) || prettyType(n.type);
  const body = (d.body as string) || (d.reference ? t("notifications.bookingRef", { ref: String(d.reference) }) : "");
  let icon: keyof typeof Ionicons.glyphMap = "notifications-outline";
  if (n.type.toLowerCase().includes("booking")) icon = "receipt-outline";
  else if (n.type.toLowerCase().includes("payment")) icon = "cash-outline";
  else if (n.type.toLowerCase().includes("message")) icon = "chatbubble-outline";
  return { title, body, icon };
}

function prettyType(type: string): string {
  const short = type.split("\\").pop() ?? type;
  return short.replace(/Notification$/, "").replace(/([a-z])([A-Z])/g, "$1 $2");
}

export default function NotificationsScreen() {
  const t = useT();
  const qc = useQueryClient();
  const query = useQuery({ queryKey: qk.notifications, queryFn: NotificationApi.list });

  const markAll = useMutation({
    mutationFn: () => NotificationApi.markAllRead(),
    onSuccess: () => qc.invalidateQueries({ queryKey: qk.notifications }),
  });
  const markOne = useMutation({
    mutationFn: (id: string) => NotificationApi.markRead(id),
    onSuccess: () => qc.invalidateQueries({ queryKey: qk.notifications }),
  });

  if (query.isLoading) return <LoadingView />;

  const items = query.data?.data ?? [];
  const unread = query.data?.unread_count ?? 0;

  return (
    <View style={{ flex: 1 }}>
      <Stack.Screen
        options={{
          title: t("notifications.title"),
          headerRight: () =>
            unread > 0 ? (
              <Pressable onPress={() => markAll.mutate()} hitSlop={8} style={{ marginRight: 12 }}>
                <Text style={{ color: colors.primary, fontWeight: "700", fontSize: font.sm }}>{t("notifications.markAllRead")}</Text>
              </Pressable>
            ) : null,
        }}
      />
      <FlatList
        data={items}
        keyExtractor={(n) => n.id}
        contentContainerStyle={{ paddingHorizontal: spacing.lg, flexGrow: 1 }}
        refreshControl={<RefreshControl refreshing={query.isRefetching} onRefresh={() => query.refetch()} />}
        ItemSeparatorComponent={Divider}
        renderItem={({ item }) => {
          const { title, body, icon } = describe(item, t);
          const isUnread = !item.read_at;
          return (
            <Pressable
              onPress={() => isUnread && markOne.mutate(item.id)}
              style={{ flexDirection: "row", gap: spacing.md, paddingVertical: spacing.md, alignItems: "flex-start" }}
            >
              <View style={{ width: 40, height: 40, borderRadius: 20, backgroundColor: isUnread ? colors.primarySoft : colors.graySoft, alignItems: "center", justifyContent: "center" }}>
                <Ionicons name={icon} size={20} color={isUnread ? colors.primary : colors.muted} />
              </View>
              <View style={{ flex: 1, gap: 2 }}>
                <Text style={{ fontSize: font.base, fontWeight: isUnread ? "700" : "600", color: colors.foreground }}>{title}</Text>
                {!!body && <Muted>{body}</Muted>}
                <Text style={{ fontSize: font.xs, color: colors.mutedSoft }}>{relative(item.created_at)}</Text>
              </View>
              {isUnread && <View style={{ width: 9, height: 9, borderRadius: 5, backgroundColor: colors.primary, marginTop: 6 }} />}
            </Pressable>
          );
        }}
        ListEmptyComponent={
          <View style={{ height: 420 }}>
            <EmptyState icon="notifications-outline" title={t("notifications.noNotifications")} message={t("notifications.allCaughtUp")} />
          </View>
        }
      />
    </View>
  );
}
