import { Ionicons } from "@expo/vector-icons";
import { useInfiniteQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { Stack, useRouter } from "expo-router";
import { FlatList, Pressable, RefreshControl, Text, View } from "react-native";
import { Divider, EmptyState, InfiniteFooter, LoadingView, Muted } from "@/components/ui";
import { relative } from "@/lib/format";
import { useT, type Translator } from "@/lib/locale";
import { qk } from "@/lib/query";
import { NotificationApi } from "@/lib/services";
import type { AppNotification } from "@/lib/types";
import { colors, font, spacing } from "@/theme";

/** Known `data.type` values → localized copy + icon. Anything else falls back to server text. */
const TYPE_META: Record<string, { titleKey: string; bodyKey: string; icon: keyof typeof Ionicons.glyphMap }> = {
  open_request: { titleKey: "notifications.typeOpenRequestTitle", bodyKey: "notifications.typeOpenRequestBody", icon: "megaphone-outline" },
  request_claimed: { titleKey: "notifications.typeRequestClaimedTitle", bodyKey: "notifications.typeRequestClaimedBody", icon: "hand-left-outline" },
  booking_requested: { titleKey: "notifications.typeBookingRequestedTitle", bodyKey: "notifications.typeBookingRequestedBody", icon: "receipt-outline" },
  booking_accepted: { titleKey: "notifications.typeBookingAcceptedTitle", bodyKey: "notifications.typeBookingAcceptedBody", icon: "checkmark-circle-outline" },
  price_proposed: { titleKey: "notifications.typePriceProposedTitle", bodyKey: "notifications.typePriceProposedBody", icon: "cash-outline" },
  price_agreed: { titleKey: "notifications.typePriceAgreedTitle", bodyKey: "notifications.typePriceAgreedBody", icon: "checkmark-done-outline" },
  booking_cancelled: { titleKey: "notifications.typeBookingCancelledTitle", bodyKey: "notifications.typeBookingCancelledBody", icon: "close-circle-outline" },
  booking_completed: { titleKey: "notifications.typeBookingCompletedTitle", bodyKey: "notifications.typeBookingCompletedBody", icon: "flag-outline" },
  booking_withdrawn: { titleKey: "notifications.typeBookingWithdrawnTitle", bodyKey: "notifications.typeBookingWithdrawnBody", icon: "exit-outline" },
  booking_expired: { titleKey: "notifications.typeBookingExpiredTitle", bodyKey: "notifications.typeBookingExpiredBody", icon: "time-outline" },
  listing_submitted: { titleKey: "notifications.typeListingSubmittedTitle", bodyKey: "notifications.typeListingSubmittedBody", icon: "pricetag-outline" },
  listing_approved: { titleKey: "notifications.typeListingApprovedTitle", bodyKey: "notifications.typeListingApprovedBody", icon: "checkmark-circle-outline" },
  listing_rejected: { titleKey: "notifications.typeListingRejectedTitle", bodyKey: "notifications.typeListingRejectedBody", icon: "close-circle-outline" },
};

/**
 * Auction notifications carry their own copy from the server (the lot's name
 * and the amounts are in it), so they only need an icon here.
 */
const AUCTION_ICONS: Record<string, keyof typeof Ionicons.glyphMap> = {
  auction_live: "hammer-outline",
  auction_outbid: "trending-up-outline",
  auction_ending_soon: "time-outline",
  auction_won: "trophy-outline",
  auction_lost: "sad-outline",
  auction_sold: "cash-outline",
  auction_reserve_not_met: "alert-circle-outline",
  auction_unsold: "close-circle-outline",
  auction_payment_reminder: "card-outline",
  auction_unpaid: "close-circle-outline",
  auction_cancelled: "close-circle-outline",
};

function describe(n: AppNotification, t: Translator): { title: string; body: string; icon: keyof typeof Ionicons.glyphMap } {
  const d = n.data ?? {};
  const type = String(d.type ?? "");
  const meta = TYPE_META[type];

  // The server already localized these to the member's language.
  if (AUCTION_ICONS[type]) {
    return {
      title: (d.title as string) || t("auction.title"),
      body: (d.body as string) || "",
      icon: AUCTION_ICONS[type],
    };
  }

  if (meta) {
    const vars = {
      ref: String(d.reference ?? ""),
      category: String(d.category ?? ""),
      price: String(d.price ?? ""),
      currency: String(d.currency ?? "AZN"),
      title: String(d.listing_title ?? ""),
    };
    // Bodies that interpolate a price/category only read well when the value exists.
    const needsPrice = meta.bodyKey.includes("Price") || meta.bodyKey.includes("Completed");
    const body = (needsPrice && !d.price) || (meta.bodyKey.includes("OpenRequest") && !d.category)
      ? (d.body as string) || ""
      : t(meta.bodyKey, vars);
    return { title: t(meta.titleKey), body, icon: meta.icon };
  }

  const title = (d.title as string) || (d.message as string) || prettyType(n.type);
  const body = (d.body as string) || (d.reference ? t("notifications.bookingRef", { ref: String(d.reference) }) : "");
  let icon: keyof typeof Ionicons.glyphMap = "notifications-outline";
  if (n.type.toLowerCase().includes("support")) icon = "chatbubbles-outline";
  else if (n.type.toLowerCase().includes("listing") || n.type.toLowerCase().includes("photo")) icon = "images-outline";
  else if (n.type.toLowerCase().includes("booking")) icon = "receipt-outline";
  else if (n.type.toLowerCase().includes("payment")) icon = "cash-outline";
  else if (n.type.toLowerCase().includes("message")) icon = "chatbubble-outline";
  return { title, body, icon };
}

/** Where tapping the notification should take the user. */
function destination(n: AppNotification): string | null {
  const d = n.data ?? {};
  // An open request isn't ours yet – view it in the nearby-requests feed.
  if (d.type === "open_request") return "/requests";
  if (d.type === "support_reply") return "/support";
  if (d.type === "support_message") {
    return d.support_thread_id ? `/admin/support/${d.support_thread_id}` : "/admin/support";
  }
  if (d.type === "listing_submitted") return "/admin/listings";
  if (d.type === "listing_approved" || d.type === "listing_rejected" || d.type === "listing_photos_removed") {
    return d.listing_id ? `/listings/${d.listing_id}` : "/(tabs)/listings";
  }
  // A won or unpaid lot is really about the order; anything else about the lot.
  if (d.booking_id) return `/booking/${d.booking_id}`;
  if (d.auction_id) return `/auction/${d.auction_id}`;
  return null;
}

function prettyType(type: string): string {
  const short = type.split("\\").pop() ?? type;
  return short.replace(/Notification$/, "").replace(/([a-z])([A-Z])/g, "$1 $2");
}

export default function NotificationsScreen() {
  const t = useT();
  const qc = useQueryClient();
  const router = useRouter();
  const query = useInfiniteQuery({
    queryKey: [...qk.notifications, "feed"],
    queryFn: ({ pageParam }) => NotificationApi.page(pageParam as number),
    initialPageParam: 1,
    getNextPageParam: (last) =>
      last.meta && last.meta.current_page < last.meta.last_page ? last.meta.current_page + 1 : undefined,
  });
  const loadMore = () => {
    if (query.hasNextPage && !query.isFetchingNextPage) query.fetchNextPage();
  };

  const markAll = useMutation({
    mutationFn: () => NotificationApi.markAllRead(),
    onSuccess: () => qc.invalidateQueries({ queryKey: qk.notifications }),
  });
  const markOne = useMutation({
    mutationFn: (id: string) => NotificationApi.markRead(id),
    onSuccess: () => qc.invalidateQueries({ queryKey: qk.notifications }),
  });

  if (query.isLoading) return <LoadingView />;

  const items = query.data?.pages.flatMap((p) => p.data) ?? [];
  // unread_count is a server total; the first page carries the freshest value.
  const unread = query.data?.pages[0]?.unread_count ?? 0;

  return (
    <View style={{ flex: 1 }}>
      <Stack.Screen
        options={{
          title: t("notifications.title"),
          headerRight: () =>
            unread > 0 ? (
              <Pressable onPress={() => markAll.mutate()} hitSlop={8} style={{ marginRight: 12 }}>
                <Text style={{ color: colors.primary, fontWeight: "700", fontSize: font.sm }}>{t("notifications.markAllRead")}</Text>
              </Pressable>
            ) : null,
        }}
      />
      <FlatList
        data={items}
        keyExtractor={(n) => n.id}
        contentContainerStyle={{ paddingHorizontal: spacing.lg, flexGrow: 1 }}
        refreshControl={<RefreshControl refreshing={query.isRefetching} onRefresh={() => query.refetch()} />}
        onEndReached={loadMore}
        onEndReachedThreshold={0.4}
        ListFooterComponent={<InfiniteFooter loading={query.isFetchingNextPage} />}
        ItemSeparatorComponent={Divider}
        renderItem={({ item }) => {
          const { title, body, icon } = describe(item, t);
          const isUnread = !item.read_at;
          return (
            <Pressable
              onPress={() => {
                if (isUnread) markOne.mutate(item.id);
                const dest = destination(item);
                if (dest) router.push(dest as never);
              }}
              style={{ flexDirection: "row", gap: spacing.md, paddingVertical: spacing.md, alignItems: "flex-start" }}
            >
              <View style={{ width: 40, height: 40, borderRadius: 20, backgroundColor: isUnread ? colors.primarySoft : colors.graySoft, alignItems: "center", justifyContent: "center" }}>
                <Ionicons name={icon} size={20} color={isUnread ? colors.primary : colors.muted} />
              </View>
              <View style={{ flex: 1, gap: 2 }}>
                <Text style={{ fontSize: font.base, fontWeight: isUnread ? "700" : "600", color: colors.foreground }}>{title}</Text>
                {!!body && <Muted>{body}</Muted>}
                <Text style={{ fontSize: font.xs, color: colors.mutedSoft }}>{relative(item.created_at)}</Text>
              </View>
              {isUnread && <View style={{ width: 9, height: 9, borderRadius: 5, backgroundColor: colors.primary, marginTop: 6 }} />}
            </Pressable>
          );
        }}
        ListEmptyComponent={
          <View style={{ height: 420 }}>
            <EmptyState icon="notifications-outline" title={t("notifications.noNotifications")} message={t("notifications.allCaughtUp")} />
          </View>
        }
      />
    </View>
  );
}
