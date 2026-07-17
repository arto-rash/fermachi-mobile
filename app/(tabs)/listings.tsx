import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { useRouter } from "expo-router";
import { FlatList, Pressable, RefreshControl, View } from "react-native";
import { ListingGridCard } from "@/components/cards";
import { EmptyState, ErrorView, LoadingView } from "@/components/ui";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { ProviderApi } from "@/lib/services";
import { colors, spacing } from "@/theme";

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
            />
          </View>
        }
      />
      <Pressable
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
