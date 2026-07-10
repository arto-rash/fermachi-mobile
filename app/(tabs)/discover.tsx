import { useQuery } from "@tanstack/react-query";
import { useLocalSearchParams, useRouter } from "expo-router";
import { useEffect, useMemo, useState } from "react";
import { FlatList, Pressable, RefreshControl, ScrollView, Text, View } from "react-native";
import { ListingGridCard } from "@/components/cards";
import { EmptyState, ErrorView, Field, InfiniteFooter, LoadingView } from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { categoryName } from "@/lib/format";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { CatalogApi, DiscoveryApi } from "@/lib/services";
import { useInfiniteList } from "@/lib/useInfiniteList";
import { useTourTarget } from "@/lib/tour";
import type { Category, ListingType } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

const TYPES: { value: ListingType | null; labelKey: string }[] = [
  { value: null, labelKey: "common.all" },
  { value: "rental", labelKey: "discover.equipment" },
  { value: "service", labelKey: "discover.services" },
  { value: "goods", labelKey: "discover.supplies" },
];

export default function DiscoverScreen() {
  const router = useRouter();
  const t = useT();
  const { user } = useAuth();
  const searchRef = useTourTarget("discover.search");
  const [type, setType] = useState<ListingType | null>(null);
  const [categoryId, setCategoryId] = useState<number | null>(null);
  const [query, setQuery] = useState("");

  // Home's service cards deep-link here with a preset type (e.g. "Rent
  // machinery" → ?type=rental), so the farmer lands on an already-filtered
  // marketplace instead of a wall of filters.
  const params0 = useLocalSearchParams<{ type?: string }>();
  useEffect(() => {
    const preset = params0.type;
    if (preset === "rental" || preset === "service" || preset === "goods") {
      setType(preset);
      setCategoryId(null);
    }
  }, [params0.type]);

  const categories = useQuery({
    queryKey: qk.categories(type ?? undefined),
    queryFn: () => CatalogApi.categories(type ?? undefined),
  });

  const homeLat = user?.home_lat != null ? Number(user.home_lat) : undefined;
  const homeLng = user?.home_lng != null ? Number(user.home_lng) : undefined;
  const hasHome = homeLat != null && homeLng != null;
  // "Yaxınlıqda" is ON by default (50 km around home). The API keeps listings
  // without coordinates (goods) in a radius query, so nearby no longer hides the
  // goods catalogue — it just floats the located items closest to you first.
  const [nearMe, setNearMe] = useState(true);
  const params = useMemo(
    () => ({
      type: type ?? undefined,
      category_id: categoryId ?? undefined,
      q: query.trim() || undefined,
      lat: nearMe && hasHome ? homeLat : undefined,
      lng: nearMe && hasHome ? homeLng : undefined,
      radius_km: nearMe && hasHome ? 50 : undefined,
      per_page: 50,
    }),
    [type, categoryId, query, nearMe, hasHome, homeLat, homeLng],
  );

  const { query: listings, items, loadMore } = useInfiniteList(
    [...qk.listings(params), "feed"],
    (page) => DiscoveryApi.search({ ...params, page }),
  );

  return (
    <View style={{ flex: 1 }}>
      <View style={{ padding: spacing.lg, paddingBottom: spacing.sm, gap: spacing.md }}>
        <View ref={searchRef}>
          <Field
            placeholder={t("discover.searchPlaceholder")}
            value={query}
            onChangeText={setQuery}
            autoCapitalize="none"
          />
        </View>
        <ScrollView
          horizontal
          showsHorizontalScrollIndicator={false}
          style={{ flexGrow: 0, flexShrink: 0 }}
          contentContainerStyle={{ gap: spacing.sm, alignItems: "center" }}
        >
          {TYPES.map((ty) => (
            <Chip
              key={ty.labelKey}
              label={t(ty.labelKey)}
              active={type === ty.value}
              onPress={() => {
                setType(ty.value);
                setCategoryId(null);
              }}
            />
          ))}
          {hasHome && (
            <Chip
              label={`📍 ${t("requests.nearMe")}`}
              active={nearMe}
              onPress={() => setNearMe((v) => !v)}
            />
          )}
        </ScrollView>
        {/* Category chips only appear once a type is picked — the default view
            stays clean (search + four big type chips) for first-time users. */}
        {type !== null && (
          <ScrollView
            horizontal
            showsHorizontalScrollIndicator={false}
            style={{ flexGrow: 0, flexShrink: 0 }}
            contentContainerStyle={{ gap: spacing.sm, alignItems: "center" }}
          >
            <Chip label={t("discover.allCategories")} active={categoryId === null} onPress={() => setCategoryId(null)} />
            {categories.data?.map((c: Category) => (
              <Chip key={c.id} label={categoryName(c.name, c.slug)} active={categoryId === c.id} onPress={() => setCategoryId(c.id)} />
            ))}
          </ScrollView>
        )}
      </View>

      {listings.isLoading ? (
        <LoadingView />
      ) : listings.isError ? (
        <ErrorView message={(listings.error as Error).message} onRetry={() => listings.refetch()} />
      ) : (
        <FlatList
          data={items}
          keyExtractor={(l) => String(l.id)}
          style={{ flex: 1 }}
          numColumns={2}
          columnWrapperStyle={{ gap: spacing.md }}
          contentContainerStyle={{ padding: spacing.lg, paddingTop: 0, gap: spacing.md, flexGrow: 1 }}
          refreshControl={<RefreshControl refreshing={listings.isRefetching} onRefresh={() => listings.refetch()} />}
          onEndReached={loadMore}
          onEndReachedThreshold={0.4}
          ListFooterComponent={<InfiniteFooter loading={listings.isFetchingNextPage} />}
          renderItem={({ item }) => (
            <ListingGridCard listing={item} onPress={() => router.push(`/listing/${item.id}`)} />
          )}
          ListEmptyComponent={
            <View style={{ height: 360 }}>
              <EmptyState
                icon="search-outline"
                title={t("discover.nothingFound")}
                message={t("discover.tryDifferentSearch")}
              />
            </View>
          }
        />
      )}
    </View>
  );
}

function Chip({ label, active, onPress }: { label: string; active: boolean; onPress: () => void }) {
  return (
    <Pressable
      onPress={onPress}
      style={{
        backgroundColor: active ? colors.primary : colors.card,
        borderWidth: 1,
        borderColor: active ? colors.primary : colors.border,
        borderRadius: radius.pill,
        paddingVertical: 8,
        paddingHorizontal: 16,
      }}
    >
      <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>{label}</Text>
    </Pressable>
  );
}
