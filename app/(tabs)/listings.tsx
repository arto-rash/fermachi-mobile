import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { useRouter } from "expo-router";
import { FlatList, RefreshControl, View } from "react-native";
import { ListingGridCard } from "@/components/cards";
import { Button, EmptyState, ErrorView, Fab, LoadingView } from "@/components/ui";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { ProviderApi } from "@/lib/services";
import { spacing } from "@/theme";

/**
 * The member's own listings, laid out exactly like the marketplace grid so
 * "how my elan looks to buyers" is never a surprise. Same card, two columns —
 * plus the owner-only status/moderation badges on the photo.
 */
export default function MyListingsScreen() {
  const router = useRouter();
  const t = useT();
  const query = useQuery({ queryKey: qk.providerListings, queryFn: ProviderApi.list });

  if (query.isLoading) return <LoadingView />;
  if (query.isError) return <ErrorView message={(query.error as Error).message} onRetry={() => query.refetch()} />;

  return (
    <View style={{ flex: 1 }}>
      <FlatList
        data={query.data ?? []}
        keyExtractor={(l) => String(l.id)}
        numColumns={2}
        columnWrapperStyle={{ gap: spacing.md }}
        contentContainerStyle={{ padding: spacing.lg, gap: spacing.md, flexGrow: 1 }}
        refreshControl={<RefreshControl refreshing={query.isRefetching} onRefresh={() => query.refetch()} />}
        renderItem={({ item }) => (
          <ListingGridCard listing={item} ownerBadges onPress={() => router.push(`/listings/${item.id}`)} />
        )}
        ListEmptyComponent={
          <View style={{ height: 420 }}>
            <EmptyState
              icon="pricetags-outline"
              title={t("myListings.noListingsYet")}
              message={t("myListings.listSomething")}
              action={
                <Button
                  title={t("home.postListing")}
                  icon="add"
                  onPress={() => router.push("/listings/new")}
                />
              }
            />
          </View>
        }
      />
      <Fab onPress={() => router.push("/listings/new")} accessibilityLabel={t("home.postListing")} />
    </View>
  );
}
