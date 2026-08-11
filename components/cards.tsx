import { Ionicons, MaterialCommunityIcons } from "@expo/vector-icons";
import { Image } from "expo-image";
import { useState } from "react";
import { Pressable, ScrollView, StyleSheet, Text, View, useWindowDimensions, type ViewStyle } from "react-native";
import { Bouncy } from "@/components/Bouncy";
import { MapPicker } from "@/components/MapPicker";
import { Avatar, Badge, Card, Stars } from "@/components/ui";
import { categoryName, fmtDateTime, fmtMoney, priceUnitLabel, relative, sectorName, statusLabel, titleCase } from "@/lib/format";
import { useT, type Translator } from "@/lib/locale";
import type { ApprovalStatus, Booking, Conversation, Farm, Listing, User } from "@/lib/types";
import { colors, font, radius, spacing, statusTone } from "@/theme";

export function StatusBadge({ status }: { status?: string | null }) {
  return <Badge label={statusLabel(status)} tone={statusTone(status)} />;
}

const MODERATION_TONE: Record<ApprovalStatus, { bg: string; fg: string }> = {
  pending: { bg: "#fef3c7", fg: "#92400e" },
  approved: { bg: "#dcfce7", fg: "#166534" },
  rejected: { bg: "#fee2e2", fg: "#991b1b" },
};

/** Moderation state of a seller's own listing (hidden on approved to reduce noise). */
export function ModerationBadge({ status, showApproved = false }: { status?: ApprovalStatus | null; showApproved?: boolean }) {
  const t = useT();
  if (!status || (status === "approved" && !showApproved)) return null;
  const c = MODERATION_TONE[status];
  return (
    <View style={{ backgroundColor: c.bg, borderRadius: radius.pill, paddingVertical: 3, paddingHorizontal: 10, alignSelf: "flex-start" }}>
      <Text style={{ color: c.fg, fontWeight: "700", fontSize: font.xs }}>{t(`listingModeration.${status}`)}</Text>
    </View>
  );
}

const TYPE_LABEL_KEY: Record<Listing["type"], string> = {
  rental: "listing.typeRental",
  service: "listing.typeService",
  goods: "listing.typeGoods",
};

/** Price + unit, e.g. "₼40/ha" or "Price on request" (pass `t` to localize). */
export function priceLabel(
  l: Pick<Listing, "price" | "price_unit" | "currency" | "unit" | "is_external">,
  t?: Translator,
): string {
  if (l.price == null) return t ? t("listing.priceOnRequest") : "Price on request";
  // Imported listings carry what the price actually buys in `unit` ("0.25 litr")
  // and have no PriceUnit; ours bill by the hour, hectare and so on.
  const suffix = l.is_external
    ? (l.unit ? `/${l.unit}` : "")
    : priceUnitLabel(l.price_unit);

  return `${fmtMoney(l.price, l.currency)}${suffix}`;
}

const TYPE_ICON: Record<Listing["type"], keyof typeof import("@expo/vector-icons").Ionicons.glyphMap> = {
  rental: "construct",
  service: "hammer",
  goods: "cube",
};

/** A tasteful per-category tint (bg + icon) for listings with no photo. */
const TYPE_TINT: Record<Listing["type"], { bg: string; fg: string }> = {
  rental: { bg: colors.greenSoft, fg: colors.green },
  service: { bg: colors.blueSoft, fg: colors.blue },
  goods: { bg: colors.amberSoft, fg: colors.amber },
};

/**
 * Listing photo, or a tasteful category-tinted placeholder when `photo_url` is
 * null. Reused by the card and the listing detail screens.
 */
export function ListingPhoto({
  listing,
  iconSize = 28,
  style,
}: {
  listing: Pick<Listing, "type" | "photo_url">;
  iconSize?: number;
  style?: import("react-native").ViewStyle;
}) {
  const tint = TYPE_TINT[listing.type];
  if (listing.photo_url) {
    return (
      // Image is absolutely filled so its intrinsic size never drives layout
      // height (on native expo-image would otherwise blow the card up to the
      // photo's natural height); the container's size comes from `style`.
      <View style={[{ backgroundColor: colors.borderSoft, overflow: "hidden" }, style]}>
        <Image source={listing.photo_url} style={StyleSheet.absoluteFill} contentFit="cover" />
      </View>
    );
  }
  return <FieldPlaceholder tint={tint} style={style} />;
}

/**
 * Stand-in for a listing with no photo — a fifth of the imported catalogue.
 * A tractor on a ploughed field, in the listing's tint, so a photoless card
 * reads as farmland instead of a grey hole in the grid.
 *
 * Plain Views and border radii, matching Delights.tsx: there is no
 * react-native-svg in this project and this ships over the air without one.
 */
function FieldPlaceholder({
  tint,
  style,
}: {
  tint: { bg: string; fg: string };
  style?: ViewStyle;
}) {
  const ink = tint.fg;

  return (
    <View style={[{ backgroundColor: tint.bg, overflow: "hidden", justifyContent: "flex-end" }, style]}>
      {/* Sun, high right. */}
      <View
        style={{
          position: "absolute", top: "14%", right: "12%",
          width: 26, height: 26, borderRadius: 13,
          backgroundColor: ink, opacity: 0.16,
        }}
      />
      {/* Two hills; the far one lighter so the tint reads as depth. */}
      <View
        style={{
          position: "absolute", left: "-18%", right: "-18%", bottom: "22%",
          height: "46%", borderTopLeftRadius: 999, borderTopRightRadius: 999,
          backgroundColor: ink, opacity: 0.12,
        }}
      />
      <View
        style={{
          position: "absolute", left: "-25%", right: "-10%", bottom: 0,
          height: "36%", borderTopLeftRadius: 999, borderTopRightRadius: 999,
          backgroundColor: ink, opacity: 0.2,
        }}
      />
      {/* Tractor, sitting on the near hill. */}
      <View style={{ position: "absolute", left: "22%", bottom: "20%", flexDirection: "row", alignItems: "flex-end" }}>
        <View style={{ alignItems: "flex-start" }}>
          {/* Exhaust stack */}
          <View style={{ width: 3, height: 9, borderRadius: 2, backgroundColor: ink, opacity: 0.55, marginLeft: 4 }} />
          {/* Cab + bonnet */}
          <View style={{ flexDirection: "row", alignItems: "flex-end" }}>
            <View style={{ width: 15, height: 12, borderRadius: 3, backgroundColor: ink, opacity: 0.6 }} />
            <View style={{ width: 13, height: 8, borderRadius: 2, backgroundColor: ink, opacity: 0.6, marginLeft: -1 }} />
          </View>
          {/* Wheels */}
          <View style={{ flexDirection: "row", alignItems: "flex-end", marginTop: -3 }}>
            <View
              style={{
                width: 16, height: 16, borderRadius: 8,
                borderWidth: 3.5, borderColor: ink, backgroundColor: tint.bg, opacity: 0.85,
              }}
            />
            <View
              style={{
                width: 10, height: 10, borderRadius: 5, marginLeft: 3,
                borderWidth: 2.5, borderColor: ink, backgroundColor: tint.bg, opacity: 0.85,
              }}
            />
          </View>
        </View>
      </View>
    </View>
  );
}

/**
 * Full-width swipeable photo gallery for a listing detail (paging + dots).
 * Falls back to a single image or the tinted placeholder.
 */
export function ListingGallery({
  listing,
  height = 220,
}: {
  listing: Pick<Listing, "type" | "photo_url" | "photos">;
  height?: number;
}) {
  const { width } = useWindowDimensions();
  const [index, setIndex] = useState(0);
  const photos = listing.photos?.length ? listing.photos : listing.photo_url ? [listing.photo_url] : [];

  if (photos.length === 0) return <ListingPhoto listing={listing} iconSize={64} style={{ height }} />;
  if (photos.length === 1) {
    return (
      <View style={{ height, backgroundColor: colors.borderSoft }}>
        <Image source={photos[0]} style={StyleSheet.absoluteFill} contentFit="cover" />
      </View>
    );
  }

  return (
    <View style={{ height, backgroundColor: colors.borderSoft }}>
      <ScrollView
        horizontal
        pagingEnabled
        showsHorizontalScrollIndicator={false}
        scrollEventThrottle={16}
        onScroll={(e) => {
          const i = Math.round(e.nativeEvent.contentOffset.x / Math.max(width, 1));
          if (i !== index) setIndex(i);
        }}
      >
        {photos.map((p, i) => (
          <Image key={`${p}-${i}`} source={p} style={{ width, height }} contentFit="cover" />
        ))}
      </ScrollView>
      <View style={{ position: "absolute", bottom: 8, left: 0, right: 0, flexDirection: "row", justifyContent: "center", gap: 6 }}>
        {photos.map((_, i) => (
          <View key={i} style={{ width: i === index ? 16 : 6, height: 6, borderRadius: 3, backgroundColor: i === index ? "#fff" : "rgba(255,255,255,0.6)" }} />
        ))}
      </View>
    </View>
  );
}

/** Small gold pill marking a paid-promoted (premium) listing. */
export function PremiumBadge({ style }: { style?: import("react-native").ViewStyle }) {
  const t = useT();
  return (
    <View
      style={[
        {
          flexDirection: "row",
          alignItems: "center",
          gap: 3,
          backgroundColor: colors.accent,
          borderRadius: radius.pill,
          paddingVertical: 3,
          paddingHorizontal: 8,
          ...shadowOnGold,
        },
        style,
      ]}
    >
      <Ionicons name="star" size={11} color="#fff" />
      <Text style={{ color: "#fff", fontWeight: "800", fontSize: font.xs }}>{t("premium.badge")}</Text>
    </View>
  );
}

/** Marks a card as an imported partner listing that links out instead of selling. */
export function SourceBadge({ style }: { style?: import("react-native").ViewStyle }) {
  const t = useT();
  return (
    <View
      style={[
        {
          flexDirection: "row",
          alignItems: "center",
          gap: 3,
          backgroundColor: "rgba(255,255,255,0.92)",
          borderRadius: radius.pill,
          paddingVertical: 3,
          paddingHorizontal: 8,
          ...shadowOnGold,
        },
        style,
      ]}
    >
      <Ionicons name="open-outline" size={11} color={colors.muted} />
      <Text style={{ color: colors.muted, fontWeight: "800", fontSize: font.xs }}>
        {t("external.badge")}
      </Text>
    </View>
  );
}

const shadowOnGold = {
  shadowColor: "#000",
  shadowOpacity: 0.18,
  shadowRadius: 4,
  shadowOffset: { width: 0, height: 1 },
  elevation: 2,
} as const;

/**
 * E-commerce style grid card: photo on top, then title, price and rating.
 * Built for a 2-up (mobile) / multi-column grid; give it a flex:1 column so two
 * sit side by side. Discovery only returns available listings, so there's no
 * status badge by default (it would say "Available" on every card) — the
 * my-listings screen opts in with `ownerBadges`, where paused/rejected states
 * are exactly what the seller came to check.
 */
export function ListingGridCard({
  listing,
  onPress,
  ownerBadges = false,
}: {
  listing: Listing;
  onPress: () => void;
  ownerBadges?: boolean;
}) {
  const l = listing;
  const t = useT();
  return (
    // maxWidth caps a lone last row item at half width — otherwise whichever
    // listing happened to be last stretched full-width, upstaging premium ones.
    <Bouncy onPress={onPress} style={{ flex: 1, maxWidth: "50%" }}>
      <Card style={{ padding: 0, overflow: "hidden", flex: 1 }}>
        <View>
          {/* 4:3 rather than square: two square photos plus four text rows made
              the card taller than the screen could show at a glance. */}
          <ListingPhoto listing={l} iconSize={30} style={{ width: "100%", aspectRatio: 4 / 3 }} />
          {l.is_premium && <PremiumBadge style={{ position: "absolute", top: 8, left: 8 }} />}
          {l.is_external && !l.is_premium && (
            <SourceBadge style={{ position: "absolute", top: 8, left: 8 }} />
          )}
          {ownerBadges && (
            <View style={{ position: "absolute", top: 8, right: 8, alignItems: "flex-end", gap: 4 }}>
              <StatusBadge status={l.status} />
              <ModerationBadge status={l.approval_status} />
            </View>
          )}
        </View>
        {/* Every row below is a fixed height, so titles, categories, sellers and
            prices sit on the same line across a grid row whether or not a given
            product has a two-line name or a seller. */}
        <View style={{ padding: spacing.md, paddingTop: spacing.sm, gap: 3 }}>
          {/* Category first, small and quiet: it orients you before you read
              the name. */}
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
            {categoryName(l.category?.name, l.category?.slug) || t(TYPE_LABEL_KEY[l.type])}
          </Text>
          <Text
            style={{ fontSize: font.sm, fontWeight: "700", color: colors.foreground, height: 34 }}
            numberOfLines={2}
          >
            {l.title}
          </Text>
          {/* Who is behind it: our member, or the partner shop. */}
          <Text style={{ fontSize: font.xs, color: colors.mutedSoft, height: 15 }} numberOfLines={1}>
            {l.provider?.name ?? l.external_store_name ?? ""}
          </Text>
          <View
            style={{
              flexDirection: "row",
              alignItems: "center",
              justifyContent: "space-between",
              gap: 6,
              marginTop: 2,
            }}
          >
            {/* The price never truncates: at two cards to a row there is only
                about 85pt here, and "40 ₼/s…" tells a buyer nothing. The meta
                beside it gives way instead, and drops the "away" wording. */}
            <Text
              style={{ fontSize: font.md, fontWeight: "800", color: colors.primary, flexShrink: 0 }}
              numberOfLines={1}
            >
              {priceLabel(l, t)}
            </Text>
            {l.rating_count > 0 ? (
              <View style={{ flexDirection: "row", alignItems: "center", gap: 2, flexShrink: 1 }}>
                <Ionicons name="star" size={11} color={colors.star} />
                <Text style={{ fontSize: font.xs, fontWeight: "700", color: colors.foreground }}>
                  {l.rating_avg.toFixed(1)}
                </Text>
              </View>
            ) : l.distance_km != null ? (
              <View style={{ flexDirection: "row", alignItems: "center", gap: 1, flexShrink: 1 }}>
                <Ionicons name="location-outline" size={10} color={colors.muted} />
                <Text style={{ fontSize: font.xs, color: colors.muted }} numberOfLines={1}>
                  {l.distance_km.toFixed(0)} km
                </Text>
              </View>
            ) : null}
          </View>
        </View>
      </Card>
    </Bouncy>
  );
}

export function ListingCard({
  listing,
  onPress,
  selected,
}: {
  listing: Listing;
  onPress: () => void;
  /** Picker mode: highlights the card with a primary ring + checkmark. */
  selected?: boolean;
}) {
  const l = listing;
  const t = useT();
  return (
    <Bouncy onPress={onPress}>
      <Card
        style={{
          padding: 0,
          overflow: "hidden",
          ...(selected != null
            ? { borderWidth: 2, borderColor: selected ? colors.primary : colors.border }
            : {}),
        }}
      >
        {/* Row stretches the photo to the full card height (set by the text
            column) so the image never leaves white space below it. */}
        <View style={{ flexDirection: "row", alignItems: "stretch", minHeight: 96 }}>
          <ListingPhoto listing={l} iconSize={28} style={{ width: 96, alignSelf: "stretch" }} />
          {l.is_premium && <PremiumBadge style={{ position: "absolute", top: 6, left: 6, zIndex: 1 }} />}
          {l.is_external && !l.is_premium && (
            <SourceBadge style={{ position: "absolute", top: 6, left: 6, zIndex: 1 }} />
          )}
          {selected && (
            <View
              style={{
                position: "absolute",
                top: 8,
                left: 8,
                width: 22,
                height: 22,
                borderRadius: 11,
                backgroundColor: colors.primary,
                alignItems: "center",
                justifyContent: "center",
                zIndex: 1,
              }}
            >
              <Ionicons name="checkmark" size={14} color="#fff" />
            </View>
          )}
          <View style={{ flex: 1, padding: spacing.md, gap: 4 }}>
            <View style={{ flexDirection: "row", justifyContent: "space-between", alignItems: "flex-start" }}>
              <Text style={{ fontSize: font.md, fontWeight: "700", color: colors.foreground, flex: 1 }} numberOfLines={1}>
                {l.title}
              </Text>
              <StatusBadge status={l.status} />
            </View>
            <Text style={{ fontSize: font.sm, color: colors.muted }} numberOfLines={1}>
              {categoryName(l.category?.name, l.category?.slug) || t(TYPE_LABEL_KEY[l.type])}
            </Text>
            <View style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between", marginTop: 2 }}>
              <Stars value={l.rating_avg} count={l.rating_count} size={12} />
              <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.primary }}>{priceLabel(l, t)}</Text>
            </View>
            {l.distance_km != null && (
              <Text style={{ fontSize: font.xs, color: colors.muted }}>
                <Ionicons name="location-outline" size={11} color={colors.muted} /> {l.distance_km.toFixed(1)} {t("listing.kmAway")}
              </Text>
            )}
          </View>
        </View>
      </Card>
    </Bouncy>
  );
}

/**
 * A booking/order card. `perspective` controls the counterparty shown:
 * a customer sees the provider; a provider/operator sees the customer.
 */
type HintTone = "act" | "wait";
interface BookingHint {
  label: string;
  icon: keyof typeof Ionicons.glyphMap;
  tone: HintTone;
}

/**
 * A plain-language "what to do next" for a booking, from the current user's
 * side, so the orders list shows at a glance whose move it is. Mirrors the
 * next-step logic in app/booking/[id].tsx (the server-enforced state machine).
 * `tone` is "act" (amber – your move) or "wait" (blue – waiting on the other).
 */
export function bookingHint(b: Booking, perspective: "customer" | "provider", t: Translator): BookingHint | null {
  const isCustomer = perspective === "customer";
  const isOrder = b.kind === "order";
  const terminal = b.status === "completed" || b.status === "cancelled" || b.status === "declined";
  const agreed = b.agreed_price != null;
  const funded = !!b.is_funded;
  const providerDone = b.provider_done_at != null;
  const customerDone = b.customer_done_at != null;
  const inEscrow = funded && !b.is_paid && !terminal;
  const canFund = isCustomer && agreed && !funded && !terminal && ["accepted", "scheduled", "in_progress"].includes(b.status);
  const canConfirmDone =
    isCustomer && funded && providerDone && !customerDone && !terminal &&
    (isOrder ? b.status === "accepted" || b.status === "scheduled" : b.status === "in_progress");

  // Completed: nudge a review while the job is fresh.
  if (b.status === "completed") {
    return b.has_my_review ? null : { label: t("booking.leaveReview"), icon: "star-outline", tone: "act" };
  }
  if (terminal) return null;

  if (isCustomer) {
    if (b.status === "pending") return { label: t("booking.nextWaitingAccept"), icon: "hourglass-outline", tone: "wait" };
    if (!agreed) return { label: t("booking.nextAgreePrice"), icon: "pricetag-outline", tone: "act" };
    if (canFund) return { label: t("booking.nextFund"), icon: "card-outline", tone: "act" };
    if (canConfirmDone) return { label: t("booking.nextConfirm"), icon: "checkmark-done-outline", tone: "act" };
    if (inEscrow) return { label: t("booking.nextWaitingWork"), icon: "sync-outline", tone: "wait" };
    return null;
  }
  // provider
  if (b.status === "pending") return { label: t("booking.nextReviewRequest"), icon: "reader-outline", tone: "act" };
  if (!agreed) return { label: t("booking.nextAgreePrice"), icon: "pricetag-outline", tone: "act" };
  if (!funded) return { label: t("booking.nextWaitingPayment"), icon: "hourglass-outline", tone: "wait" };
  if (providerDone && !customerDone) return { label: t("booking.nextWaitingCustomerConfirm"), icon: "hourglass-outline", tone: "wait" };
  return { label: t("booking.nextDoWork"), icon: "construct-outline", tone: "act" };
}

export function BookingCard({
  booking,
  perspective = "customer",
  onPress,
}: {
  booking: Booking;
  perspective?: "customer" | "provider";
  onPress: () => void;
}) {
  const b = booking;
  const t = useT();
  const counterparty: User | null | undefined = perspective === "customer" ? b.provider : b.customer;
  const price = b.final_price ?? b.quoted_price;
  const hint = bookingHint(b, perspective, t);
  const title = b.listing?.title ?? (categoryName(b.category?.name, b.category?.slug) || (b.kind === "order" ? t("booking.order") : t("booking.booking")));
  return (
    <Bouncy onPress={onPress}>
      <Card style={{ gap: spacing.sm }}>
        <View style={{ flexDirection: "row", justifyContent: "space-between", alignItems: "center" }}>
          {/* The orders list has no buy/sell filter, so each card states its side. */}
          <Text style={{ fontSize: font.sm, color: colors.muted, fontWeight: "600" }}>
            #{b.reference}
            {"  ·  "}
            <Text style={{ color: perspective === "provider" ? colors.green : colors.blue }}>
              {perspective === "provider" ? t("bookings.selling") : t("bookings.buying")}
            </Text>
          </Text>
          <StatusBadge status={b.status} />
        </View>
        <View style={{ flexDirection: "row", justifyContent: "space-between", alignItems: "flex-start" }}>
          <View style={{ flex: 1, gap: 2 }}>
            <Text style={{ fontSize: font.md, fontWeight: "700", color: colors.foreground }}>{title}</Text>
            {b.farm ? (
              <Text style={{ fontSize: font.sm, color: colors.muted }} numberOfLines={1}>
                <Ionicons name="map-outline" size={12} color={colors.muted} /> {b.farm.name}
              </Text>
            ) : b.quantity != null ? (
              <Text style={{ fontSize: font.sm, color: colors.muted }} numberOfLines={1}>
                <Ionicons name="cube-outline" size={12} color={colors.muted} /> {t("booking.quantity")} {b.quantity}
              </Text>
            ) : null}
          </View>
          {price != null && (
            <Text style={{ fontSize: font.md, fontWeight: "700", color: colors.primary }}>{fmtMoney(price, b.currency)}</Text>
          )}
        </View>
        <View style={{ height: 1, backgroundColor: colors.border }} />
        <View style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between" }}>
          {counterparty ? (
            <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
              <Avatar name={counterparty.name} size={26} />
              <Text style={{ fontSize: font.sm, color: colors.foreground }}>{counterparty.name}</Text>
            </View>
          ) : (
            <Text style={{ fontSize: font.sm, color: colors.muted }}>
              {perspective === "customer" ? t("booking.waitingForProvider") : "–"}
            </Text>
          )}
          <Text style={{ fontSize: font.xs, color: colors.muted }}>
            <Ionicons name="calendar-outline" size={11} color={colors.muted} /> {fmtDateTime(b.scheduled_for)}
          </Text>
        </View>

        {/* Next-action hint: amber = your move, blue = waiting on the other side. */}
        {hint && (
          <View
            style={{
              flexDirection: "row",
              alignItems: "center",
              gap: 6,
              backgroundColor: hint.tone === "act" ? colors.amberSoft : colors.blueSoft,
              borderRadius: radius.md,
              paddingVertical: 7,
              paddingHorizontal: 10,
            }}
          >
            <Ionicons name={hint.icon} size={14} color={hint.tone === "act" ? colors.amber : colors.blue} />
            <Text style={{ flex: 1, fontSize: font.xs, fontWeight: "700", color: hint.tone === "act" ? colors.amber : colors.blue }}>
              {hint.label}
            </Text>
          </View>
        )}
      </Card>
    </Bouncy>
  );
}

export function FarmCard({ farm, onPress, onEdit }: { farm: Farm; onPress?: () => void; onEdit?: () => void }) {
  const t = useT();
  return (
    <Bouncy onPress={onPress} disabled={!onPress}>
      <Card style={{ gap: 6 }}>
        <View style={{ flexDirection: "row", justifyContent: "space-between", alignItems: "center" }}>
          <Text style={{ fontSize: font.md, fontWeight: "700", color: colors.foreground, flex: 1 }} numberOfLines={1}>
            {farm.name}
          </Text>
          <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
            {farm.size_hectares != null && (
              <View style={{ backgroundColor: colors.primarySoft, borderRadius: radius.sm, paddingVertical: 3, paddingHorizontal: 8 }}>
                <Text style={{ fontSize: font.xs, fontWeight: "700", color: colors.primary }}>{farm.size_hectares} ha</Text>
              </View>
            )}
            {onEdit && (
              <Pressable
                onPress={onEdit}
                hitSlop={8}
                accessibilityLabel={t("farms.editFarm")}
                style={{ padding: 4 }}
              >
                <Ionicons name="create-outline" size={20} color={colors.muted} />
              </Pressable>
            )}
          </View>
        </View>
        <Text style={{ fontSize: font.sm, color: colors.muted }} numberOfLines={1}>
          <Ionicons name="location-outline" size={12} color={colors.muted} />{" "}
          {[farm.address, farm.region].filter(Boolean).join(", ") || t("book.locationSet")}
        </Text>
        {farm.primary_crop && (
          <Text style={{ fontSize: font.sm, color: colors.muted }}>
            <Ionicons name="leaf-outline" size={12} color={colors.primary} /> {titleCase(farm.primary_crop)}
          </Text>
        )}
        {farm.sectors && farm.sectors.length > 0 && (
          <View style={{ flexDirection: "row", flexWrap: "wrap", gap: 6, marginTop: 2 }}>
            {farm.sectors.map((s) => (
              <View
                key={s.id}
                style={{ flexDirection: "row", alignItems: "center", gap: 4, backgroundColor: colors.primarySoft, borderRadius: radius.sm, paddingVertical: 3, paddingHorizontal: 8 }}
              >
                <MaterialCommunityIcons name={(s.icon ?? "leaf") as keyof typeof MaterialCommunityIcons.glyphMap} size={12} color={colors.primary} />
                <Text style={{ fontSize: font.xs, fontWeight: "600", color: colors.primary }}>{sectorName(s.name, s.slug)}</Text>
              </View>
            ))}
          </View>
        )}
        {farm.boundary && (
          <MapPicker
            mode="polygon"
            readOnly
            center={[Number(farm.longitude), Number(farm.latitude)]}
            initialBoundary={farm.boundary}
            onChange={() => undefined}
            style={{ height: 160, marginTop: spacing.xs }}
          />
        )}
      </Card>
    </Bouncy>
  );
}

export function ConversationRow({ conversation, meId, onPress }: { conversation: Conversation; meId?: number; onPress: () => void }) {
  const t = useT();
  const others = (conversation.participants ?? []).filter((p) => p.id !== meId);
  // Messaging is person-to-person, so lead with the other user's name. (The
  // server's auto "Booking …" subject is only a last-ditch fallback.)
  const title = others.map((o) => o.name).filter(Boolean).join(", ") || conversation.subject || t("messages.conversation");
  const lead = others[0];
  const unread = conversation.unread_count ?? 0;
  return (
    <Bouncy onPress={onPress}>
      <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.md, paddingVertical: spacing.md }}>
        <Avatar name={lead?.name ?? title} size={46} />
        <View style={{ flex: 1, gap: 2 }}>
          <Text
            style={{ fontSize: font.base, fontWeight: unread > 0 ? "800" : "700", color: colors.foreground }}
            numberOfLines={1}
          >
            {title}
          </Text>
          <Text
            style={{
              fontSize: font.sm,
              color: unread > 0 ? colors.foreground : colors.muted,
              fontWeight: unread > 0 ? "600" : "400",
            }}
            numberOfLines={1}
          >
            {others.map((o) => o.name).join(", ") || "–"}
          </Text>
        </View>
        {/* WhatsApp-style: time turns green and an unread-count pill appears */}
        <View style={{ alignItems: "flex-end", gap: 4 }}>
          <Text
            style={{
              fontSize: font.xs,
              color: unread > 0 ? colors.primary : colors.muted,
              fontWeight: unread > 0 ? "700" : "400",
            }}
          >
            {relative(conversation.last_message_at)}
          </Text>
          {unread > 0 && (
            <View
              style={{
                minWidth: 20,
                height: 20,
                borderRadius: 10,
                backgroundColor: colors.primary,
                alignItems: "center",
                justifyContent: "center",
                paddingHorizontal: 5,
              }}
            >
              <Text style={{ color: "#fff", fontSize: 11, fontWeight: "800" }}>{unread > 99 ? "99+" : unread}</Text>
            </View>
          )}
        </View>
      </View>
    </Bouncy>
  );
}
