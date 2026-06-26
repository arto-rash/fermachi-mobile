import { Ionicons } from "@expo/vector-icons";
import { useRouter } from "expo-router";
import { FlatList, Pressable, RefreshControl, View } from "react-native";
import { FarmCard } from "@/components/cards";
import { Button, EmptyState, ErrorView, InfiniteFooter, LoadingView } from "@/components/ui";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { FarmApi } from "@/lib/services";
import { useInfiniteList } from "@/lib/useInfiniteList";
import { useTourTarget } from "@/lib/tour";
import { colors, spacing } from "@/theme";

export default function FarmsScreen() {
  const router = useRouter();
  const t = useT();
  const addRef = useTourTarget("farms.add");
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
      <Pressable
        ref={addRef}
        onPress={() => router.push("/farm/new")}
        style={{
          position: "absolute",
          right: spacing.lg,
          bottom: spacing.xl,
          width: 56,
          height: 56,
          borderRadius: 28,
          backgroundColor: colors.primary,
          alignItems: "center",
          justifyContent: "center",
          shadowColor: "#000",
          shadowOpacity: 0.2,
          shadowRadius: 8,
          shadowOffset: { width: 0, height: 3 },
          elevation: 4,
        }}
      >
        <Ionicons name="add" size={30} color="#fff" />
      </Pressable>
    </View>
  );
}
