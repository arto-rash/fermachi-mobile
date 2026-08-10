import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { Stack, useLocalSearchParams, useRouter } from "expo-router";
import { Linking, ScrollView, Text, View } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { WebView } from "react-native-webview";
import { ListingGallery, StatusBadge, priceLabel } from "@/components/cards";
import { Avatar, Body, Button, Card, ErrorView, InfoRow, LoadingView, Muted, SectionHeader, Stars } from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { categoryName, categoryPathLabel, titleCase } from "@/lib/format";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { DiscoveryApi } from "@/lib/services";
import type { Listing } from "@/lib/types";
import { colors, font, spacing } from "@/theme";

const TYPE_LABEL_KEY: Record<Listing["type"], string> = {
  rental: "listing.typeRental",
  service: "listing.typeService",
  goods: "listing.typeGoods",
};

/** Inline product-video player. Uses a WebView with an HTML5 <video> (no extra
 *  native module), so the clip plays right in the screen and ships over OTA. */
function ListingVideo({ url }: { url: string }) {
  const src = url.replace(/"/g, "&quot;");
  const html =
    `<!DOCTYPE html><html><head><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">` +
    `<style>*{margin:0;padding:0}html,body{background:#000;height:100%}video{width:100%;height:100%;object-fit:contain;background:#000}</style>` +
    `</head><body><video src="${src}" controls playsinline preload="metadata"></video></body></html>`;
  return (
    <View style={{ height: 220, backgroundColor: "#000" }}>
      <WebView
        originWhitelist={["*"]}
        source={{ html }}
        style={{ flex: 1, backgroundColor: "#000" }}
        allowsInlineMediaPlayback
        mediaPlaybackRequiresUserAction
        scrollEnabled={false}
      />
    </View>
  );
}

export default function ListingDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const listingId = Number(id);
  const router = useRouter();
  const t = useT();
  const insets = useSafeAreaInsets();
  const { user } = useAuth();
  const isAdmin = user?.roles?.includes("admin") ?? false;

  const query = useQuery({
    queryKey: qk.listing(listingId),
    queryFn: () => DiscoveryApi.get(listingId),
    enabled: Number.isFinite(listingId),
  });

  if (query.isLoading) return <LoadingView />;
  if (query.isError || !query.data) return <ErrorView message={(query.error as Error)?.message ?? t("common.notFound")} onRetry={() => query.refetch()} />;

  const l = query.data;
  const attributeRows = Object.entries(l.attributes ?? {}).filter(([, v]) => v != null && v !== "");
  // Imported partner listings are referral-only: we hand off to their site
  // rather than take an order we can't fulfil.
  const external = l.is_external === true && !!l.external_url;
  const bookable = l.status === "available" && !external;
  const ctaLabel = l.type === "goods" ? t("listing.orderThis") : t("listing.requestThis");

  return (
    <View style={{ flex: 1 }}>
      <Stack.Screen options={{ title: l.title }} />
      <ScrollView contentContainerStyle={{ paddingBottom: 120 }}>
        <ListingGallery listing={l} height={240} />
        {l.video_url ? <ListingVideo url={l.video_url} /> : null}

        <View style={{ padding: spacing.lg, gap: spacing.md }}>
          <View style={{ flexDirection: "row", justifyContent: "space-between", alignItems: "flex-start" }}>
            <View style={{ flex: 1, gap: 4 }}>
              <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.foreground }}>{l.title}</Text>
              {/* Full breadcrumb (Gübrə › Kaliumlu › Kalium sulfat) so the
                  buyer knows exactly what shelf this product sits on. */}
              <Text style={{ fontSize: font.sm, color: colors.muted }}>
                {categoryPathLabel(l.category_path) ||
                  categoryName(l.category?.name, l.category?.slug) ||
                  t(TYPE_LABEL_KEY[l.type])}
              </Text>
              <Stars value={l.rating_avg} count={l.rating_count} />
            </View>
            <StatusBadge status={l.status} />
          </View>

          <Card style={{ flexDirection: "row", justifyContent: "space-between", alignItems: "center" }}>
            <View>
              <Muted>{t("listing.price")}</Muted>
              <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.primary }}>{priceLabel(l, t)}</Text>
            </View>
            <Ionicons name="pricetag-outline" size={28} color={colors.primary} />
          </Card>

          <Card style={{ gap: 2 }}>
            <SectionHeader>{t("listing.details")}</SectionHeader>
            <InfoRow icon="pricetags-outline" label={t("listing.type")} value={t(TYPE_LABEL_KEY[l.type])} />
            {l.category && <InfoRow icon="apps-outline" label={t("listing.category")} value={categoryPathLabel(l.category_path) || categoryName(l.category.name, l.category.slug)} />}
            {l.quantity_available != null && (
              <InfoRow icon="cube-outline" label={t("listing.available")} value={`${l.quantity_available}${l.unit ? ` ${l.unit}` : ""}`} />
            )}
            {l.location.service_radius_km != null && (
              <InfoRow icon="navigate-outline" label={t("listing.serviceRadius")} value={`${l.location.service_radius_km} ${t("common.km")}`} />
            )}
            {l.distance_km != null && <InfoRow icon="location-outline" label={t("listing.distance")} value={`${l.distance_km.toFixed(1)} ${t("common.km")}`} />}
          </Card>

          {attributeRows.length > 0 && (
            <Card style={{ gap: 2 }}>
              <SectionHeader>{t("listing.specs")}</SectionHeader>
              {attributeRows.map(([k, v]) => (
                <InfoRow key={k} icon="ellipse-outline" label={titleCase(k)} value={String(v)} />
              ))}
            </Card>
          )}

          {l.description && (
            <Card style={{ gap: spacing.sm }}>
              <SectionHeader>{t("listing.about")}</SectionHeader>
              <Body style={{ color: colors.muted }}>{l.description}</Body>
            </Card>
          )}

          {/* No Fermachi member behind an imported listing: name the partner
              shop instead so the buyer knows who they'd be buying from. */}
          {!l.provider && l.external_store_name && (
            <Card style={{ gap: spacing.sm }}>
              <SectionHeader>{t("listing.provider")}</SectionHeader>
              <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.md }}>
                <Avatar name={l.external_store_name} size={44} />
                <View style={{ flex: 1 }}>
                  <Text style={{ fontSize: font.base, fontWeight: "700", color: colors.foreground }}>
                    {l.external_store_name}
                  </Text>
                  <Muted>{t("external.badge")}</Muted>
                </View>
              </View>
            </Card>
          )}

          {l.provider && (
            <Card style={{ gap: spacing.sm }}>
              <SectionHeader>{t("listing.provider")}</SectionHeader>
              <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.md }}>
                <Avatar name={l.provider.name} size={44} />
                <View style={{ flex: 1 }}>
                  <Text style={{ fontSize: font.base, fontWeight: "700", color: colors.foreground }}>{l.provider.name}</Text>
                  {l.provider.region && <Muted>{titleCase(l.provider.region)}</Muted>}
                </View>
                <Stars value={l.provider.rating_avg} count={l.provider.rating_count} size={12} />
              </View>
            </Card>
          )}
        </View>
      </ScrollView>

      {(bookable || external) && (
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
          {external ? (
            <View style={{ gap: spacing.sm }}>
              <Button
                title={t("external.viewOn")}
                icon="open-outline"
                full
                onPress={() => Linking.openURL(l.external_url!).catch(() => undefined)}
              />
              <Text style={{ fontSize: font.xs, color: colors.muted, textAlign: "center" }}>
                {t("external.soldExternally")}
              </Text>
            </View>
          ) : isAdmin ? (
            <Text style={{ fontSize: font.sm, color: colors.muted, textAlign: "center" }}>
              {t("listing.adminBrowseOnly")}
            </Text>
          ) : (
            <Button
              title={ctaLabel}
              icon={l.type === "goods" ? "cart" : "calendar"}
              full
              onPress={() => router.push({ pathname: "/book", params: { listing_id: String(l.id) } })}
            />
          )}
        </View>
      )}
    </View>
  );
}
