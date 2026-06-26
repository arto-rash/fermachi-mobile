import { Ionicons } from "@expo/vector-icons";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useRouter } from "expo-router";
import { useMemo, useState } from "react";
import { Alert, FlatList, Pressable, Switch, Text, View } from "react-native";
import { Body, Button, Card, EmptyState, ErrorView, InfiniteFooter, LoadingView, Muted, SectionHeader } from "@/components/ui";
import { StatusBadge } from "@/components/cards";
import { ApiError } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { categoryName, fmtDateTime } from "@/lib/format";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { BookingApi, EquipmentApi, type OpenRequestParams, RequestApi } from "@/lib/services";
import { useInfiniteList } from "@/lib/useInfiniteList";
import type { Booking } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

const RADII = [25, 50, 100, 200];

export default function NearbyRequestsScreen() {
  const t = useT();
  const { user } = useAuth();

  const homeLat = user?.home_lat != null ? Number(user.home_lat) : null;
  const homeLng = user?.home_lng != null ? Number(user.home_lng) : null;
  const hasHome = homeLat != null && homeLng != null;

  // Default: ALL open requests (no point). "Near me" sorts/filters by home coords.
  const [nearMe, setNearMe] = useState(false);
  const [radiusKm, setRadiusKm] = useState(50);

  const params = useMemo<OpenRequestParams>(
    () =>
      nearMe && hasHome
        ? { lat: homeLat!, lng: homeLng!, radius_km: radiusKm, per_page: 30 }
        : { per_page: 30 },
    [nearMe, hasHome, homeLat, homeLng, radiusKm],
  );

  const { query, items, loadMore } = useInfiniteList(
    [...qk.openRequests(params), "feed"],
    (page) => RequestApi.openRequests({ ...params, page }),
  );

  const header = (
    <View style={{ gap: spacing.md, marginBottom: spacing.md }}>
      <View style={{ gap: 2 }}>
        <SectionHeader>{nearMe ? t("requests.nearbyRequests") : t("requests.allRequests")}</SectionHeader>
        <Muted>{nearMe ? t("requests.subtitle") : t("requests.allRequestsHint")}</Muted>
      </View>

      {/* Near me toggle – only useful when the user has home coordinates. */}
      <View style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between" }}>
        <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
          <Ionicons name="navigate-outline" size={16} color={colors.muted} />
          <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>{t("requests.nearMe")}</Text>
        </View>
        <Switch
          value={nearMe}
          onValueChange={setNearMe}
          disabled={!hasHome}
          trackColor={{ true: colors.primary, false: colors.border }}
        />
      </View>
      {nearMe && !hasHome && <Muted>{t("requests.needHomeLocation")}</Muted>}

      {nearMe && hasHome && (
        <View style={{ flexDirection: "row", gap: spacing.sm, flexWrap: "wrap" }}>
          <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.muted, alignSelf: "center" }}>{t("requests.radius")}:</Text>
          {RADII.map((r) => {
            const active = r === radiusKm;
            return (
              <Pressable
                key={r}
                onPress={() => setRadiusKm(r)}
                style={{ backgroundColor: active ? colors.primary : colors.card, borderWidth: 1, borderColor: active ? colors.primary : colors.border, borderRadius: radius.pill, paddingVertical: 6, paddingHorizontal: 12 }}
              >
                <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>{r} {t("common.km")}</Text>
              </Pressable>
            );
          })}
        </View>
      )}
    </View>
  );

  if (query.isLoading) return <LoadingView />;
  if (query.isError) return <ErrorView message={(query.error as Error).message} onRetry={() => query.refetch()} />;

  return (
    <FlatList
      data={items}
      keyExtractor={(b) => String(b.id)}
      contentContainerStyle={{ padding: spacing.lg, gap: spacing.md, flexGrow: 1 }}
      ListHeaderComponent={header}
      onRefresh={() => query.refetch()}
      refreshing={query.isRefetching}
      onEndReached={loadMore}
      onEndReachedThreshold={0.4}
      ListFooterComponent={<InfiniteFooter loading={query.isFetchingNextPage} />}
      renderItem={({ item }) => <RequestCard request={item} />}
      ListEmptyComponent={
        <View style={{ height: 360 }}>
          <EmptyState icon="megaphone-outline" title={t("requests.noRequests")} message={t("requests.noRequestsHint")} />
        </View>
      }
    />
  );
}

function RequestCard({ request }: { request: Booking }) {
  const b = request;
  const t = useT();
  const router = useRouter();
  const qc = useQueryClient();

  const claim = useMutation({
    mutationFn: () => BookingApi.claim(b.id),
    onSuccess: (booking) => {
      qc.invalidateQueries({ queryKey: ["open-requests"] });
      qc.invalidateQueries({ queryKey: ["bookings"] });
      qc.invalidateQueries({ queryKey: ["conversations"] });
      router.push(`/booking/${booking.id}`);
    },
    onError: (e) => Alert.alert(t("requests.couldNotClaim"), e instanceof ApiError ? e.message : t("common.error")),
  });

  // Only owners of matching equipment can take this job (the backend enforces
  // it too). Goods orders need no equipment; stay optimistic until it loads.
  const equipment = useQuery({ queryKey: qk.equipment, queryFn: EquipmentApi.list });
  const cat = b.category;
  const capable = useMemo(() => {
    if (!cat || cat.type === "goods" || !equipment.data) return true;
    const list = equipment.data;
    return cat.type === "service"
      ? list.some((e) => e.function_ids.includes(cat.id))
      : list.some((e) => e.category_id === cat.id);
  }, [cat, equipment.data]);

  const title = categoryName(b.category?.name, b.category?.slug) || (b.kind === "order" ? t("booking.order") : t("booking.booking"));

  return (
    <Card style={{ gap: spacing.sm }}>
      <View style={{ flexDirection: "row", justifyContent: "space-between", alignItems: "center" }}>
        <Text style={{ fontSize: font.sm, color: colors.muted, fontWeight: "600" }}>#{b.reference}</Text>
        <StatusBadge status={b.status} />
      </View>

      <Text style={{ fontSize: font.md, fontWeight: "700", color: colors.foreground }}>{title}</Text>

      <View style={{ gap: 4 }}>
        {b.distance_km != null && (
          <Text style={{ fontSize: font.sm, color: colors.muted }}>
            <Ionicons name="location-outline" size={12} color={colors.muted} /> {b.distance_km.toFixed(1)} {t("listing.kmAway")}
          </Text>
        )}
        {b.quantity != null ? (
          <Text style={{ fontSize: font.sm, color: colors.muted }}>
            <Ionicons name="cube-outline" size={12} color={colors.muted} /> {t("booking.quantity")} {b.quantity}
          </Text>
        ) : (
          <Text style={{ fontSize: font.sm, color: colors.muted }}>
            <Ionicons name="calendar-outline" size={12} color={colors.muted} /> {fmtDateTime(b.scheduled_for)}
          </Text>
        )}
        {b.estimated_hectares != null && (
          <Text style={{ fontSize: font.sm, color: colors.muted }}>
            <Ionicons name="resize-outline" size={12} color={colors.muted} /> {b.estimated_hectares} {t("common.ha")}
          </Text>
        )}
        {b.notes && <Body style={{ color: colors.muted }} numberOfLines={2}>{b.notes}</Body>}
      </View>

      {b.customer && (
        <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
          <Ionicons name="person-circle-outline" size={18} color={colors.muted} />
          <Text style={{ fontSize: font.sm, color: colors.foreground }}>{b.customer.name}</Text>
        </View>
      )}

      {capable ? (
        <Button title={t("requests.claim")} icon="hand-left-outline" full loading={claim.isPending} onPress={() => claim.mutate()} />
      ) : (
        <View style={{ gap: 6 }}>
          <Muted>{t("equipment.requiresType", { type: title })}</Muted>
          <Button
            title={t("equipment.addToClaim", { type: title })}
            icon="construct-outline"
            variant="outline"
            full
            onPress={() => router.push("/equipment/new")}
          />
        </View>
      )}
    </Card>
  );
}
