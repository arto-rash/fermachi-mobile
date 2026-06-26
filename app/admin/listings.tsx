import { useRouter } from "expo-router";
import { useState } from "react";
import { FlatList, Pressable, RefreshControl, Text, View } from "react-native";
import { ListingPhoto, ModerationBadge, priceLabel } from "@/components/cards";
import { Card, EmptyState, ErrorView, InfiniteFooter, LoadingView, Muted } from "@/components/ui";
import { useT } from "@/lib/locale";
import { AdminApi } from "@/lib/services";
import { useInfiniteList } from "@/lib/useInfiniteList";
import type { ApprovalStatus } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

const FILTERS: ApprovalStatus[] = ["pending", "approved", "rejected"];
const FILTER_KEY: Record<ApprovalStatus, string> = {
  pending: "admin.filterPending",
  approved: "admin.filterApproved",
  rejected: "admin.filterRejected",
};

export default function AdminListingsScreen() {
  const t = useT();
  const router = useRouter();
  const [status, setStatus] = useState<ApprovalStatus>("pending");
  const { query: q, items, loadMore } = useInfiniteList(
    ["admin", "listings", status, "feed"],
    (page) => AdminApi.listingsPage(status, page),
  );

  return (
    <View style={{ flex: 1 }}>
      <View style={{ flexDirection: "row", gap: spacing.sm, padding: spacing.md }}>
        {FILTERS.map((f) => {
          const active = f === status;
          return (
            <Pressable
              key={f}
              onPress={() => setStatus(f)}
              style={{
                flex: 1,
                paddingVertical: spacing.sm,
                borderRadius: radius.lg,
                backgroundColor: active ? colors.primary : colors.card,
                borderWidth: 1,
                borderColor: active ? colors.primary : colors.border,
                alignItems: "center",
              }}
            >
              <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "700", fontSize: font.sm }}>
                {t(FILTER_KEY[f])}
              </Text>
            </Pressable>
          );
        })}
      </View>

      {q.isLoading ? (
        <LoadingView />
      ) : q.isError ? (
        <ErrorView message={q.error instanceof Error ? q.error.message : t("common.error")} onRetry={() => q.refetch()} />
      ) : (
        <FlatList
          data={items}
          keyExtractor={(l) => String(l.id)}
          contentContainerStyle={{ padding: spacing.lg, paddingTop: 0, gap: spacing.sm, flexGrow: 1 }}
          refreshControl={<RefreshControl refreshing={q.isRefetching} onRefresh={() => q.refetch()} />}
          onEndReached={loadMore}
          onEndReachedThreshold={0.4}
          ListFooterComponent={<InfiniteFooter loading={q.isFetchingNextPage} />}
          renderItem={({ item }) => (
            <Pressable onPress={() => router.push(`/admin/listings/${item.id}`)}>
              <Card style={{ flexDirection: "row", gap: spacing.md, alignItems: "center" }}>
                <ListingPhoto listing={item} style={{ width: 56, height: 56, borderRadius: radius.md }} iconSize={20} />
                <View style={{ flex: 1 }}>
                  <Text style={{ fontWeight: "700", color: colors.foreground }} numberOfLines={1}>
                    {item.title}
                  </Text>
                  <Muted numberOfLines={1}>
                    {item.provider?.name ?? ""} · {priceLabel(item, t)}
                  </Muted>
                </View>
                <ModerationBadge status={item.approval_status} showApproved />
              </Card>
            </Pressable>
          )}
          ListEmptyComponent={
            <View style={{ height: 360 }}>
              <EmptyState icon="checkmark-done-outline" title={t("admin.queueEmptyTitle")} message={t("admin.queueEmptyBody")} />
            </View>
          }
        />
      )}
    </View>
  );
}
