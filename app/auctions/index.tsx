import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { useRouter } from "expo-router";
import { useMemo, useState } from "react";
import { FlatList, Pressable, RefreshControl, ScrollView, Text, View } from "react-native";
import { AuctionCard } from "@/components/AuctionCard";
import { Bouncy } from "@/components/Bouncy";
import { Countdown } from "@/components/Countdown";
import { Card, Muted } from "@/components/ui";
import { EmptyState, ErrorView, Field, InfiniteFooter, LoadingView } from "@/components/ui";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { AuctionApi, AuctionEventApi, type AuctionSearch } from "@/lib/services";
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

  // The dated sales lead: "when is the auction" is the question every
  // visitor arrives with, and the countdown answers it first.
  const salesParams = { status: "open" as const, per_page: 5 };
  const sales = useQuery({
    queryKey: qk.auctionEvents(salesParams),
    queryFn: () => AuctionEventApi.list(salesParams),
    staleTime: 60_000,
  });

  const { query: auctions, items, loadMore } = useInfiniteList(
    [...qk.auctions(params), "feed"],
    (page) => AuctionApi.list({ ...params, page }),
    { refetchInterval: shelf === "live" ? 30_000 : undefined },
  );

  const header = (
    <View style={{ gap: spacing.md, paddingBottom: spacing.sm }}>
      {(sales.data?.data ?? []).map((sale) => (
        <Bouncy key={sale.id} onPress={() => router.push(`/auctions/sale/${sale.slug}`)}>
          <Card style={{ gap: 4 }}>
            <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
              <Ionicons name="hammer" size={16} color={colors.primary} />
              <Text
                style={{
                  flex: 1,
                  fontSize: font.xs,
                  fontWeight: "700",
                  textTransform: "uppercase",
                  letterSpacing: 0.4,
                  color: colors.primary,
                }}
              >
                {sale.status === "live" ? t("auction.saleOpen") : t("auction.upcomingSale")}
              </Text>
              <Ionicons name="chevron-forward" size={18} color={colors.mutedSoft} />
            </View>
            <Text style={{ fontSize: font.md, fontWeight: "800", color: colors.foreground }} numberOfLines={2}>
              {sale.title}
            </Text>
            {sale.location ? <Muted>{sale.location}</Muted> : null}
            <View style={{ flexDirection: "row", alignItems: "flex-end", justifyContent: "space-between", gap: spacing.sm }}>
              <View>
                <Muted style={{ fontSize: font.xs }}>
                  {sale.status === "scheduled" ? t("auction.saleStartsIn") : t("auction.saleEndsIn")}
                </Muted>
                <Countdown
                  to={sale.status === "scheduled" ? sale.starts_at : sale.ends_at}
                  serverNow={sale.server_time}
                  style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground }}
                />
              </View>
              {sale.lot_count != null ? (
                <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.primary }}>
                  {t("auction.saleLots", { n: sale.lot_count })}
                </Text>
              ) : null}
            </View>
          </Card>
        </Bouncy>
      ))}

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
