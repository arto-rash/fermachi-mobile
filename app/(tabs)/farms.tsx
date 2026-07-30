import { Ionicons } from "@expo/vector-icons";
import { useRouter } from "expo-router";
import { FlatList, RefreshControl, View } from "react-native";
import { FarmCard } from "@/components/cards";
import { Button, EmptyState, ErrorView, Fab, InfiniteFooter, LoadingView } from "@/components/ui";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { FarmApi } from "@/lib/services";
import { useInfiniteList } from "@/lib/useInfiniteList";
import { spacing } from "@/theme";

export default function FarmsScreen() {
  const router = useRouter();
  const t = useT();
  const { query, items, loadMore } = useInfiniteList([...qk.farms, "feed"], (page) => FarmApi.page(page));

  if (query.isLoading) return <LoadingView />;
  if (query.isError) return <ErrorView message={(query.error as Error).message} onRetry={() => query.refetch()} />;

  return (
    <View style={{ flex: 1 }}>
      <FlatList
        data={items}
        keyExtractor={(f) => String(f.id)}
        contentContainerStyle={{ padding: spacing.lg, gap: spacing.md, flexGrow: 1 }}
        refreshControl={<RefreshControl refreshing={query.isRefetching} onRefresh={() => query.refetch()} />}
        onEndReached={loadMore}
        onEndReachedThreshold={0.4}
        ListFooterComponent={<InfiniteFooter loading={query.isFetchingNextPage} />}
        renderItem={({ item }) => (
          <FarmCard
            farm={item}
            onPress={() => router.push(`/farm/${item.id}`)}
            onEdit={() => router.push(`/farm/${item.id}`)}
          />
        )}
        ListEmptyComponent={
          <View style={{ height: 420 }}>
            <EmptyState
              icon="map-outline"
              title={t("farms.noFarmsYet")}
              message={t("farms.addPlots")}
              action={<Button title={t("farms.addAFarm")} icon="add" onPress={() => router.push("/farm/new")} />}
            />
          </View>
        }
      />
      <Fab onPress={() => router.push("/farm/new")} accessibilityLabel={t("farms.addAFarm")} />
    </View>
  );
}
