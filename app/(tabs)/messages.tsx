import { useQuery } from "@tanstack/react-query";
import { useRouter } from "expo-router";
import { FlatList, RefreshControl, View } from "react-native";
import { ConversationRow } from "@/components/cards";
import { Divider, EmptyState, ErrorView, LoadingView } from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { MessagingApi } from "@/lib/services";
import { useTourTarget } from "@/lib/tour";
import { spacing } from "@/theme";

export default function MessagesScreen() {
  const router = useRouter();
  const t = useT();
  const { user } = useAuth();
  const listRef = useTourTarget("messages.list");
  const query = useQuery({
    queryKey: qk.conversations,
    queryFn: MessagingApi.conversations,
    refetchInterval: 30_000,
  });

  if (query.isLoading) return <LoadingView />;
  if (query.isError) return <ErrorView message={(query.error as Error).message} onRetry={() => query.refetch()} />;

  return (
    <View ref={listRef} style={{ flex: 1 }}>
    <FlatList
      data={query.data ?? []}
      keyExtractor={(c) => String(c.id)}
      contentContainerStyle={{ paddingHorizontal: spacing.lg, flexGrow: 1 }}
      refreshControl={<RefreshControl refreshing={query.isRefetching} onRefresh={() => query.refetch()} />}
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
