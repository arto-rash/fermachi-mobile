import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { useRouter } from "expo-router";
import { ScrollView, Text, View } from "react-native";
import { Bouncy } from "@/components/Bouncy";
import { CountUp } from "@/components/CountUp";
import { ErrorView, LoadingView } from "@/components/ui";
import { azUpper, fmtMoney } from "@/lib/format";
import { useT } from "@/lib/locale";
import { AdminApi } from "@/lib/services";
import { font, radius, spacing } from "@/theme";

// Dark "console" palette — deliberately unlike the light consumer app.
const A = {
  bg: "#0e1a14",
  surface: "#172a20",
  surfaceHi: "#1d3528",
  border: "#28402f",
  text: "#e9f1ea",
  muted: "#8aa396",
  lime: "#6cc24a",
  gold: "#e0a92e",
  red: "#e87a6b",
};

export default function AdminDashboard() {
  const t = useT();
  const router = useRouter();
  const q = useQuery({ queryKey: ["admin", "stats"], queryFn: AdminApi.stats });
  const support = useQuery({ queryKey: ["admin", "support", "open"], queryFn: () => AdminApi.supportThreads("open") });

  if (q.isLoading) return <View style={{ flex: 1, backgroundColor: A.bg }}><LoadingView /></View>;
  if (q.isError || !q.data) {
    return (
      <View style={{ flex: 1, backgroundColor: A.bg }}>
        <ErrorView message={q.error instanceof Error ? q.error.message : t("common.error")} onRetry={() => q.refetch()} />
      </View>
    );
  }

  const s = q.data;
  const pending = s.listings.pending_approval;
  const openSupport = support.data?.length ?? 0;

  return (
    <ScrollView style={{ backgroundColor: A.bg }} contentContainerStyle={{ padding: spacing.lg, gap: spacing.md }}>
      {/* console banner */}
      <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm, marginBottom: 2 }}>
        <View style={{ width: 8, height: 8, borderRadius: 4, backgroundColor: A.lime }} />
        <Text style={{ color: A.muted, fontSize: font.xs, letterSpacing: 1, fontWeight: "700" }}>
          {azUpper(t("admin.title"))}
        </Text>
      </View>

      {/* primary actions */}
      <Bouncy onPress={() => router.push("/admin/listings")}>
        <ActionRow
          icon="shield-checkmark-outline"
          title={t("admin.pendingListings")}
          subtitle={t("admin.pendingCount", { count: pending })}
          count={pending}
          tone={pending > 0 ? A.gold : A.muted}
        />
      </Bouncy>
      <Bouncy onPress={() => router.push("/admin/support")}>
        <ActionRow
          icon="chatbubbles-outline"
          title={t("admin.support")}
          subtitle={t("admin.supportOpenCount", { count: openSupport })}
          count={openSupport}
          tone={openSupport > 0 ? A.lime : A.muted}
        />
      </Bouncy>
      <Bouncy onPress={() => router.push("/admin/conversations")}>
        <ActionRow
          icon="eye-outline"
          title={t("admin.conversations")}
          subtitle={t("admin.conversationsSub")}
          count={0}
          tone={A.muted}
        />
      </Bouncy>

      {/* overview */}
      <Text style={{ color: A.muted, fontSize: font.xs, letterSpacing: 0.5, fontWeight: "700", marginTop: spacing.sm }}>
        {azUpper(t("admin.overview"))}
      </Text>
      <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.md }}>
        <Stat icon="people-outline" label={t("admin.users")} value={s.users.total} tone={A.lime} />
        <Stat icon="pricetags-outline" label={t("admin.listingsTotal")} value={s.listings.total} tone={A.lime} />
        <Stat icon="receipt-outline" label={t("admin.bookings")} value={s.bookings.total} tone={A.lime} />
        <Stat icon="person-remove-outline" label={t("admin.suspended")} value={s.users.suspended} tone={A.red} />
        <Stat icon="cash-outline" label={t("admin.revenue")} valueText={fmtMoney(s.payments.completed_total)} tone={A.gold} />
        <Stat icon="time-outline" label={t("admin.inEscrow")} valueText={fmtMoney(s.payments.pending_total)} tone={A.gold} />
      </View>

      {/* escape hatches: admins are unified accounts, so let them dip into the
          marketplace or open their profile (sign out lives there). */}
      <View style={{ flexDirection: "row", gap: spacing.md, marginTop: spacing.sm }}>
        <Bouncy onPress={() => router.push("/(tabs)/discover")} style={{ flex: 1 }}>
          <NavLink icon="storefront-outline" label={t("tabs.discover")} />
        </Bouncy>
        <Bouncy onPress={() => router.push("/(tabs)/profile")} style={{ flex: 1 }}>
          <NavLink icon="person-circle-outline" label={t("tabs.profile")} />
        </Bouncy>
      </View>
    </ScrollView>
  );
}

function NavLink({ icon, label }: { icon: keyof typeof Ionicons.glyphMap; label: string }) {
  return (
    <View
      style={{
        flexDirection: "row",
        alignItems: "center",
        justifyContent: "center",
        gap: spacing.sm,
        backgroundColor: A.surface,
        borderWidth: 1,
        borderColor: A.border,
        borderRadius: radius.lg,
        paddingVertical: spacing.md,
      }}
    >
      <Ionicons name={icon} size={18} color={A.muted} />
      <Text style={{ color: A.text, fontWeight: "600", fontSize: font.sm }}>{label}</Text>
    </View>
  );
}

function ActionRow({
  icon,
  title,
  subtitle,
  count,
  tone,
}: {
  icon: keyof typeof Ionicons.glyphMap;
  title: string;
  subtitle: string;
  count: number;
  tone: string;
}) {
  return (
    <View
      style={{
        flexDirection: "row",
        alignItems: "center",
        gap: spacing.md,
        backgroundColor: A.surface,
        borderWidth: 1,
        borderColor: A.border,
        borderRadius: radius.lg,
        padding: spacing.md,
      }}
    >
      <View style={{ width: 40, height: 40, borderRadius: 12, alignItems: "center", justifyContent: "center", backgroundColor: A.surfaceHi }}>
        <Ionicons name={icon} size={20} color={tone} />
      </View>
      <View style={{ flex: 1 }}>
        <Text style={{ color: A.text, fontWeight: "700", fontSize: font.md }}>{title}</Text>
        <Text style={{ color: A.muted, fontSize: font.sm }}>{subtitle}</Text>
      </View>
      {count > 0 && (
        <View style={{ minWidth: 26, paddingHorizontal: 8, height: 26, borderRadius: 13, backgroundColor: tone, alignItems: "center", justifyContent: "center" }}>
          <Text style={{ color: A.bg, fontWeight: "800", fontSize: font.sm }}>{count}</Text>
        </View>
      )}
    </View>
  );
}

function Stat({
  icon,
  label,
  value,
  valueText,
  tone,
}: {
  icon: keyof typeof Ionicons.glyphMap;
  label: string;
  value?: number;
  valueText?: string;
  tone: string;
}) {
  return (
    <View style={{ width: "47%", gap: 6, padding: spacing.md, borderRadius: radius.lg, backgroundColor: A.surface, borderWidth: 1, borderColor: A.border }}>
      <Ionicons name={icon} size={18} color={tone} />
      {typeof value === "number" ? (
        <CountUp value={value} style={{ fontSize: font.xl, fontWeight: "800", color: A.text }} />
      ) : (
        <Text style={{ fontSize: font.xl, fontWeight: "800", color: A.text }} numberOfLines={1}>
          {valueText}
        </Text>
      )}
      <Text style={{ fontSize: font.xs, color: A.muted }}>{label}</Text>
    </View>
  );
}
