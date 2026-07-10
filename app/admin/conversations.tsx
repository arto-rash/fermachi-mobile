import { useRouter } from "expo-router";
import { FlatList, Pressable, RefreshControl, Text, View } from "react-native";
import { Avatar, Card, EmptyState, ErrorView, InfiniteFooter, LoadingView, Muted } from "@/components/ui";
import { fmtTime } from "@/lib/format";
import { useT } from "@/lib/locale";
import { AdminApi } from "@/lib/services";
import { useInfiniteList } from "@/lib/useInfiniteList";
import { colors, font, spacing } from "@/theme";

/** Read-only oversight of user↔user conversations (safety/moderation, #31). */
export default function AdminConversations() {
  const t = useT();
  const router = useRouter();
  const { query: q, items, loadMore } = useInfiniteList(
    ["admin", "conversations", "feed"],
    (page) => AdminApi.conversationsPage(page),
    { refetchInterval: 30_000 },
  );

  if (q.isLoading) return <LoadingView />;
  if (q.isError) return <ErrorView message={q.error instanceof Error ? q.error.message : t("common.error")} onRetry={() => q.refetch()} />;

  return (
    <FlatList
      data={items}
      keyExtractor={(c) => String(c.id)}
      contentContainerStyle={{ padding: spacing.lg, gap: spacing.sm, flexGrow: 1 }}
      refreshControl={<RefreshControl refreshing={q.isRefetching} onRefresh={() => q.refetch()} />}
      onEndReached={loadMore}
      onEndReachedThreshold={0.4}
      ListFooterComponent={<InfiniteFooter loading={q.isFetchingNextPage} />}
      renderItem={({ item }) => {
        const parts = item.participants ?? [];
        const names = parts.map((p) => p.name).filter(Boolean).join("  ↔  ") || t("messages.conversation");
        return (
          <Pressable onPress={() => router.push(`/admin/conversation/${item.id}`)}>
            <Card style={{ flexDirection: "row", alignItems: "center", gap: spacing.md }}>
              <Avatar name={parts[0]?.name ?? "?"} uri={parts[0]?.avatar_url} />
              <View style={{ flex: 1 }}>
                <Text style={{ fontWeight: "700", color: colors.foreground, fontSize: font.sm }} numberOfLines={1}>{names}</Text>
                {item.subject ? <Muted numberOfLines={1}>{item.subject}</Muted> : null}
              </View>
              <Text style={{ fontSize: 11, color: colors.muted }}>{item.last_message_at ? fmtTime(item.last_message_at) : ""}</Text>
            </Card>
          </Pressable>
        );
      }}
      ListEmptyComponent={
        <View style={{ height: 400 }}>
          <EmptyState icon="chatbubbles-outline" title={t("admin.conversationsEmpty")} message={t("admin.conversationsSub")} />
        </View>
      }
    />
  );
}
