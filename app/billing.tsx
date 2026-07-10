import { Stack } from "expo-router";
import { FlatList, RefreshControl, Text, View } from "react-native";
import { StatusBadge } from "@/components/cards";
import { Card, EmptyState, ErrorView, InfiniteFooter, LoadingView } from "@/components/ui";
import { fmtDateTime, fmtMoney } from "@/lib/format";
import { useT, type Translator } from "@/lib/locale";
import { BillingApi } from "@/lib/services";
import type { Payment } from "@/lib/types";
import { useInfiniteList } from "@/lib/useInfiniteList";
import { colors, font, spacing } from "@/theme";

function chargeLabel(p: Payment, t: Translator): string {
  if (p.purpose === "listing_premium") return t("profile.chargePremium");
  if (p.purpose === "ai_subscription") return t("profile.chargeAi");
  if (p.purpose && p.purpose.includes("cancel")) return t("profile.chargeCancel");
  if (p.booking_id) return t("profile.chargeBooking");
  return t("profile.chargeOther");
}

/** Read-only charge history for the member (#6). */
export default function BillingScreen() {
  const t = useT();
  const { query: q, items, loadMore } = useInfiniteList(["billing", "feed"], (page) => BillingApi.page(page));

  if (q.isLoading) {
    return (
      <>
        <Stack.Screen options={{ title: t("profile.billing") }} />
        <LoadingView />
      </>
    );
  }
  if (q.isError) {
    return (
      <>
        <Stack.Screen options={{ title: t("profile.billing") }} />
        <ErrorView message={q.error instanceof Error ? q.error.message : t("common.error")} onRetry={() => q.refetch()} />
      </>
    );
  }

  return (
    <>
      <Stack.Screen options={{ title: t("profile.billing") }} />
      <FlatList
        data={items}
        keyExtractor={(p) => String(p.id)}
        contentContainerStyle={{ padding: spacing.lg, gap: spacing.sm, flexGrow: 1 }}
        refreshControl={<RefreshControl refreshing={q.isRefetching} onRefresh={() => q.refetch()} />}
        onEndReached={loadMore}
        onEndReachedThreshold={0.4}
        ListFooterComponent={<InfiniteFooter loading={q.isFetchingNextPage} />}
        renderItem={({ item }) => (
          <Card style={{ flexDirection: "row", alignItems: "center", gap: spacing.md }}>
            <View style={{ flex: 1, gap: 3 }}>
              <Text style={{ fontWeight: "700", color: colors.foreground, fontSize: font.sm }}>{chargeLabel(item, t)}</Text>
              <Text style={{ fontSize: font.xs, color: colors.muted }}>{fmtDateTime(item.processed_at ?? item.created_at ?? null)}</Text>
            </View>
            <View style={{ alignItems: "flex-end", gap: 4 }}>
              <Text style={{ fontWeight: "800", color: colors.foreground, fontSize: font.base }}>{fmtMoney(item.amount, item.currency)}</Text>
              <StatusBadge status={item.status} />
            </View>
          </Card>
        )}
        ListEmptyComponent={
          <View style={{ height: 360 }}>
            <EmptyState icon="card-outline" title={t("profile.billingEmpty")} message="" />
          </View>
        }
      />
    </>
  );
}
