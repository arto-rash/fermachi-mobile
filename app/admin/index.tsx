import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { useRouter } from "expo-router";
import { ScrollView, Text, View } from "react-native";
import Animated, { FadeInDown } from "react-native-reanimated";
import { Bouncy } from "@/components/Bouncy";
import { CountUp } from "@/components/CountUp";
import { Card, ErrorView, LoadingView, SectionHeader } from "@/components/ui";
import { fmtMoney } from "@/lib/format";
import { useT } from "@/lib/locale";
import { AdminApi } from "@/lib/services";
import { colors, font, radius, spacing } from "@/theme";

export default function AdminDashboard() {
  const t = useT();
  const router = useRouter();
  const q = useQuery({ queryKey: ["admin", "stats"], queryFn: AdminApi.stats });
  const support = useQuery({ queryKey: ["admin", "support", "open"], queryFn: () => AdminApi.supportThreads("open") });

  if (q.isLoading) return <LoadingView />;
  if (q.isError || !q.data) {
    return <ErrorView message={q.error instanceof Error ? q.error.message : t("common.error")} onRetry={() => q.refetch()} />;
  }

  const s = q.data;
  const hasPending = s.listings.pending_approval > 0;

  return (
    <ScrollView contentContainerStyle={{ padding: spacing.lg, gap: spacing.lg }}>
      <Animated.View entering={FadeInDown.duration(450)}>
        <Bouncy onPress={() => router.push("/admin/listings")}>
          <Card
            style={{
              flexDirection: "row",
              alignItems: "center",
              gap: spacing.md,
              backgroundColor: hasPending ? colors.primary : colors.card,
              borderColor: hasPending ? colors.primary : colors.border,
              ...(hasPending ? { shadowColor: colors.primary, shadowOpacity: 0.35, shadowRadius: 16, shadowOffset: { width: 0, height: 8 }, elevation: 6 } : null),
            }}
          >
            <Ionicons name="shield-checkmark-outline" size={26} color={hasPending ? "#fff" : colors.primary} />
            <View style={{ flex: 1 }}>
              <Text style={{ fontWeight: "800", fontSize: font.md, color: hasPending ? "#fff" : colors.foreground }}>
                {t("admin.pendingListings")}
              </Text>
              <Text style={{ color: hasPending ? "rgba(255,255,255,0.85)" : colors.muted, fontSize: font.sm }}>
                {t("admin.pendingCount", { count: s.listings.pending_approval })}
              </Text>
            </View>
            <Ionicons name="chevron-forward" size={20} color={hasPending ? "#fff" : colors.muted} />
          </Card>
        </Bouncy>
      </Animated.View>

      <Animated.View entering={FadeInDown.duration(450).delay(90)}>
        <Bouncy onPress={() => router.push("/admin/support")}>
          <Card style={{ flexDirection: "row", alignItems: "center", gap: spacing.md }}>
            <Ionicons name="chatbubbles-outline" size={26} color={colors.primary} />
            <View style={{ flex: 1 }}>
              <Text style={{ fontWeight: "800", fontSize: font.md, color: colors.foreground }}>{t("admin.support")}</Text>
              <Text style={{ color: colors.muted, fontSize: font.sm }}>
                {t("admin.supportOpenCount", { count: support.data?.length ?? 0 })}
              </Text>
            </View>
            <Ionicons name="chevron-forward" size={20} color={colors.muted} />
          </Card>
        </Bouncy>
      </Animated.View>

      <Animated.View entering={FadeInDown.duration(450).delay(180)}>
        <SectionHeader>{t("admin.overview")}</SectionHeader>
        <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.md }}>
          <Stat icon="people-outline" label={t("admin.users")} value={s.users.total} />
          <Stat icon="pricetags-outline" label={t("admin.listingsTotal")} value={s.listings.total} />
          <Stat icon="receipt-outline" label={t("admin.bookings")} value={s.bookings.total} />
          <Stat icon="person-remove-outline" label={t("admin.suspended")} value={s.users.suspended} tone={colors.danger} />
          <Stat icon="cash-outline" label={t("admin.revenue")} value={fmtMoney(s.payments.completed_total)} tone={colors.primary} />
          <Stat icon="time-outline" label={t("admin.inEscrow")} value={fmtMoney(s.payments.pending_total)} tone={colors.accent} />
        </View>
      </Animated.View>
    </ScrollView>
  );
}

function Stat({
  icon,
  label,
  value,
  tone,
}: {
  icon: keyof typeof Ionicons.glyphMap;
  label: string;
  value: string | number;
  tone?: string;
}) {
  const numStyle = { fontSize: font.xl, fontWeight: "800" as const, color: colors.foreground };
  return (
    <Card style={{ width: "47%", gap: 6, padding: spacing.md, borderRadius: radius.lg }}>
      <Ionicons name={icon} size={20} color={tone ?? colors.muted} />
      {typeof value === "number" ? (
        <CountUp value={value} style={numStyle} />
      ) : (
        <Text style={numStyle} numberOfLines={1}>
          {value}
        </Text>
      )}
      <Text style={{ fontSize: font.xs, color: colors.muted }}>{label}</Text>
    </Card>
  );
}
