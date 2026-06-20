import { useQuery } from "@tanstack/react-query";
import { useRouter } from "expo-router";
import { FlatList, Pressable, RefreshControl, Text, View } from "react-native";
import { Avatar, Card, EmptyState, ErrorView, LoadingView, Muted } from "@/components/ui";
import { fmtTime } from "@/lib/format";
import { useT } from "@/lib/locale";
import { AdminApi } from "@/lib/services";
import { colors, font, spacing } from "@/theme";

export default function AdminSupportInbox() {
  const t = useT();
  const router = useRouter();
  const q = useQuery({
    queryKey: ["admin", "support", "open"],
    queryFn: () => AdminApi.supportThreads("open"),
    refetchInterval: 20_000,
  });

  if (q.isLoading) return <LoadingView />;
  if (q.isError) return <ErrorView message={q.error instanceof Error ? q.error.message : t("common.error")} onRetry={() => q.refetch()} />;

  return (
    <FlatList
      data={q.data ?? []}
      keyExtractor={(th) => String(th.id)}
      contentContainerStyle={{ padding: spacing.lg, gap: spacing.sm, flexGrow: 1 }}
      refreshControl={<RefreshControl refreshing={q.isRefetching} onRefresh={() => q.refetch()} />}
      renderItem={({ item }) => (
        <Pressable onPress={() => router.push(`/admin/support/${item.id}`)}>
          <Card style={{ flexDirection: "row", alignItems: "center", gap: spacing.md }}>
            <Avatar name={item.user?.name ?? "?"} />
            <View style={{ flex: 1 }}>
              <Text style={{ fontWeight: "700", color: colors.foreground, fontSize: font.sm }}>{item.user?.name ?? ""}</Text>
              <Muted numberOfLines={1}>{item.latest_message?.body ?? ""}</Muted>
            </View>
            <View style={{ alignItems: "flex-end", gap: 4 }}>
              <Text style={{ fontSize: 11, color: colors.muted }}>{item.last_message_at ? fmtTime(item.last_message_at) : ""}</Text>
              {item.unread_count > 0 && (
                <View style={{ backgroundColor: colors.primary, borderRadius: 10, minWidth: 20, paddingHorizontal: 6, paddingVertical: 1 }}>
                  <Text style={{ color: "#fff", fontSize: 11, fontWeight: "700", textAlign: "center" }}>{item.unread_count}</Text>
                </View>
              )}
            </View>
          </Card>
        </Pressable>
      )}
      ListEmptyComponent={
        <View style={{ height: 400 }}>
          <EmptyState icon="chatbubbles-outline" title={t("admin.supportEmptyTitle")} message={t("admin.supportEmptyBody")} />
        </View>
      }
    />
  );
}
