import { useRouter } from "expo-router";
import { useMemo, useState } from "react";
import { FlatList, Pressable, RefreshControl, ScrollView, Text, View } from "react-native";
import { AuctionCard } from "@/components/AuctionCard";
import { EmptyState, ErrorView, Field, InfiniteFooter, LoadingView } from "@/components/ui";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { AuctionApi, type AuctionSearch } from "@/lib/services";
import { useInfiniteList } from "@/lib/useInfiniteList";
import { colors, font, radius, spacing } from "@/theme";

type Shelf = NonNullable<AuctionSearch["status"]>;
type Sort = NonNullable<AuctionSearch["sort"]>;

const SHELVES: { value: Shelf; labelKey: string }[] = [
  { value: "live", labelKey: "auction.tabLive" },
  { value: "scheduled", labelKey: "auction.tabScheduled" },
  { value: "ended", labelKey: "auction.tabEnded" },
];

const SORTS: { value: Sort; labelKey: string }[] = [
  { value: "ending_soon", labelKey: "auction.sortEnding" },
  { value: "newest", labelKey: "auction.sortNewest" },
  { value: "price_asc", labelKey: "auction.sortPriceAsc" },
  { value: "price_desc", labelKey: "auction.sortPriceDesc" },
];

/**
 * Hərrac: the lot catalogue. Same shape as the marketplace browser: filters
 * ride in the list header so the screen scrolls as one, and loading, error
 * and empty all land in ListEmptyComponent so the filters never vanish.
 * Live lots refetch on a slow timer so prices do not go stale on a screen
 * someone leaves open.
 */
export default function AuctionsScreen() {
  const router = useRouter();
  const t = useT();
  const [shelf, setShelf] = useState<Shelf>("live");
  const [sort, setSort] = useState<Sort>("ending_soon");
  const [query, setQuery] = useState("");

  const params = useMemo<AuctionSearch>(
    () => ({ status: shelf, sort, q: query.trim() || undefined, per_page: 20 }),
    [shelf, sort, query],
  );

  const { query: auctions, items, loadMore } = useInfiniteList(
    [...qk.auctions(params), "feed"],
    (page) => AuctionApi.list({ ...params, page }),
    { refetchInterval: shelf === "live" ? 30_000 : undefined },
  );

  const header = (
    <View style={{ gap: spacing.md, paddingBottom: spacing.sm }}>
      <Field
        placeholder={t("auction.searchPlaceholder")}
        value={query}
        onChangeText={setQuery}
        autoCapitalize="none"
      />
      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        keyboardShouldPersistTaps="handled"
        contentContainerStyle={{ flexDirection: "row", gap: spacing.sm, paddingRight: spacing.lg }}
      >
        {SHELVES.map((s) => (
          <Chip key={s.value} label={t(s.labelKey)} active={shelf === s.value} onPress={() => setShelf(s.value)} />
        ))}
      </ScrollView>
      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        keyboardShouldPersistTaps="handled"
        contentContainerStyle={{ flexDirection: "row", gap: spacing.sm, paddingRight: spacing.lg }}
      >
        {SORTS.map((s) => (
          <Chip key={s.value} label={t(s.labelKey)} active={sort === s.value} onPress={() => setSort(s.value)} small />
        ))}
      </ScrollView>
    </View>
  );

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <FlatList
        data={auctions.isLoading || auctions.isError ? [] : items}
        keyExtractor={(a) => String(a.id)}
        numColumns={2}
        columnWrapperStyle={{ gap: spacing.md }}
        contentContainerStyle={{ padding: spacing.lg, gap: spacing.md, flexGrow: 1 }}
        ListHeaderComponent={header}
        keyboardShouldPersistTaps="handled"
        refreshControl={
          <RefreshControl refreshing={auctions.isRefetching} onRefresh={() => auctions.refetch()} />
        }
        onEndReached={loadMore}
        onEndReachedThreshold={0.4}
        ListFooterComponent={<InfiniteFooter loading={auctions.isFetchingNextPage} />}
        renderItem={({ item }) => (
          <AuctionCard auction={item} onPress={() => router.push(`/auction/${item.id}`)} />
        )}
        ListEmptyComponent={
          auctions.isLoading ? (
            <LoadingView />
          ) : auctions.isError ? (
            <ErrorView message={(auctions.error as Error).message} onRetry={() => auctions.refetch()} />
          ) : (
            <View style={{ height: 360 }}>
              <EmptyState
                icon="hammer-outline"
                title={t("auction.nothingFound")}
                message={t("auction.tryDifferent")}
              />
            </View>
          )
        }
      />
    </View>
  );
}

function Chip({
  label,
  active,
  onPress,
  small = false,
}: {
  label: string;
  active: boolean;
  onPress: () => void;
  small?: boolean;
}) {
  return (
    <Pressable
      onPress={onPress}
      style={{
        backgroundColor: active ? colors.primary : colors.card,
        borderWidth: 1,
        borderColor: active ? colors.primary : colors.border,
        borderRadius: radius.pill,
        paddingVertical: small ? 6 : 8,
        paddingHorizontal: small ? 12 : 16,
      }}
    >
      <Text
        style={{
          color: active ? "#fff" : colors.foreground,
          fontWeight: "600",
          fontSize: small ? font.xs : font.sm,
        }}
      >
        {label}
      </Text>
    </Pressable>
  );
}
