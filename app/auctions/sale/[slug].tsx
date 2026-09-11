import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { Stack, useLocalSearchParams, useRouter } from "expo-router";
import { FlatList, RefreshControl, Text, View } from "react-native";
import { AuctionCard } from "@/components/AuctionCard";
import { Countdown } from "@/components/Countdown";
import { Body, Card, EmptyState, ErrorView, InfiniteFooter, LoadingView, Muted, SectionHeader } from "@/components/ui";
import { fmtDateTime } from "@/lib/format";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { AuctionEventApi } from "@/lib/services";
import { useInfiniteList } from "@/lib/useInfiniteList";
import { colors, font, spacing } from "@/theme";

/**
 * One sale: the catalogue a buyer plans around. The countdown leads, because
 * "when is the auction" is the question every visitor arrives with, and the
 * lots underneath already take bids.
 */
export default function SaleScreen() {
  const { slug } = useLocalSearchParams<{ slug: string }>();
  const router = useRouter();
  const t = useT();

  const sale = useQuery({
    queryKey: qk.auctionEvent(String(slug)),
    queryFn: () => AuctionEventApi.get(String(slug)),
    enabled: !!slug,
    refetchInterval: 60_000,
  });

  const { query: lots, items, loadMore } = useInfiniteList(
    [...qk.auctionEventLots(String(slug), {}), "feed"],
    (page) => AuctionEventApi.lots(String(slug), page),
    { enabled: !!slug },
  );

  if (sale.isLoading) return <LoadingView />;
  if (sale.isError || !sale.data) {
    return (
      <ErrorView
        message={(sale.error as Error)?.message ?? t("common.notFound")}
        onRetry={() => sale.refetch()}
      />
    );
  }

  const e = sale.data;
  const open = e.status === "scheduled" || e.status === "live";
  const counting = e.status === "scheduled" ? e.starts_at : e.ends_at;

  const header = (
    <View style={{ gap: spacing.md, paddingBottom: spacing.sm }}>
      {/* The countdown is the point of the screen. */}
      <Card style={{ gap: spacing.sm }}>
        <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
          <Ionicons name="hammer" size={18} color={colors.primary} />
          <Text style={{ flex: 1, fontSize: font.base, fontWeight: "800", color: colors.foreground }}>
            {open ? (e.status === "live" ? t("auction.saleOpen") : t("auction.upcomingSale")) : t("auction.saleClosed")}
          </Text>
        </View>
        {open ? (
          <>
            <Muted>{e.status === "scheduled" ? t("auction.saleStartsIn") : t("auction.saleEndsIn")}</Muted>
            <Countdown
              to={counting}
              serverNow={e.server_time}
              style={{ fontSize: 28, fontWeight: "800", color: colors.foreground }}
            />
          </>
        ) : null}
        <Muted>{fmtDateTime(counting)}</Muted>
        {e.location ? <Muted>{e.location}</Muted> : null}
        {e.lot_count != null ? (
          <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.primary }}>
            {t("auction.saleLots", { n: e.lot_count })}
          </Text>
        ) : null}
      </Card>

      {e.description ? (
        <Card style={{ gap: spacing.sm }}>
          <Body style={{ color: colors.muted }}>{e.description}</Body>
          {e.inspection_note ? (
            <>
              <SectionHeader>{t("auction.saleInspection")}</SectionHeader>
              <Body style={{ color: colors.muted }}>{e.inspection_note}</Body>
            </>
          ) : null}
          <Muted>{t("auction.closesInOrder")}</Muted>
        </Card>
      ) : null}

      <SectionHeader>{t("auction.saleCatalogue")}</SectionHeader>
    </View>
  );

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <Stack.Screen options={{ title: e.title }} />
      <FlatList
        data={lots.isLoading || lots.isError ? [] : items}
        keyExtractor={(a) => String(a.id)}
        numColumns={2}
        columnWrapperStyle={{ gap: spacing.md }}
        contentContainerStyle={{ padding: spacing.lg, gap: spacing.md, flexGrow: 1 }}
        ListHeaderComponent={header}
        refreshControl={
          <RefreshControl
            refreshing={lots.isRefetching}
            onRefresh={() => {
              void sale.refetch();
              void lots.refetch();
            }}
          />
        }
        onEndReached={loadMore}
        onEndReachedThreshold={0.4}
        ListFooterComponent={<InfiniteFooter loading={lots.isFetchingNextPage} />}
        renderItem={({ item }) => (
          <AuctionCard auction={item} onPress={() => router.push(`/auction/${item.id}`)} />
        )}
        ListEmptyComponent={
          lots.isLoading ? (
            <LoadingView />
          ) : (
            <View style={{ height: 240 }}>
              <EmptyState icon="hammer-outline" title={t("auction.nothingFound")} />
            </View>
          )
        }
      />
    </View>
  );
}
