import { Ionicons } from "@expo/vector-icons";
import { useRouter } from "expo-router";
import { FlatList, Pressable, RefreshControl, Text, View } from "react-native";
import { Badge, Button, Card, EmptyState, ErrorView, Fab, InfiniteFooter, LoadingView, Muted } from "@/components/ui";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { EquipmentApi } from "@/lib/services";
import { useInfiniteList } from "@/lib/useInfiniteList";
import type { Equipment } from "@/lib/types";
import { colors, font, spacing } from "@/theme";

export default function EquipmentListScreen() {
  const router = useRouter();
  const t = useT();
  const { query, items, loadMore } = useInfiniteList([...qk.equipment, "feed"], (page) => EquipmentApi.page(page));

  if (query.isLoading) return <LoadingView />;
  if (query.isError) return <ErrorView message={(query.error as Error).message} onRetry={() => query.refetch()} />;

  return (
    <View style={{ flex: 1 }}>
      <FlatList
        data={items}
        keyExtractor={(e) => String(e.id)}
        contentContainerStyle={{ padding: spacing.lg, gap: spacing.md, flexGrow: 1 }}
        refreshControl={<RefreshControl refreshing={query.isRefetching} onRefresh={() => query.refetch()} />}
        onEndReached={loadMore}
        onEndReachedThreshold={0.4}
        ListHeaderComponent={<Muted style={{ marginBottom: spacing.xs }}>{t("equipment.subtitle")}</Muted>}
        ListFooterComponent={<InfiniteFooter loading={query.isFetchingNextPage} />}
        renderItem={({ item }) => <EquipmentCard item={item} onPress={() => router.push(`/equipment/${item.id}`)} />}
        ListEmptyComponent={
          <View style={{ height: 420 }}>
            <EmptyState
              icon="construct-outline"
              title={t("equipment.empty")}
              message={t("equipment.emptyHint")}
              action={<Button title={t("equipment.addFirst")} icon="add" onPress={() => router.push("/equipment/new")} />}
            />
          </View>
        }
      />
      <Fab onPress={() => router.push("/equipment/new")} accessibilityLabel={t("equipment.addFirst")} />
    </View>
  );
}

function EquipmentCard({ item, onPress }: { item: Equipment; onPress: () => void }) {
  const t = useT();
  return (
    <Pressable onPress={onPress}>
      <Card style={{ gap: spacing.sm }}>
        <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
          <Ionicons name="construct-outline" size={18} color={colors.primary} />
          <Text style={{ fontSize: font.md, fontWeight: "700", color: colors.foreground, flex: 1 }} numberOfLines={1}>
            {item.name}
          </Text>
          <Ionicons name="chevron-forward" size={18} color={colors.mutedSoft} />
        </View>
        <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm, alignItems: "center" }}>
          <Badge label={item.type_name} tone="green" />
          {item.functions.length > 0 && (
            <Muted>{t("equipment.functionsCount", { count: item.functions.length })}</Muted>
          )}
        </View>
        {item.serial_number && <Muted>#{item.serial_number}</Muted>}
        <View style={{ flexDirection: "row", alignItems: "center", gap: 4 }}>
          <Ionicons name="navigate-circle-outline" size={13} color={colors.muted} />
          <Muted>
            {t("equipment.trackingLabel")}: {t("equipment.trackingComingSoon")}
          </Muted>
        </View>
      </Card>
    </Pressable>
  );
}
