import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { useLocalSearchParams, useRouter } from "expo-router";
import { useEffect, useMemo, useState, type ReactNode } from "react";
import { FlatList, Modal, Pressable, RefreshControl, ScrollView, Text, View } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { CategoryPicker } from "@/components/CategoryPicker";
import { ListingGridCard } from "@/components/cards";
import { EmptyState, ErrorView, Field, InfiniteFooter, LoadingView } from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { categoryName } from "@/lib/format";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { CatalogApi, DiscoveryApi } from "@/lib/services";
import { useInfiniteList } from "@/lib/useInfiniteList";
import { useTourTarget } from "@/lib/tour";
import { categoryInSegment, machinerySaleIds, type Category, type Segment } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

const TYPES: { value: Segment | null; labelKey: string }[] = [
  { value: null, labelKey: "common.all" },
  { value: "machinery", labelKey: "discover.equipment" },
  { value: "services", labelKey: "discover.services" },
  { value: "supplies", labelKey: "discover.supplies" },
];

/**
 * The marketplace browser: search, type chips, the drill-down category filter
 * and the results grid. Lives in a component (not a screen) because two tabs
 * render it — Home puts the FermachiAI banner above the same list.
 *
 * The filters ride in the list header so the whole screen scrolls as one, and
 * loading/error/empty all land in ListEmptyComponent so the filters never
 * disappear from under the reader.
 */
export function MarketBrowser({ headerTop }: { headerTop?: ReactNode }) {
  const router = useRouter();
  const t = useT();
  const { user } = useAuth();
  const searchRef = useTourTarget("discover.search");
  const [segment, setSegment] = useState<Segment | null>(null);
  const [categoryId, setCategoryId] = useState<number | null>(null);
  const [query, setQuery] = useState("");

  // Home's service cards deep-link here with a preset type (e.g. "Rent
  // machinery" → ?type=rental), so the farmer lands on an already-filtered
  // marketplace instead of a wall of filters.
  const params0 = useLocalSearchParams<{ type?: string }>();
  useEffect(() => {
    // Links already out there say ?type=rental; they mean the Texnika shelf.
    const preset: Segment | null =
      params0.type === "rental" || params0.type === "machinery" ? "machinery"
      : params0.type === "service" || params0.type === "services" ? "services"
      : params0.type === "goods" || params0.type === "supplies" ? "supplies"
      : null;
    if (preset) {
      setSegment(preset);
      setCategoryId(null);
    }
  }, [params0.type]);

  // The whole tree, filtered on the client: a shelf spans more than one type
  // (Texnika holds rental machinery and machinery for sale), so the API's
  // per-type fetch cannot express it.
  const allCategories = useQuery({
    queryKey: qk.categories(),
    queryFn: () => CatalogApi.categories(),
  });
  const saleIds = useMemo(() => machinerySaleIds(allCategories.data ?? []), [allCategories.data]);
  const categories = useMemo(
    () => ({
      data: (allCategories.data ?? []).filter(
        (c) => segment === null || categoryInSegment(c, segment, saleIds),
      ),
    }),
    [allCategories.data, segment, saleIds],
  );

  const [catSheetOpen, setCatSheetOpen] = useState(false);

  // The selected node's root-to-leaf path, shown as the selector's breadcrumb
  // label ("Gübrə › Kaliumlu gübrələr").
  const selectedPath = useMemo(() => {
    if (categoryId == null) return [] as Category[];
    const walk = (nodes: Category[], path: Category[]): Category[] | null => {
      for (const n of nodes) {
        if (n.id === categoryId) return [...path, n];
        const hit = n.children?.length ? walk(n.children, [...path, n]) : null;
        if (hit) return hit;
      }
      return null;
    };
    return walk(categories.data ?? [], []) ?? [];
  }, [categories.data, categoryId]);

  const homeLat = user?.home_lat != null ? Number(user.home_lat) : undefined;
  const homeLng = user?.home_lng != null ? Number(user.home_lng) : undefined;
  const hasHome = homeLat != null && homeLng != null;
  // "Yaxınlıqda" is ON by default (50 km around home). The API keeps listings
  // without coordinates (goods) in a radius query, so nearby no longer hides the
  // goods catalogue — it just floats the located items closest to you first.
  const [nearMe, setNearMe] = useState(true);
  const params = useMemo(
    () => ({
      segment: segment ?? undefined,
      category_id: categoryId ?? undefined,
      q: query.trim() || undefined,
      lat: nearMe && hasHome ? homeLat : undefined,
      lng: nearMe && hasHome ? homeLng : undefined,
      radius_km: nearMe && hasHome ? 50 : undefined,
      per_page: 50,
    }),
    [segment, categoryId, query, nearMe, hasHome, homeLat, homeLng],
  );

  const { query: listings, items, loadMore } = useInfiniteList(
    [...qk.listings(params), "feed"],
    (page) => DiscoveryApi.search({ ...params, page }),
  );


  const header = (
    <View style={{ gap: spacing.md, paddingBottom: spacing.sm }}>
      {headerTop}
      <View ref={searchRef}>
        <Field
          placeholder={t("discover.searchPlaceholder")}
          value={query}
          onChangeText={setQuery}
          autoCapitalize="none"
        />
      </View>
      {/* One rail that scrolls, instead of chips wrapping onto a second line. */}
      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        keyboardShouldPersistTaps="handled"
        contentContainerStyle={{ flexDirection: "row", gap: spacing.sm, paddingRight: spacing.lg }}
      >
        {TYPES.map((ty) => (
          <Chip
            key={ty.labelKey}
            label={t(ty.labelKey)}
            active={segment === ty.value}
            onPress={() => {
              setSegment(ty.value);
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
      {/* One compact selector instead of a wall of category + subcategory
          pills: it shows the current breadcrumb and opens a drill-down sheet.
          Only once a type is picked, so the default view stays clean. */}
      {segment !== null && (
        <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
          <Pressable
            onPress={() => setCatSheetOpen(true)}
            style={{
              flex: 1,
              flexDirection: "row",
              alignItems: "center",
              gap: spacing.sm,
              backgroundColor: colors.card,
              borderWidth: 1,
              borderColor: categoryId != null ? colors.primary : colors.border,
              borderRadius: radius.pill,
              paddingVertical: 11,
              paddingHorizontal: 16,
            }}
          >
            <Ionicons name="funnel-outline" size={15} color={categoryId != null ? colors.primary : colors.muted} />
            <Text
              numberOfLines={1}
              style={{ flex: 1, fontSize: font.sm, fontWeight: "600", color: categoryId != null ? colors.primary : colors.muted }}
            >
              {selectedPath.length
                ? selectedPath.map((c) => categoryName(c.name, c.slug)).join(" › ")
                : t("discover.allCategories")}
            </Text>
            <Ionicons name="chevron-down" size={16} color={colors.muted} />
          </Pressable>
          {categoryId != null && (
            <Pressable
              onPress={() => setCategoryId(null)}
              hitSlop={8}
              style={{ width: 40, height: 40, borderRadius: 20, alignItems: "center", justifyContent: "center", backgroundColor: colors.card, borderWidth: 1, borderColor: colors.border }}
            >
              <Ionicons name="close" size={18} color={colors.muted} />
            </Pressable>
          )}
        </View>
      )}
    </View>
  );

  return (
    <View style={{ flex: 1 }}>
      <CategorySheet
        visible={catSheetOpen}
        categories={categories.data ?? []}
        selectedId={categoryId}
        onClose={() => setCatSheetOpen(false)}
        onPick={(id) => {
          setCategoryId(id);
          setCatSheetOpen(false);
        }}
      />

      <FlatList
        data={listings.isLoading || listings.isError ? [] : items}
        keyExtractor={(l) => String(l.id)}
        style={{ flex: 1 }}
        numColumns={2}
        columnWrapperStyle={{ gap: spacing.md }}
        contentContainerStyle={{ padding: spacing.lg, gap: spacing.md, flexGrow: 1 }}
        ListHeaderComponent={header}
        keyboardShouldPersistTaps="handled"
        refreshControl={<RefreshControl refreshing={listings.isRefetching} onRefresh={() => listings.refetch()} />}
        onEndReached={loadMore}
        onEndReachedThreshold={0.4}
        ListFooterComponent={<InfiniteFooter loading={listings.isFetchingNextPage} />}
        renderItem={({ item }) => (
          <ListingGridCard listing={item} onPress={() => router.push(`/listing/${item.id}`)} />
        )}
        ListEmptyComponent={
          listings.isLoading ? (
            <LoadingView />
          ) : listings.isError ? (
            <ErrorView message={(listings.error as Error).message} onRetry={() => listings.refetch()} />
          ) : (
            <View style={{ height: 360 }}>
              <EmptyState
                icon="search-outline"
                title={t("discover.nothingFound")}
                message={t("discover.tryDifferentSearch")}
              />
            </View>
          )
        }
      />
    </View>
  );
}

/**
 * Bottom-sheet category filter: the drill-down CategoryPicker (search + one
 * level per screen) plus an "all categories" reset at the top. Replaces the old
 * wall of wrapping category/subcategory pills.
 */
function CategorySheet({
  visible,
  categories,
  selectedId,
  onClose,
  onPick,
}: {
  visible: boolean;
  categories: Category[];
  selectedId: number | null;
  onClose: () => void;
  onPick: (id: number | null) => void;
}) {
  const t = useT();
  const insets = useSafeAreaInsets();
  return (
    <Modal visible={visible} transparent animationType="slide" onRequestClose={onClose}>
      <Pressable style={{ flex: 1, backgroundColor: "rgba(0,0,0,0.35)" }} onPress={onClose} />
      <View
        style={{
          backgroundColor: colors.background,
          borderTopLeftRadius: 22,
          borderTopRightRadius: 22,
          paddingHorizontal: spacing.lg,
          paddingTop: spacing.md,
          paddingBottom: insets.bottom + spacing.lg,
          maxHeight: "82%",
        }}
      >
        <View style={{ alignSelf: "center", width: 40, height: 4, borderRadius: 2, backgroundColor: colors.border, marginBottom: spacing.md }} />
        <View style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between", marginBottom: spacing.md }}>
          <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground }}>{t("newListing.category")}</Text>
          <Pressable onPress={onClose} hitSlop={8}>
            <Ionicons name="close" size={22} color={colors.muted} />
          </Pressable>
        </View>
        <ScrollView keyboardShouldPersistTaps="handled" showsVerticalScrollIndicator={false}>
          <Pressable
            onPress={() => onPick(null)}
            style={{
              flexDirection: "row",
              alignItems: "center",
              justifyContent: "space-between",
              backgroundColor: selectedId == null ? colors.primarySoft : colors.card,
              borderWidth: 1.5,
              borderColor: selectedId == null ? colors.primary : colors.border,
              borderRadius: radius.lg,
              paddingVertical: 13,
              paddingHorizontal: spacing.md,
              marginBottom: spacing.sm,
            }}
          >
            <Text style={{ fontSize: font.base, fontWeight: "700", color: selectedId == null ? colors.primary : colors.foreground }}>
              {t("discover.allCategories")}
            </Text>
            {selectedId == null && <Ionicons name="checkmark-circle" size={20} color={colors.primary} />}
          </Pressable>
          <CategoryPicker categories={categories} selectedId={selectedId} onPick={(c) => onPick(c.id)} />
        </ScrollView>
      </View>
    </Modal>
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
