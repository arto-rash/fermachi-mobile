import { Ionicons } from "@expo/vector-icons";
import { Image } from "expo-image";
import { Pressable, StyleSheet, Text, View } from "react-native";
import { MapPicker } from "@/components/MapPicker";
import { Avatar, Badge, Card, Stars } from "@/components/ui";
import { categoryName, fmtDateTime, fmtMoney, priceUnitLabel, relative, statusLabel, titleCase } from "@/lib/format";
import { useT, type Translator } from "@/lib/locale";
import type { Booking, Conversation, Farm, Listing, User } from "@/lib/types";
import { colors, font, radius, spacing, statusTone } from "@/theme";

export function StatusBadge({ status }: { status?: string | null }) {
  return <Badge label={statusLabel(status)} tone={statusTone(status)} />;
}

const TYPE_LABEL_KEY: Record<Listing["type"], string> = {
  rental: "listing.typeRental",
  service: "listing.typeService",
  goods: "listing.typeGoods",
};

/** Price + unit, e.g. "₼40/ha" or "Price on request" (pass `t` to localize). */
export function priceLabel(l: Pick<Listing, "price" | "price_unit" | "currency">, t?: Translator): string {
  if (l.price == null) return t ? t("listing.priceOnRequest") : "Price on request";
  return `${fmtMoney(l.price, l.currency)}${priceUnitLabel(l.price_unit)}`;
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
  return (
    <View style={[{ backgroundColor: tint.bg, alignItems: "center", justifyContent: "center" }, style]}>
      <Ionicons name={TYPE_ICON[listing.type]} size={iconSize} color={tint.fg} />
    </View>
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
    <Pressable onPress={onPress}>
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
    </Pressable>
  );
}

/**
 * A booking/order card. `perspective` controls the counterparty shown:
 * a customer sees the provider; a provider/operator sees the customer.
 */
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
  const title = b.listing?.title ?? (categoryName(b.category?.name, b.category?.slug) || (b.kind === "order" ? t("booking.order") : t("booking.booking")));
  return (
    <Pressable onPress={onPress}>
      <Card style={{ gap: spacing.sm }}>
        <View style={{ flexDirection: "row", justifyContent: "space-between", alignItems: "center" }}>
          <Text style={{ fontSize: font.sm, color: colors.muted, fontWeight: "600" }}>#{b.reference}</Text>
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
      </Card>
    </Pressable>
  );
}

export function FarmCard({ farm, onPress, onEdit }: { farm: Farm; onPress?: () => void; onEdit?: () => void }) {
  const t = useT();
  return (
    <Pressable onPress={onPress} disabled={!onPress}>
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
    </Pressable>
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
    <Pressable onPress={onPress}>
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
    </Pressable>
  );
}
