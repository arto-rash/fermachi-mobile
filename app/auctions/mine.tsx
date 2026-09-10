import { useRouter } from "expo-router";
import { useState } from "react";
import { FlatList, Pressable, RefreshControl, ScrollView, Text, View } from "react-native";
import { AuctionCard } from "@/components/AuctionCard";
import { EmptyState, ErrorView, InfiniteFooter, LoadingView } from "@/components/ui";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { AuctionApi, type MyAuctionsRole } from "@/lib/services";
import { useInfiniteList } from "@/lib/useInfiniteList";
import { colors, font, radius, spacing } from "@/theme";

const ROLES: { value: MyAuctionsRole; labelKey: string }[] = [
  { value: "selling", labelKey: "auction.mineSelling" },
  { value: "bidding", labelKey: "auction.mineBidding" },
  { value: "watching", labelKey: "auction.mineWatching" },
];

/** Hərraclarım: the lots this member sells, bids on, or watches. */
export default function MyAuctionsScreen() {
  const router = useRouter();
  const t = useT();
  const [role, setRole] = useState<MyAuctionsRole>("selling");

  const { query, items, loadMore } = useInfiniteList(
    [...qk.myAuctions(role), "feed"],
    (page) => AuctionApi.mine(role, page),
  );

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <FlatList
        data={query.isLoading || query.isError ? [] : items}
        keyExtractor={(a) => String(a.id)}
        numColumns={2}
        columnWrapperStyle={{ gap: spacing.md }}
        contentContainerStyle={{ padding: spacing.lg, gap: spacing.md, flexGrow: 1 }}
        ListHeaderComponent={
          <ScrollView
            horizontal
            showsHorizontalScrollIndicator={false}
            contentContainerStyle={{ flexDirection: "row", gap: spacing.sm, paddingBottom: spacing.sm }}
          >
            {ROLES.map((r) => {
              const active = role === r.value;
              return (
                <Pressable
                  key={r.value}
                  onPress={() => setRole(r.value)}
                  style={{
                    backgroundColor: active ? colors.primary : colors.card,
                    borderWidth: 1,
                    borderColor: active ? colors.primary : colors.border,
                    borderRadius: radius.pill,
                    paddingVertical: 8,
                    paddingHorizontal: 16,
                  }}
                >
                  <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>
                    {t(r.labelKey)}
                  </Text>
                </Pressable>
              );
            })}
          </ScrollView>
        }
        refreshControl={<RefreshControl refreshing={query.isRefetching} onRefresh={() => query.refetch()} />}
        onEndReached={loadMore}
        onEndReachedThreshold={0.4}
        ListFooterComponent={<InfiniteFooter loading={query.isFetchingNextPage} />}
        renderItem={({ item }) => (
          <AuctionCard auction={item} onPress={() => router.push(`/auction/${item.id}`)} />
        )}
        ListEmptyComponent={
          query.isLoading ? (
            <LoadingView />
          ) : query.isError ? (
            <ErrorView message={(query.error as Error).message} onRetry={() => query.refetch()} />
          ) : (
            <View style={{ height: 320 }}>
              <EmptyState
                icon="hammer-outline"
                title={t("auction.mineEmpty")}
                action={
                  role === "selling" ? (
                    <Pressable onPress={() => router.push("/listings/new?mode=auction")}>
                      <Text style={{ color: colors.primary, fontWeight: "700" }}>{t("auction.sellByAuction")}</Text>
                    </Pressable>
                  ) : (
                    <Pressable onPress={() => router.push("/auctions")}>
                      <Text style={{ color: colors.primary, fontWeight: "700" }}>{t("auction.browse")}</Text>
                    </Pressable>
                  )
                }
              />
            </View>
          )
        }
      />
    </View>
  );
}
