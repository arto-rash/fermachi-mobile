import { useRouter } from "expo-router";
import { FlatList, RefreshControl, View } from "react-native";
import { ConversationRow } from "@/components/cards";
import { Divider, EmptyState, ErrorView, InfiniteFooter, LoadingView } from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { MessagingApi } from "@/lib/services";
import { useInfiniteList } from "@/lib/useInfiniteList";
import { useTourTarget } from "@/lib/tour";
import { spacing } from "@/theme";

export default function MessagesScreen() {
  const router = useRouter();
  const t = useT();
  const { user } = useAuth();
  const listRef = useTourTarget("messages.list");
  const { query, items, loadMore } = useInfiniteList(
    [...qk.conversations, "feed"],
    (page) => MessagingApi.conversationsPage(page),
    { refetchInterval: 30_000 },
  );

  if (query.isLoading) return <LoadingView />;
  if (query.isError) return <ErrorView message={(query.error as Error).message} onRetry={() => query.refetch()} />;

  return (
    <View ref={listRef} style={{ flex: 1 }}>
    <FlatList
      data={items}
      keyExtractor={(c) => String(c.id)}
      contentContainerStyle={{ paddingHorizontal: spacing.lg, flexGrow: 1 }}
      refreshControl={<RefreshControl refreshing={query.isRefetching} onRefresh={() => query.refetch()} />}
      onEndReached={loadMore}
      onEndReachedThreshold={0.4}
      ListFooterComponent={<InfiniteFooter loading={query.isFetchingNextPage} />}
      ItemSeparatorComponent={Divider}
      renderItem={({ item }) => (
        <ConversationRow conversation={item} meId={user?.id} onPress={() => router.push(`/conversation/${item.id}`)} />
      )}
      ListEmptyComponent={
        <View style={{ height: 420 }}>
          <EmptyState
            icon="chatbubbles-outline"
            title={t("messages.noConversations")}
            message={t("messages.chatsOpenUp")}
          />
        </View>
      }
    />
    </View>
  );
}
