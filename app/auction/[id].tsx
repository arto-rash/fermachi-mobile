import { Ionicons } from "@expo/vector-icons";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Stack, useLocalSearchParams, useRouter } from "expo-router";
import { useState } from "react";
import { Alert, Pressable, ScrollView, Text, View } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { AuctionStatusBadge } from "@/components/AuctionCard";
import { BidSheet } from "@/components/BidSheet";
import { ConditionReport, LotGradeBadge, REPORTED_KEYS } from "@/components/ConditionReport";
import { SimaGate } from "@/components/SimaGate";
import { Countdown } from "@/components/Countdown";
import { ListingGallery } from "@/components/cards";
import {
  Avatar,
  Badge,
  Body,
  Button,
  Card,
  ErrorView,
  InfoRow,
  LoadingView,
  Muted,
  SectionHeader,
} from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { categoryName, categoryPathLabel, fmtDateTime, fmtMoney, relative, titleCase } from "@/lib/format";
import { attributeLabel, useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { AuctionApi } from "@/lib/services";
import { useAuctionChannel } from "@/lib/useAuctionChannel";
import { colors, font, spacing } from "@/theme";

/**
 * One lot: what is being sold, what it stands at, and the one thing this
 * viewer can do about it. Live over the lot's public channel, with a slow
 * poll behind it so a Reverb outage only costs a few seconds.
 */
export default function AuctionDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const auctionId = Number(id);
  const router = useRouter();
  const t = useT();
  const qc = useQueryClient();
  const insets = useSafeAreaInsets();
  const { user } = useAuth();
  const isAdmin = user?.roles?.includes("admin") ?? false;
  const [bidOpen, setBidOpen] = useState(false);
  const [showAllBids, setShowAllBids] = useState(false);

  useAuctionChannel(auctionId);

  const query = useQuery({
    queryKey: qk.auction(auctionId),
    queryFn: () => AuctionApi.get(auctionId),
    enabled: Number.isFinite(auctionId),
    // The socket is the fast path; this is what covers a Reverb outage.
    refetchInterval: (q) => (q.state.data?.status === "live" ? 10_000 : false),
  });
  const bidsQuery = useQuery({
    queryKey: qk.auctionBids(auctionId),
    queryFn: () => AuctionApi.bids(auctionId),
    enabled: Number.isFinite(auctionId),
  });

  const refresh = () => {
    qc.invalidateQueries({ queryKey: qk.auction(auctionId) });
    qc.invalidateQueries({ queryKey: qk.auctionBids(auctionId) });
    qc.invalidateQueries({ queryKey: ["auctions"] });
    qc.invalidateQueries({ queryKey: ["my-auctions"] });
  };

  const watchMutation = useMutation({
    mutationFn: (on: boolean) => (on ? AuctionApi.watch(auctionId) : AuctionApi.unwatch(auctionId)),
    onSuccess: (fresh) => qc.setQueryData(qk.auction(auctionId), fresh),
  });
  const buyNowMutation = useMutation({
    mutationFn: () => AuctionApi.buyNow(auctionId),
    onSuccess: () => refresh(),
    onError: (e) => Alert.alert(t("auction.couldNotBuy"), e instanceof Error ? e.message : t("common.failed")),
  });
  const sellerMutation = useMutation({
    mutationFn: (action: "cancel" | "accept" | "decline" | "relist") =>
      action === "cancel"
        ? AuctionApi.cancel(auctionId)
        : action === "accept"
          ? AuctionApi.acceptReserve(auctionId)
          : action === "decline"
            ? AuctionApi.declineReserve(auctionId)
            : AuctionApi.relist(auctionId),
    onSuccess: () => refresh(),
    onError: (e) => Alert.alert(t("common.error"), e instanceof Error ? e.message : t("common.failed")),
  });

  if (query.isLoading) return <LoadingView />;
  if (query.isError || !query.data) {
    return (
      <ErrorView
        message={(query.error as Error)?.message ?? t("common.notFound")}
        onRetry={() => query.refetch()}
      />
    );
  }

  const a = query.data;
  const listing = a.listing;
  const live = a.status === "live";
  const price = a.current_price ?? a.starting_price;
  const bids = bidsQuery.data?.data ?? [];
  const visibleBids = showAllBids ? bids : bids.slice(0, 8);
  // The machine data and the condition report have their own panel; what is
  // left over shows as plain specs.
  const attributeRows = Object.entries(listing?.attributes ?? {}).filter(
    ([k, v]) => v != null && v !== "" && !REPORTED_KEYS.includes(k),
  );

  const confirm = (message: string, action: "cancel" | "accept" | "decline" | "relist") =>
    Alert.alert(t("auction.title"), message, [
      { text: t("common.cancel"), style: "cancel" },
      { text: t("common.ok"), onPress: () => sellerMutation.mutate(action) },
    ]);

  return (
    <View style={{ flex: 1 }}>
      <Stack.Screen
        options={{
          title: listing?.title ?? t("auction.title"),
          headerRight: () =>
            !a.is_seller && (live || a.status === "scheduled") ? (
              <Pressable
                onPress={() => watchMutation.mutate(!a.is_watching)}
                hitSlop={8}
                style={{ paddingHorizontal: spacing.md }}
              >
                <Ionicons
                  name={a.is_watching ? "bookmark" : "bookmark-outline"}
                  size={22}
                  color={a.is_watching ? colors.primary : colors.muted}
                />
              </Pressable>
            ) : null,
        }}
      />

      <ScrollView contentContainerStyle={{ paddingBottom: 140 }}>
        {listing && <ListingGallery listing={listing} height={240} />}

        <View style={{ padding: spacing.lg, gap: spacing.md }}>
          <View style={{ gap: 6 }}>
            <Text
              style={{
                fontSize: 11,
                fontWeight: "700",
                letterSpacing: 0.5,
                textTransform: "uppercase",
                color: colors.primary,
              }}
              numberOfLines={2}
            >
              {categoryPathLabel(listing?.category_path) ||
                categoryName(listing?.category?.name, listing?.category?.slug) ||
                t("auction.title")}
            </Text>
            <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.foreground }}>
              {listing?.title ?? `${t("auction.lot")} #${a.id}`}
            </Text>
            {/* What the lot is: a machine, a donor for parts, or metal by
                weight. Three different buyers, so it is said first. */}
            {listing?.lot_grade ? (
              <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm, flexWrap: "wrap" }}>
                <LotGradeBadge grade={listing.lot_grade} />
                <Text style={{ fontSize: font.xs, color: colors.muted, flex: 1 }}>
                  {t(`auction.grade${listing.lot_grade === "parts" ? "Parts" : listing.lot_grade === "scrap" ? "Scrap" : "Reparable"}Hint`)}
                </Text>
              </View>
            ) : null}
          </View>

          {/* The sale this lot belongs to, and its turn in the closing order. */}
          {a.event ? (
            <Pressable onPress={() => router.push(`/auctions/sale/${a.event!.slug}`)}>
              <Card style={{ gap: 2 }}>
                <Muted>{a.lot_number ? t("auction.lotNumber", { n: a.lot_number }) : t("auction.inSale")}</Muted>
                <Text style={{ fontSize: font.base, fontWeight: "700", color: colors.foreground }}>
                  {a.event.title}
                </Text>
                {a.event.location ? <Muted>{a.event.location}</Muted> : null}
              </Card>
            </Pressable>
          ) : null}

          {/* Price, clock and where this viewer stands. */}
          <Card style={{ gap: spacing.md }}>
            <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm, flexWrap: "wrap" }}>
              <AuctionStatusBadge status={a.status} />
              {a.has_reserve && (
                <Badge
                  label={a.reserve_met ? t("auction.reserveMet") : t("auction.reserveNotMet")}
                  tone={a.reserve_met ? "green" : "amber"}
                />
              )}
              {live && a.is_extended && <Badge label={t("auction.extended")} tone="amber" />}
            </View>

            <View style={{ gap: 2 }}>
              <Muted>{a.current_price != null ? t("auction.currentBid") : t("auction.startingPrice")}</Muted>
              <Text style={{ fontSize: 30, fontWeight: "800", color: colors.primary }}>
                {fmtMoney(price, a.currency)}
              </Text>
              <Muted>
                {a.bid_count > 0
                  ? `${t("auction.bids", { n: a.bid_count })} · ${t("auction.bidders", { n: a.bidder_count })}`
                  : t("auction.noBidsYet")}
              </Muted>
            </View>

            {(live || a.status === "scheduled") && (
              <View style={{ gap: 2 }}>
                <Muted>{live ? t("auction.endsIn") : t("auction.startsIn")}</Muted>
                <Countdown
                  to={live ? a.ends_at : a.starts_at}
                  serverNow={a.server_time}
                  style={{ fontSize: font.xl, fontWeight: "800", color: colors.foreground }}
                  onZero={refresh}
                />
                <Muted>{fmtDateTime(live ? a.ends_at : a.starts_at)}</Muted>
              </View>
            )}

            {live && a.am_leading && (
              <Text style={{ color: colors.primary, fontWeight: "700" }}>{t("auction.youLead")}</Text>
            )}
            {live && !a.am_leading && a.my_max_bid != null && (
              <Text style={{ color: colors.accent, fontWeight: "700" }}>{t("auction.outbid")}</Text>
            )}
            {a.my_max_bid != null && (
              <Muted>{t("auction.yourMaxIs", { price: fmtMoney(a.my_max_bid, a.currency) })}</Muted>
            )}
            {a.reserve_price != null && (
              <Muted>
                {t("auction.reservePrice")}: {fmtMoney(a.reserve_price, a.currency)}
              </Muted>
            )}
          </Card>

          {/* Buy Now: the way past a two-month wait, while nobody has bid. */}
          {live && a.can_buy_now ? (
            <Card style={{ gap: spacing.sm, backgroundColor: colors.primarySoft, borderColor: colors.primary }}>
              <View style={{ flexDirection: "row", alignItems: "baseline", justifyContent: "space-between" }}>
                <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.primary }}>
                  {t("auction.buyNowPrice")}
                </Text>
                <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.primary }}>
                  {fmtMoney(a.buy_now_price, a.currency)}
                </Text>
              </View>
              <Muted>{t("auction.buyNowHint")}</Muted>
              {a.can_buy_now_now ? (
                <Button
                  title={t("auction.buyNow")}
                  icon="flash"
                  full
                  loading={buyNowMutation.isPending}
                  onPress={() =>
                    Alert.alert(
                      t("auction.buyNow"),
                      t("auction.buyNowConfirm", { price: fmtMoney(a.buy_now_price, a.currency) }),
                      [
                        { text: t("common.cancel"), style: "cancel" },
                        { text: t("common.ok"), onPress: () => buyNowMutation.mutate() },
                      ],
                    )
                  }
                />
              ) : null}
            </Card>
          ) : null}

          {/* Identity. A bid is a commitment, so the auction asks for SIMA. */}
          {live && !a.is_seller && !isAdmin && a.needs_sima ? <SimaGate onVerified={refresh} /> : null}

          {/* The outcome, once there is one. */}
          {a.status === "sold" && (
            <Card style={{ gap: spacing.sm }}>
              <SectionHeader>{t("auction.hammer")}</SectionHeader>
              <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.foreground }}>
                {fmtMoney(a.hammer_price, a.currency)}
              </Text>
              {a.bought_now_at ? <Badge label={t("auction.bought")} tone="green" /> : null}
              {a.i_won && <Text style={{ color: colors.primary, fontWeight: "700" }}>{t("auction.won")}</Text>}
              {a.is_seller && <Text style={{ fontWeight: "700" }}>{t("auction.soldTitle")}</Text>}
              {a.payment_due_at && (a.i_won || a.is_seller) && (
                <Muted>{t("auction.payBy", { date: fmtDateTime(a.payment_due_at) })}</Muted>
              )}
              {!a.i_won && !a.is_seller && a.my_max_bid != null && <Muted>{t("auction.lost")}</Muted>}
              {a.order && (
                <Button
                  title={t("auction.goToOrder")}
                  icon="card"
                  full
                  onPress={() => router.push(`/booking/${a.order!.id}`)}
                />
              )}
            </Card>
          )}

          {/* The seller's call when the reserve was not reached. */}
          {a.can_accept_reserve && (
            <Card style={{ gap: spacing.sm }}>
              <SectionHeader>{t("auction.sellerDecision")}</SectionHeader>
              {a.reserve_decision_due_at && (
                <Muted>{t("auction.decisionUntil", { date: fmtDateTime(a.reserve_decision_due_at) })}</Muted>
              )}
              <Button
                title={t("auction.acceptTopBid")}
                icon="checkmark"
                full
                loading={sellerMutation.isPending}
                onPress={() => confirm(t("auction.acceptConfirm"), "accept")}
              />
              <Button
                title={t("auction.declineTopBid")}
                variant="outline"
                full
                onPress={() => confirm(t("auction.declineConfirm"), "decline")}
              />
            </Card>
          )}

          {/* How many times this lot may still go up. The API sends these to
              the seller and admins only, so for anyone else they are absent. */}
          {a.runs_used != null && a.runs_allowed != null && (
            <Card style={{ gap: 4 }}>
              <Text style={{ fontSize: 13, fontWeight: "600", color: colors.foreground }}>
                {t("auction.attempts", { used: a.runs_used, allowed: a.runs_allowed })}
              </Text>
              <Text style={{ fontSize: 12, color: colors.muted }}>
                {a.runs_allowed - a.runs_used > 0
                  ? t("auction.attemptsLeft", { n: a.runs_allowed - a.runs_used })
                  : t("auction.attemptsNone")}
              </Text>
            </Card>
          )}

          {(a.can_cancel || a.can_relist) && (
            <Card style={{ gap: spacing.sm }}>
              {a.can_relist && (
                <Button
                  title={t("auction.relist")}
                  icon="refresh"
                  full
                  loading={sellerMutation.isPending}
                  onPress={() => confirm(t("auction.relistConfirm"), "relist")}
                />
              )}
              {a.can_cancel && (
                <Button
                  title={t("auction.cancel")}
                  variant="outline"
                  full
                  onPress={() => confirm(t("auction.cancelConfirm"), "cancel")}
                />
              )}
            </Card>
          )}

          {(listing?.quantity_available != null || listing?.description) && (
            <Card style={{ gap: spacing.sm }}>
              <SectionHeader>{t("listing.details")}</SectionHeader>
              {listing?.quantity_available != null && (
                <InfoRow
                  icon="cube-outline"
                  label={t("auction.lotQuantity")}
                  value={`${listing.quantity_available}${listing.unit ? ` ${listing.unit}` : ""}`}
                />
              )}
              {listing?.description ? <Body style={{ color: colors.muted }}>{listing.description}</Body> : null}
            </Card>
          )}

          <ConditionReport attributes={listing?.attributes ?? {}} />

          {attributeRows.length > 0 && (
            <Card style={{ gap: 2 }}>
              <SectionHeader>{t("listing.specs")}</SectionHeader>
              {attributeRows.map(([k, v]) => (
                <InfoRow key={k} icon="ellipse-outline" label={attributeLabel(t, k)} value={String(v)} />
              ))}
            </Card>
          )}

          {/* History, anonymised. */}
          <Card style={{ gap: spacing.sm }}>
            <SectionHeader>{t("auction.history")}</SectionHeader>
            {bids.length === 0 ? (
              <Muted>{t("auction.noHistory")}</Muted>
            ) : (
              <>
                {visibleBids.map((b) => (
                  <View
                    key={b.id}
                    style={{
                      flexDirection: "row",
                      alignItems: "center",
                      justifyContent: "space-between",
                      gap: spacing.sm,
                      paddingVertical: 6,
                    }}
                  >
                    <Text
                      style={{
                        flex: 1,
                        fontSize: font.sm,
                        color: b.is_me ? colors.primary : colors.foreground,
                        fontWeight: b.is_me ? "700" : "500",
                      }}
                      numberOfLines={1}
                    >
                      {b.is_me ? t("auction.you") : t("auction.bidderAlias", { n: b.alias_no })}
                      {b.kind === "auto" ? ` · ${t("auction.auto")}` : ""}
                    </Text>
                    <View style={{ alignItems: "flex-end" }}>
                      <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.foreground }}>
                        {fmtMoney(b.amount, a.currency)}
                      </Text>
                      <Text style={{ fontSize: 11, color: colors.mutedSoft }}>{relative(b.created_at)}</Text>
                    </View>
                  </View>
                ))}
                {bids.length > 8 && !showAllBids && (
                  <Pressable onPress={() => setShowAllBids(true)}>
                    <Text style={{ color: colors.primary, fontWeight: "700", fontSize: font.sm }}>
                      {t("auction.showAll")}
                    </Text>
                  </Pressable>
                )}
              </>
            )}
          </Card>

          {listing?.provider && (
            <Card style={{ gap: spacing.sm }}>
              <SectionHeader>{t("auction.seller")}</SectionHeader>
              <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.md }}>
                <Avatar name={listing.provider.name} uri={listing.provider.avatar_url ?? undefined} size={44} />
                <View style={{ flex: 1 }}>
                  <Text style={{ fontSize: font.base, fontWeight: "700", color: colors.foreground }}>
                    {listing.provider.name}
                  </Text>
                  {listing.provider.region && <Muted>{titleCase(listing.provider.region)}</Muted>}
                </View>
              </View>
            </Card>
          )}
        </View>
      </ScrollView>

      {/* The one action, where the thumb is. */}
      {live && (
        <View
          style={{
            position: "absolute",
            left: 0,
            right: 0,
            bottom: 0,
            padding: spacing.lg,
            paddingBottom: insets.bottom + spacing.md,
            backgroundColor: colors.card,
            borderTopWidth: 1,
            borderTopColor: colors.border,
          }}
        >
          {a.is_seller ? (
            <Text style={{ fontSize: font.sm, color: colors.muted, textAlign: "center" }}>
              {t("auction.sellerCannotBid")}
            </Text>
          ) : isAdmin ? (
            <Text style={{ fontSize: font.sm, color: colors.muted, textAlign: "center" }}>
              {t("auction.adminBrowseOnly")}
            </Text>
          ) : a.needs_sima ? (
            <Text style={{ fontSize: font.sm, color: colors.muted, textAlign: "center" }}>
              {t("auction.simaWhy")}
            </Text>
          ) : (
            <Button title={t("auction.placeBid")} icon="hammer" full onPress={() => setBidOpen(true)} />
          )}
        </View>
      )}

      <BidSheet auction={a} visible={bidOpen} onClose={() => setBidOpen(false)} />
    </View>
  );
}
