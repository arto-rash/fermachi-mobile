import { Text, View } from "react-native";
import { Bouncy } from "@/components/Bouncy";
import { Badge, Card } from "@/components/ui";
import { Countdown } from "@/components/Countdown";
import { LotGradeBadge } from "@/components/ConditionReport";
import { ListingPhoto } from "@/components/cards";
import { categoryName, fmtMoney } from "@/lib/format";
import { useT } from "@/lib/locale";
import type { Auction, AuctionStatus } from "@/lib/types";
import { colors, font, spacing, type StatusTone } from "@/theme";

const STATUS_KEY: Record<AuctionStatus, string> = {
  draft: "auction.statusDraft",
  scheduled: "auction.statusScheduled",
  live: "auction.statusLive",
  sold: "auction.statusSold",
  reserve_not_met: "auction.statusReserveNotMet",
  unsold: "auction.statusUnsold",
  cancelled: "auction.statusCancelled",
  unpaid: "auction.statusUnpaid",
};

const STATUS_TONE: Record<AuctionStatus, StatusTone> = {
  draft: "gray",
  scheduled: "blue",
  live: "green",
  sold: "green",
  reserve_not_met: "amber",
  unsold: "gray",
  cancelled: "red",
  unpaid: "red",
};

/** The lot's state as a badge, shared by the grid card and the detail screen. */
export function AuctionStatusBadge({ status }: { status: AuctionStatus }) {
  const t = useT();

  return <Badge label={t(STATUS_KEY[status])} tone={STATUS_TONE[status]} />;
}

/**
 * A lot in the auction grid: the photo, the price that matters (the current
 * bid, or the starting price while nobody has bid) and how long is left.
 * Rows are fixed-height so two cards in a row line up, like ListingGridCard.
 */
export function AuctionCard({ auction, onPress }: { auction: Auction; onPress: () => void }) {
  const t = useT();
  const a = auction;
  const listing = a.listing;
  const live = a.status === "live";
  const price = a.current_price ?? a.starting_price;

  return (
    <Bouncy onPress={onPress} style={{ flex: 1, maxWidth: "50%" }}>
      <Card style={{ padding: 0, overflow: "hidden", flex: 1 }}>
        <View>
          <ListingPhoto
            listing={{ type: listing?.type ?? "goods", photo_url: listing?.photo_url ?? null }}
            iconSize={30}
            style={{ width: "100%", aspectRatio: 4 / 3 }}
          />
          <View style={{ position: "absolute", top: 8, left: 8, gap: 4, alignItems: "flex-start" }}>
            <AuctionStatusBadge status={a.status} />
            {live && a.is_extended && <Badge label={t("auction.extended")} tone="amber" />}
          </View>
          <View style={{ position: "absolute", top: 8, right: 8, gap: 4, alignItems: "flex-end" }}>
            {live && a.am_leading ? <Badge label={t("auction.youLead")} tone="green" /> : null}
            {listing?.lot_grade ? <LotGradeBadge grade={listing.lot_grade} /> : null}
          </View>
        </View>

        <View style={{ padding: spacing.md, paddingTop: spacing.sm, gap: 3 }}>
          <Text
            style={{
              fontSize: 10,
              fontWeight: "700",
              letterSpacing: 0.4,
              textTransform: "uppercase",
              color: colors.primary,
              height: 14,
            }}
            numberOfLines={1}
          >
            {categoryName(listing?.category?.name, listing?.category?.slug) || t("auction.title")}
          </Text>
          <Text
            style={{ fontSize: font.sm, fontWeight: "700", color: colors.foreground, height: 34 }}
            numberOfLines={2}
          >
            {listing?.title ?? `${t("auction.lot")} #${a.id}`}
          </Text>
          <Text style={{ fontSize: font.xs, color: colors.mutedSoft, height: 15 }} numberOfLines={1}>
            {a.lot_number ? `${t("auction.lotNumber", { n: a.lot_number })} · ` : ""}
            {a.bid_count > 0 ? t("auction.bids", { n: a.bid_count }) : t("auction.noBidsYet")}
          </Text>

          <View style={{ marginTop: 2, gap: 2 }}>
            <Text style={{ fontSize: 10, color: colors.mutedSoft }}>
              {a.current_price != null ? t("auction.currentBid") : t("auction.startingPrice")}
            </Text>
            <View style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between", gap: 6 }}>
              <Text
                style={{ fontSize: font.md, fontWeight: "800", color: colors.primary, flexShrink: 0 }}
                numberOfLines={1}
              >
                {fmtMoney(price, a.currency)}
              </Text>
              {a.can_buy_now ? (
                <Text style={{ fontSize: 10, fontWeight: "700", color: colors.accent }} numberOfLines={1}>
                  {t("auction.buyNow")} {fmtMoney(a.buy_now_price, a.currency)}
                </Text>
              ) : live ? (
                <Countdown
                  to={a.ends_at}
                  serverNow={a.server_time}
                  compact
                  style={{ fontSize: font.xs, fontWeight: "700", color: colors.muted }}
                />
              ) : a.status === "scheduled" ? (
                <Countdown
                  to={a.starts_at}
                  serverNow={a.server_time}
                  compact
                  style={{ fontSize: font.xs, fontWeight: "700", color: colors.muted }}
                />
              ) : null}
            </View>
          </View>
        </View>
      </Card>
    </Bouncy>
  );
}
