import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { useRouter } from "expo-router";
import { FlatList, Pressable, RefreshControl, Text, View } from "react-native";
import { ModerationBadge, PremiumBadge, StatusBadge, priceLabel } from "@/components/cards";
import { Card, EmptyState, ErrorView, LoadingView, Muted, Stars } from "@/components/ui";
import { categoryName } from "@/lib/format";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { ProviderApi } from "@/lib/services";
import { useTourTarget } from "@/lib/tour";
import type { Listing } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

const TYPE_ICON: Record<Listing["type"], keyof typeof Ionicons.glyphMap> = {
  rental: "construct",
  service: "hammer",
  goods: "cube",
};

const TYPE_LABEL_KEY: Record<Listing["type"], string> = {
  rental: "listing.typeRental",
  service: "listing.typeService",
  goods: "listing.typeGoods",
};

export default function MyListingsScreen() {
  const router = useRouter();
  const t = useT();
  const addRef = useTourTarget("listings.add");
  const query = useQuery({ queryKey: qk.providerListings, queryFn: ProviderApi.list });

  if (query.isLoading) return <LoadingView />;
  if (query.isError) return <ErrorView message={(query.error as Error).message} onRetry={() => query.refetch()} />;

  return (
    <View style={{ flex: 1 }}>
      <FlatList
        data={query.data ?? []}
        keyExtractor={(l) => String(l.id)}
        contentContainerStyle={{ padding: spacing.lg, gap: spacing.md, flexGrow: 1 }}
        refreshControl={<RefreshControl refreshing={query.isRefetching} onRefresh={() => query.refetch()} />}
        renderItem={({ item }) => <ProviderListingCard listing={item} onPress={() => router.push(`/listings/${item.id}`)} />}
        ListEmptyComponent={
          <View style={{ height: 420 }}>
            <EmptyState
              icon="pricetags-outline"
              title={t("myListings.noListingsYet")}
              message={t("myListings.listSomething")}
            />
          </View>
        }
      />
      <Pressable
        ref={addRef}
        onPress={() => router.push("/listings/new")}
        style={{
          position: "absolute",
          right: spacing.lg,
          bottom: spacing.xl,
          width: 56,
          height: 56,
          borderRadius: 28,
          backgroundColor: colors.primary,
          alignItems: "center",
          justifyContent: "center",
          shadowColor: "#000",
          shadowOpacity: 0.2,
          shadowRadius: 8,
          shadowOffset: { width: 0, height: 3 },
          elevation: 4,
        }}
      >
        <Ionicons name="add" size={30} color="#fff" />
      </Pressable>
    </View>
  );
}

function ProviderListingCard({ listing, onPress }: { listing: Listing; onPress: () => void }) {
  const l = listing;
  const t = useT();
  return (
    <Pressable onPress={onPress}>
      <Card style={{ gap: spacing.sm }}>
        <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.md }}>
          <View style={{ width: 46, height: 46, borderRadius: radius.md, backgroundColor: colors.primarySoft, alignItems: "center", justifyContent: "center" }}>
            <Ionicons name={TYPE_ICON[l.type]} size={22} color={colors.primary} />
          </View>
          <View style={{ flex: 1 }}>
            <Text style={{ fontSize: font.md, fontWeight: "700", color: colors.foreground }} numberOfLines={1}>
              {l.title}
            </Text>
            <Muted>{categoryName(l.category?.name, l.category?.slug) || t(TYPE_LABEL_KEY[l.type])}</Muted>
          </View>
          <View style={{ alignItems: "flex-end", gap: 4 }}>
            <StatusBadge status={l.status} />
            <ModerationBadge status={l.approval_status} />
            {l.is_premium && <PremiumBadge />}
          </View>
        </View>
        <View style={{ flexDirection: "row", justifyContent: "space-between", alignItems: "center" }}>
          <Stars value={l.rating_avg} count={l.rating_count} size={12} />
          <Text style={{ fontWeight: "700", color: colors.primary }}>{priceLabel(l, t)}</Text>
        </View>
      </Card>
    </Pressable>
  );
}
