import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { Text, View } from "react-native";
import { Bouncy } from "@/components/Bouncy";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { AuctionApi } from "@/lib/services";
import { colors, font, radius, shadow, spacing } from "@/theme";

/**
 * The doorway to the auctions from the home marketplace: how many lots are
 * live right now, and a tap to see them. The count is best-effort; the strip
 * still invites when it cannot be fetched.
 */
export function AuctionBanner({ onPress }: { onPress: () => void }) {
  const t = useT();
  const params = { status: "live" as const, per_page: 1 };
  const live = useQuery({
    queryKey: qk.auctions(params),
    queryFn: () => AuctionApi.list(params),
    staleTime: 60_000,
  });
  const total = live.data?.meta?.total ?? 0;

  return (
    <Bouncy
      onPress={onPress}
      accessibilityRole="button"
      style={{
        backgroundColor: colors.card,
        borderWidth: 1,
        borderColor: colors.border,
        borderRadius: radius.xl,
        padding: spacing.lg,
        flexDirection: "row",
        alignItems: "center",
        gap: spacing.md,
        ...shadow.card,
      }}
    >
      <View
        style={{
          width: 44,
          height: 44,
          borderRadius: radius.lg,
          backgroundColor: colors.primarySoft,
          alignItems: "center",
          justifyContent: "center",
        }}
      >
        <Ionicons name="hammer-outline" size={22} color={colors.primary} />
      </View>
      <View style={{ flex: 1, gap: 2 }}>
        <Text style={{ fontSize: font.md, fontWeight: "800", color: colors.foreground }}>
          {t("auction.title")}
        </Text>
        <Text style={{ fontSize: font.sm, color: colors.muted }}>
          {total > 0 ? t("auction.liveCount", { n: total }) : t("auction.subtitle")}
        </Text>
      </View>
      <Ionicons name="chevron-forward" size={20} color={colors.mutedSoft} />
    </Bouncy>
  );
}
