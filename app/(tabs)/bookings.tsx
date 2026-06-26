import { Ionicons } from "@expo/vector-icons";
import { useRouter } from "expo-router";
import { useEffect, useState } from "react";
import { FlatList, Pressable, RefreshControl, ScrollView, Text, View } from "react-native";
import { BookingCard } from "@/components/cards";
import { EmptyState, ErrorView, InfiniteFooter, LoadingView } from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { BookingApi } from "@/lib/services";
import { useInfiniteList } from "@/lib/useInfiniteList";
import { useTourTarget } from "@/lib/tour";
import type { BookingStatus } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

const STATUS_FILTERS: { key: string; labelKey: string; statuses: BookingStatus[] | null }[] = [
  { key: "active", labelKey: "bookings.active", statuses: ["pending", "accepted", "in_progress", "scheduled"] },
  { key: "completed", labelKey: "bookings.completed", statuses: ["completed"] },
  { key: "cancelled", labelKey: "bookings.cancelled", statuses: ["cancelled", "declined"] },
  { key: "all", labelKey: "common.all", statuses: null },
];

const SIDE_FILTERS: { key: string; labelKey: string }[] = [
  { key: "all", labelKey: "common.all" },
  { key: "buying", labelKey: "bookings.buying" },
  { key: "selling", labelKey: "bookings.selling" },
];

export default function BookingsScreen() {
  const router = useRouter();
  const t = useT();
  const { user } = useAuth();
  const requestsRef = useTourTarget("bookings.requests");
  const filtersRef = useTourTarget("bookings.filters");
  const [statusKey, setStatusKey] = useState("active");
  const [sideKey, setSideKey] = useState("all");

  const { query, items: all, loadMore } = useInfiniteList(
    [...qk.bookings({}), "feed"],
    (page) => BookingApi.list({ page }),
  );

  const statusFilter = STATUS_FILTERS.find((f) => f.key === statusKey)!;
  const items = all
    .filter((b) => statusFilter.statuses === null || statusFilter.statuses.includes(b.status))
    .filter((b) => {
      if (sideKey === "all") return true;
      const iAmProvider = b.provider?.id === user?.id;
      return sideKey === "selling" ? iAmProvider : !iAmProvider;
    });

  // Status/side filtering is client-side, so a selective filter can leave the
  // visible list too short to scroll (and thus never trigger onEndReached).
  // Keep pulling pages until the screen is filled or there are no more.
  useEffect(() => {
    if (query.hasNextPage && !query.isFetchingNextPage && items.length < 8) {
      query.fetchNextPage();
    }
  }, [items.length, query.hasNextPage, query.isFetchingNextPage]); // eslint-disable-line react-hooks/exhaustive-deps

  return (
    <View style={{ flex: 1 }}>
      {/* Open requests near you – keep the work feed one tap away, not buried on Home. */}
      <Pressable
        ref={requestsRef}
        onPress={() => router.push("/requests")}
        style={{
          flexDirection: "row",
          alignItems: "center",
          gap: spacing.sm,
          marginHorizontal: spacing.lg,
          marginTop: spacing.md,
          paddingVertical: 10,
          paddingHorizontal: spacing.md,
          backgroundColor: colors.primarySoft,
          borderRadius: radius.md,
        }}
      >
        <Ionicons name="megaphone-outline" size={18} color={colors.primary} />
        <Text style={{ flex: 1, fontWeight: "700", fontSize: font.sm, color: colors.primary }}>{t("requests.title")}</Text>
        <Ionicons name="chevron-forward" size={16} color={colors.primary} />
      </Pressable>
      {/* flexShrink: 0 – a long results list must not compress the filter rows
          (the FlatList below otherwise overlaps the half-clipped chips). */}
      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        contentContainerStyle={{ gap: spacing.sm, paddingHorizontal: spacing.lg, paddingTop: spacing.md }}
        style={{ flexGrow: 0, flexShrink: 0 }}
      >
        {SIDE_FILTERS.map((f) => (
          <Chip key={f.key} label={t(f.labelKey)} active={f.key === sideKey} onPress={() => setSideKey(f.key)} small />
        ))}
      </ScrollView>
      <View ref={filtersRef}>
        <ScrollView
          horizontal
          showsHorizontalScrollIndicator={false}
          contentContainerStyle={{ gap: spacing.sm, paddingHorizontal: spacing.lg, paddingVertical: spacing.md }}
          style={{ flexGrow: 0, flexShrink: 0 }}
        >
          {STATUS_FILTERS.map((f) => (
            <Chip key={f.key} label={t(f.labelKey)} active={f.key === statusKey} onPress={() => setStatusKey(f.key)} />
          ))}
        </ScrollView>
      </View>

      {query.isLoading ? (
        <LoadingView />
      ) : query.isError ? (
        <ErrorView message={(query.error as Error).message} onRetry={() => query.refetch()} />
      ) : (
        <FlatList
          data={items}
          keyExtractor={(b) => String(b.id)}
          style={{ flex: 1 }}
          contentContainerStyle={{ padding: spacing.lg, paddingTop: 0, gap: spacing.md, flexGrow: 1 }}
          refreshControl={<RefreshControl refreshing={query.isRefetching} onRefresh={() => query.refetch()} />}
          onEndReached={loadMore}
          onEndReachedThreshold={0.4}
          ListFooterComponent={<InfiniteFooter loading={query.isFetchingNextPage} />}
          renderItem={({ item }) => (
            <BookingCard
              booking={item}
              perspective={item.provider?.id === user?.id ? "provider" : "customer"}
              onPress={() => router.push(`/booking/${item.id}`)}
            />
          )}
          ListEmptyComponent={
            <View style={{ height: 360 }}>
              <EmptyState
                icon="receipt-outline"
                title={t("bookings.nothingHereYet")}
                message={t("bookings.ordersWillAppear")}
              />
            </View>
          }
        />
      )}
    </View>
  );
}

function Chip({ label, active, onPress, small }: { label: string; active: boolean; onPress: () => void; small?: boolean }) {
  return (
    <Pressable
      onPress={onPress}
      style={{
        backgroundColor: active ? colors.primary : colors.card,
        borderWidth: 1,
        borderColor: active ? colors.primary : colors.border,
        borderRadius: radius.pill,
        paddingVertical: small ? 6 : 7,
        paddingHorizontal: small ? 12 : 14,
      }}
    >
      <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>{label}</Text>
    </Pressable>
  );
}
