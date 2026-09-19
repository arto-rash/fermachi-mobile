import { Ionicons } from "@expo/vector-icons";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Stack, useLocalSearchParams, useRouter } from "expo-router";
import { Alert, Pressable, ScrollView, Text, View } from "react-native";
import { AuctionStatusBadge } from "@/components/AuctionCard";
import { ModerationBadge, StatusBadge, priceLabel } from "@/components/cards";
import { ImagesField } from "@/components/ImagesField";
import { Body, Button, Card, ErrorView, InfoRow, LoadingView, Muted, SectionHeader, Stars } from "@/components/ui";
import { categoryName, fmtDate, fmtDateTime, fmtMoney } from "@/lib/format";
import { attributeLabel, useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { ProviderApi } from "@/lib/services";
import type { Listing, ListingStatus } from "@/lib/types";
import { colors, font, radius, spacing, statusTone, toneStyles } from "@/theme";

const STATUSES: ListingStatus[] = ["available", "busy", "maintenance", "inactive", "out_of_stock"];

const TYPE_LABEL_KEY: Record<Listing["type"], string> = {
  rental: "listing.typeRental",
  service: "listing.typeService",
  goods: "listing.typeGoods",
};

export default function ProviderListingScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const listingId = Number(id);
  const router = useRouter();
  const t = useT();
  const qc = useQueryClient();

  const query = useQuery({
    queryKey: qk.providerListing(listingId),
    queryFn: () => ProviderApi.get(listingId),
    enabled: Number.isFinite(listingId),
  });

  const statusMutation = useMutation({
    mutationFn: (status: ListingStatus) => ProviderApi.update(listingId, { status }),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: qk.providerListing(listingId) });
      qc.invalidateQueries({ queryKey: qk.providerListings });
    },
  });

  const photoMutation = useMutation({
    mutationFn: (photo_urls: string[]) => ProviderApi.update(listingId, { photo_urls }),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: qk.providerListing(listingId) });
      qc.invalidateQueries({ queryKey: qk.providerListings });
    },
    onError: (e) => Alert.alert(t("imagePicker.uploadFailed"), e instanceof Error ? e.message : t("common.failed")),
  });

  const deleteMutation = useMutation({
    mutationFn: () => ProviderApi.remove(listingId),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: qk.providerListings });
      router.back();
    },
    onError: (e) => Alert.alert(t("myListings.couldNotDelete"), e instanceof Error ? e.message : t("common.error")),
  });

  function confirmDelete() {
    Alert.alert(t("myListings.deleteListing"), t("myListings.deleteListingConfirm"), [
      { text: t("common.cancel"), style: "cancel" },
      { text: t("common.delete"), style: "destructive", onPress: () => deleteMutation.mutate() },
    ]);
  }

  const premiumMutation = useMutation({
    mutationFn: () => ProviderApi.makePremium(listingId),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: qk.providerListing(listingId) });
      qc.invalidateQueries({ queryKey: qk.providerListings });
      // The discovery feed re-orders once a listing becomes premium.
      qc.invalidateQueries({ queryKey: ["listings"] });
      Alert.alert(t("premium.success"));
    },
    onError: (e) => Alert.alert(t("premium.failed"), e instanceof Error ? e.message : t("common.error")),
  });

  function confirmPremium() {
    Alert.alert(t("premium.confirmTitle"), t("premium.confirmBody"), [
      { text: t("common.cancel"), style: "cancel" },
      { text: t("premium.confirm"), onPress: () => premiumMutation.mutate() },
    ]);
  }

  if (query.isLoading) return <LoadingView />;
  if (query.isError || !query.data) return <ErrorView message={(query.error as Error)?.message ?? t("common.notFound")} onRetry={() => query.refetch()} />;

  const l = query.data;
  const attributeRows = Object.entries(l.attributes ?? {}).filter(([, v]) => v != null && v !== "");

  return (
    <ScrollView contentContainerStyle={{ paddingBottom: spacing.xxl }}>
      <Stack.Screen options={{ title: l.title }} />

      <View style={{ padding: spacing.lg, gap: spacing.md }}>
        <Card style={{ gap: spacing.sm }}>
          <SectionHeader>{t("newListing.photos")}</SectionHeader>
          <ImagesField value={l.photos} onChange={(urls) => photoMutation.mutate(urls)} />
        </Card>

        <View style={{ flexDirection: "row", justifyContent: "space-between", alignItems: "flex-start" }}>
          <View style={{ flex: 1 }}>
            <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.foreground }}>{l.title}</Text>
            <Muted>{categoryName(l.category?.name, l.category?.slug) || t(TYPE_LABEL_KEY[l.type])}</Muted>
            <View style={{ marginTop: 4 }}><Stars value={l.rating_avg} count={l.rating_count} /></View>
          </View>
          <View style={{ alignItems: "flex-end", gap: 6 }}>
            <StatusBadge status={l.status} />
            <ModerationBadge status={l.approval_status} />
          </View>
        </View>

        {l.approval_status === "pending" && (
          <Card style={{ flexDirection: "row", gap: spacing.sm, alignItems: "center", backgroundColor: colors.accentSoft, borderColor: colors.accentSoft }}>
            <Muted style={{ flex: 1, color: colors.foreground }}>{t("listing.pendingReviewNote")}</Muted>
          </Card>
        )}
        {l.approval_status === "rejected" && (
          <Card style={{ gap: 4, backgroundColor: "#fdecea", borderColor: "#f5c6c0" }}>
            <Text style={{ fontWeight: "800", color: colors.danger }}>{t("listing.rejectedTitle")}</Text>
            <Muted style={{ color: colors.foreground }}>{l.rejection_reason || t("listing.rejectedNoReason")}</Muted>
          </Card>
        )}

        <Card style={{ gap: spacing.sm }}>
          <SectionHeader>{t("myListings.status")}</SectionHeader>
          <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
            {STATUSES.map((s) => {
              const active = l.status === s;
              const tone = toneStyles[statusTone(s)];
              return (
                <Pressable
                  key={s}
                  disabled={statusMutation.isPending}
                  onPress={() => statusMutation.mutate(s)}
                  style={{
                    borderRadius: radius.pill,
                    paddingVertical: 8,
                    paddingHorizontal: 14,
                    backgroundColor: active ? tone.bg : colors.card,
                    borderWidth: 1.5,
                    borderColor: active ? tone.fg : colors.border,
                  }}
                >
                  <Text style={{ fontWeight: "700", fontSize: font.sm, color: active ? tone.fg : colors.muted }}>{t(`listingStatus.${s}`)}</Text>
                </Pressable>
              );
            })}
          </View>
        </Card>

        <Card style={{ gap: 2 }}>
          <SectionHeader>{t("myListings.pricing")}</SectionHeader>
          <InfoRow icon="pricetag-outline" label={t("listing.price")} value={priceLabel(l, t)} />
          {l.quantity_available != null && (
            <InfoRow icon="cube-outline" label={t("listing.available")} value={`${l.quantity_available}${l.unit ? ` ${l.unit}` : ""}`} />
          )}
          {l.location.service_radius_km != null && (
            <InfoRow icon="navigate-outline" label={t("listing.serviceRadius")} value={`${l.location.service_radius_km} ${t("common.km")}`} />
          )}
        </Card>

        {attributeRows.length > 0 && (
          <Card style={{ gap: 2 }}>
            <SectionHeader>{t("listing.specs")}</SectionHeader>
            {attributeRows.map(([k, v]) => (
              <InfoRow key={k} icon="ellipse-outline" label={attributeLabel(t, k)} value={String(v)} />
            ))}
          </Card>
        )}

        {l.description && (
          <Card style={{ gap: spacing.sm }}>
            <SectionHeader>{t("listing.about")}</SectionHeader>
            <Body style={{ color: colors.muted }}>{l.description}</Body>
          </Card>
        )}

        {/* A lot's price is decided by bidding and promoting it while it runs
            makes no sense, so the auction card takes the premium slot. */}
        {l.sale_mode === "auction" && l.auction ? (
          <Card style={{ gap: spacing.sm }}>
            <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
              <Ionicons name="hammer" size={18} color={colors.primary} />
              <Text style={{ fontSize: font.md, fontWeight: "800", color: colors.foreground, flex: 1 }}>
                {t("auction.title")}
              </Text>
              <AuctionStatusBadge status={l.auction.status} />
            </View>
            <InfoRow
              icon="cash-outline"
              label={l.auction.current_price != null ? t("auction.currentBid") : t("auction.startingPrice")}
              value={fmtMoney(l.auction.current_price ?? l.auction.starting_price, l.currency)}
            />
            <InfoRow
              icon="people-outline"
              label={t("auction.history")}
              value={t("auction.bids", { n: l.auction.bid_count })}
            />
            {l.auction.ends_at && (
              <InfoRow icon="time-outline" label={t("auction.endsIn")} value={fmtDateTime(l.auction.ends_at)} />
            )}
            <Button
              title={t("auction.browse")}
              icon="hammer"
              variant="outline"
              full
              onPress={() => router.push(`/auction/${l.auction!.id}`)}
            />
          </Card>
        ) : (
        <Card style={{ gap: spacing.sm, backgroundColor: colors.accentSoft, borderColor: "#f0dcae" }}>
          <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
            <Ionicons name="star" size={18} color={colors.accent} />
            <Text style={{ fontSize: font.md, fontWeight: "800", color: colors.foreground, flex: 1 }}>
              {l.is_premium ? t("premium.badge") : t("premium.make")}
            </Text>
            <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.accent }}>{t("premium.priceMonthly")}</Text>
          </View>
          <Muted style={{ color: colors.foreground }}>
            {l.is_premium && l.premium_until
              ? t("premium.activeUntil", { date: fmtDate(l.premium_until) })
              : t("premium.subtitle")}
          </Muted>
          <Button
            title={l.is_premium ? t("premium.extend") : t("premium.make")}
            icon="star"
            variant="primary"
            full
            loading={premiumMutation.isPending}
            onPress={confirmPremium}
          />
        </Card>
        )}

        <Button title={t("myListings.editListing")} icon="create-outline" variant="outline" full onPress={() => router.push({ pathname: "/listings/new", params: { id: String(l.id) } })} />
        <Button title={t("myListings.deleteListing")} icon="trash-outline" variant="danger" full loading={deleteMutation.isPending} onPress={confirmDelete} />
      </View>
    </ScrollView>
  );
}
