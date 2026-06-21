import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { Redirect, useRouter } from "expo-router";
import { useEffect, useMemo, useState } from "react";
import { Pressable, RefreshControl, ScrollView, Text, View } from "react-native";
import { BookingCard, ListingCard } from "@/components/cards";
import { GrowingPlant } from "@/components/GrowingPlant";
import { Body, Card, EmptyState, ErrorView, LoadingView, Muted, SectionHeader } from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { categoryName, fmtMoney } from "@/lib/format";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { BookingApi, CatalogApi, DiscoveryApi } from "@/lib/services";
import { useTour, useTourTarget } from "@/lib/tour";
import type { Category, ListingType } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

/** Buy = find & book listings. Sell = manage your own listings & incoming work. */
type Context = "buy" | "sell";

// Reset each app launch — the welcome sprout plays only on the first home view.
let plantShownThisLaunch = false;

export default function HomeScreen() {
  const { hasRole } = useAuth();
  const isAdmin = hasRole("admin");
  const [context, setContext] = useState<Context>("buy");
  const [plant, setPlant] = useState(false);
  const { maybeStart } = useTour();

  // First arrival on home (after intro slides + login) kicks off the tour once,
  // and plays a one-time growing-seedling flourish. Admins skip the consumer home
  // entirely — they go straight to the admin console.
  useEffect(() => {
    if (isAdmin) return;
    maybeStart();
    if (!plantShownThisLaunch) {
      plantShownThisLaunch = true;
      setPlant(true);
    }
  }, [maybeStart, isAdmin]);

  if (isAdmin) return <Redirect href="/admin" />;

  return (
    <>
      <ScrollViewHost context={context} onContext={setContext}>
        {context === "buy" ? <BuyHome /> : <SellHome />}
      </ScrollViewHost>
      {plant && <GrowingPlant onDone={() => setPlant(false)} />}
    </>
  );
}

function ScrollViewHost({
  context,
  onContext,
  children,
}: {
  context: Context;
  onContext: (c: Context) => void;
  children: React.ReactNode;
}) {
  const t = useT();
  const toggleRef = useTourTarget("toggle");
  return (
    <ScrollView contentContainerStyle={{ padding: spacing.lg, paddingBottom: spacing.xxl }}>
      <Greeting subtitle={t("home.subtitle")} />
      <View ref={toggleRef}>
        <ContextToggle context={context} onChange={onContext} />
      </View>
      <View style={{ height: spacing.lg }} />
      {children}
    </ScrollView>
  );
}

function Greeting({ subtitle }: { subtitle: string }) {
  const { user } = useAuth();
  const t = useT();
  const hour = new Date().getHours();
  const part = hour < 12 ? t("home.goodMorning") : hour < 18 ? t("home.goodAfternoon") : t("home.goodEvening");
  const first = user?.name?.split(" ")[0] ?? t("home.there");
  return (
    <View style={{ gap: 2, marginBottom: spacing.lg }}>
      <Muted>{part},</Muted>
      <Text style={{ fontSize: font.xxl, fontWeight: "800", color: colors.foreground, letterSpacing: -0.5 }}>
        {first}
      </Text>
      <Muted>{subtitle}</Muted>
    </View>
  );
}

function ContextToggle({ context, onChange }: { context: Context; onChange: (c: Context) => void }) {
  const t = useT();
  const items: { value: Context; label: string; icon: keyof typeof Ionicons.glyphMap }[] = [
    { value: "buy", label: t("home.findAndBook"), icon: "cart-outline" },
    { value: "sell", label: t("home.sellAndRentOut"), icon: "pricetags-outline" },
  ];
  return (
    <View style={{ flexDirection: "row", backgroundColor: colors.borderSoft, borderRadius: radius.pill, padding: 4 }}>
      {items.map((it) => {
        const active = context === it.value;
        return (
          <Pressable
            key={it.value}
            onPress={() => onChange(it.value)}
            style={{
              flex: 1,
              flexDirection: "row",
              alignItems: "center",
              justifyContent: "center",
              gap: 6,
              paddingVertical: 9,
              borderRadius: radius.pill,
              backgroundColor: active ? colors.card : "transparent",
            }}
          >
            <Ionicons name={it.icon} size={16} color={active ? colors.primary : colors.muted} />
            <Text style={{ fontWeight: "700", fontSize: font.sm, color: active ? colors.primary : colors.muted }}>
              {it.label}
            </Text>
          </Pressable>
        );
      })}
    </View>
  );
}

// ---------------------------------------------------------------- Buy context
function BuyHome() {
  const router = useRouter();
  const t = useT();
  const { hasRole } = useAuth();
  const [categoryId, setCategoryId] = useState<number | null>(null);
  const orderRef = useTourTarget("order");
  const aiRef = useTourTarget("ai");

  const categories = useQuery({ queryKey: qk.categories(), queryFn: () => CatalogApi.categories() });

  // No geo filter here: a radius query hides listings without coordinates
  // (goods) and anything farther away. Show the whole marketplace, newest
  // first – identical to the web app; "near me" lives in Discover.
  const params = useMemo(
    () => ({
      category_id: categoryId ?? undefined,
      per_page: 20,
    }),
    [categoryId],
  );

  const listings = useQuery({
    queryKey: qk.listings(params),
    queryFn: () => DiscoveryApi.search(params),
  });

  return (
    <>
      <View ref={orderRef}>
        <Pressable onPress={() => router.push("/book")}>
          <Card style={{ flexDirection: "row", alignItems: "center", gap: spacing.md, backgroundColor: colors.primary, borderColor: colors.primary }}>
            <View style={{ width: 42, height: 42, borderRadius: 21, backgroundColor: "rgba(255,255,255,0.18)", alignItems: "center", justifyContent: "center" }}>
              <Ionicons name="add" size={26} color="#fff" />
            </View>
            <View style={{ flex: 1 }}>
              <Text style={{ color: "#fff", fontWeight: "700", fontSize: font.md }}>{t("home.placeAnOrder")}</Text>
              <Text style={{ color: "rgba(255,255,255,0.85)", fontSize: font.sm }}>{t("home.equipmentServicesSupplies")}</Text>
            </View>
            <Ionicons name="chevron-forward" size={20} color="rgba(255,255,255,0.85)" />
          </Card>
        </Pressable>
      </View>

      <View ref={aiRef} style={{ marginTop: spacing.md }}>
        <Pressable onPress={() => router.push("/ai")}>
          <Card style={{ flexDirection: "row", alignItems: "center", gap: spacing.md }}>
            <View style={{ width: 42, height: 42, borderRadius: 21, backgroundColor: colors.primarySoft, alignItems: "center", justifyContent: "center" }}>
              <Ionicons name="sparkles" size={22} color={colors.primary} />
            </View>
            <View style={{ flex: 1 }}>
              <Text style={{ color: colors.foreground, fontWeight: "700", fontSize: font.md }}>{t("ai.title")}</Text>
              <Text style={{ color: colors.muted, fontSize: font.sm }}>{t("ai.subtitle")}</Text>
            </View>
            <Ionicons name="chevron-forward" size={20} color={colors.muted} />
          </Card>
        </Pressable>
      </View>

      {hasRole("operator") && <OperatorJobsBanner />}

      <HowItWorks stepKeys={["home.buyStep1", "home.buyStep2", "home.buyStep3", "home.buyStep4"]} />

      <View style={{ height: spacing.lg }} />

      <SectionHeader>{t("home.browseByCategory")}</SectionHeader>
      {/* flexGrow/Shrink 0 + centered items: RN ScrollViews default to grow/shrink,
          which can balloon or clip the row and stretch pill chips into circles. */}
      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        style={{ flexGrow: 0, flexShrink: 0 }}
        contentContainerStyle={{ gap: spacing.sm, paddingVertical: 2, alignItems: "center" }}
      >
        <Chip label={t("common.all")} active={categoryId === null} onPress={() => setCategoryId(null)} />
        {categories.data?.map((c: Category) => (
          <Chip key={c.id} label={categoryName(c.name, c.slug)} active={categoryId === c.id} onPress={() => setCategoryId(c.id)} />
        ))}
      </ScrollView>

      <View style={{ height: spacing.lg }} />
      <SectionHeader action={<Pressable onPress={() => router.push("/(tabs)/discover")}><Text style={{ color: colors.primary, fontWeight: "600", fontSize: font.sm }}>{t("common.seeAll")}</Text></Pressable>}>
        {t("home.availableNow")}
      </SectionHeader>

      {listings.isLoading ? (
        <View style={{ height: 200 }}>
          <LoadingView />
        </View>
      ) : listings.isError ? (
        <ErrorView message={(listings.error as Error).message} onRetry={() => listings.refetch()} />
      ) : !listings.data?.data.length ? (
        <EmptyState icon="cube-outline" title={t("home.nothingAvailable")} message={t("home.tryDifferentCategory")} />
      ) : (
        <View style={{ gap: spacing.md }}>
          {listings.data.data.map((l) => (
            <ListingCard key={l.id} listing={l} onPress={() => router.push(`/listing/${l.id}`)} />
          ))}
        </View>
      )}
    </>
  );
}

function OperatorJobsBanner() {
  const router = useRouter();
  const t = useT();
  const jobs = useQuery({
    queryKey: qk.bookings({ role: "operator" }),
    queryFn: () => BookingApi.list({ role: "operator" }),
  });
  const active = (jobs.data?.data ?? []).filter((b) => !["completed", "cancelled", "declined"].includes(b.status));
  if (!active.length) return null;
  return (
    <Pressable onPress={() => router.push("/(tabs)/bookings")} style={{ marginTop: spacing.md }}>
      <Card style={{ flexDirection: "row", alignItems: "center", gap: spacing.md, backgroundColor: colors.accentSoft, borderColor: colors.accentSoft }}>
        <Ionicons name="briefcase-outline" size={22} color={colors.accent} />
        <View style={{ flex: 1 }}>
          <Text style={{ fontWeight: "700", color: colors.foreground }}>{t(active.length > 1 ? "home.activeJobMany" : "home.activeJobOne", { count: active.length })}</Text>
          <Muted>{t("home.tapToViewWork")}</Muted>
        </View>
        <Ionicons name="chevron-forward" size={18} color={colors.muted} />
      </Card>
    </Pressable>
  );
}

// ---------------------------------------------------------------- Sell context
function SellHome() {
  const router = useRouter();
  const t = useT();
  const bookings = useQuery({
    queryKey: qk.bookings({ role: "provider" }),
    queryFn: () => BookingApi.list({ role: "provider" }),
  });

  const all = bookings.data?.data ?? [];
  const pending = all.filter((b) => b.status === "pending");
  const active = all.filter((b) => b.status === "accepted" || b.status === "in_progress" || b.status === "scheduled");
  const earnings = all
    .filter((b) => b.status === "completed")
    .reduce((sum, b) => sum + (b.final_price ?? 0), 0);

  if (bookings.isLoading) return <View style={{ height: 200 }}><LoadingView /></View>;

  return (
    <ScrollView
      refreshControl={<RefreshControl refreshing={bookings.isRefetching} onRefresh={() => bookings.refetch()} />}
    >
      <View style={{ flexDirection: "row", gap: spacing.md }}>
        <StatCard icon="hourglass-outline" label={t("home.pending")} value={String(pending.length)} tone={colors.accent} />
        <StatCard icon="flash-outline" label={t("home.active")} value={String(active.length)} tone={colors.info} />
        <StatCard icon="cash-outline" label={t("home.earned")} value={fmtMoney(earnings)} tone={colors.primary} />
      </View>

      <View style={{ height: spacing.lg }} />

      <Pressable onPress={() => router.push("/requests")}>
        <Card style={{ flexDirection: "row", alignItems: "center", gap: spacing.md, backgroundColor: colors.primary, borderColor: colors.primary }}>
          <View style={{ width: 42, height: 42, borderRadius: 21, backgroundColor: "rgba(255,255,255,0.18)", alignItems: "center", justifyContent: "center" }}>
            <Ionicons name="megaphone-outline" size={22} color="#fff" />
          </View>
          <View style={{ flex: 1 }}>
            <Text style={{ color: "#fff", fontWeight: "700", fontSize: font.md }}>{t("home.nearbyRequests")}</Text>
            <Text style={{ color: "rgba(255,255,255,0.85)", fontSize: font.sm }}>{t("home.nearbyRequestsHint")}</Text>
          </View>
          <Ionicons name="chevron-forward" size={20} color="rgba(255,255,255,0.85)" />
        </Card>
      </Pressable>

      <HowItWorks stepKeys={["home.sellStep1", "home.sellStep2", "home.sellStep3", "home.sellStep4"]} />

      <View style={{ height: spacing.xl }} />

      <SectionHeader action={<Pressable onPress={() => router.push("/(tabs)/listings")}><Text style={{ color: colors.primary, fontWeight: "600", fontSize: font.sm }}>{t("home.myListings")}</Text></Pressable>}>
        {t("home.needsYourAction")}
      </SectionHeader>
      {pending.length === 0 ? (
        <Card>
          <Body style={{ color: colors.muted }}>{t("home.noPendingRequests")}</Body>
        </Card>
      ) : (
        <View style={{ gap: spacing.md }}>
          {pending.map((b) => (
            <BookingCard key={b.id} booking={b} perspective="provider" onPress={() => router.push(`/booking/${b.id}`)} />
          ))}
        </View>
      )}

      {active.length > 0 && (
        <>
          <View style={{ height: spacing.xl }} />
          <SectionHeader>{t("home.inProgress")}</SectionHeader>
          <View style={{ gap: spacing.md }}>
            {active.map((b) => (
              <BookingCard key={b.id} booking={b} perspective="provider" onPress={() => router.push(`/booking/${b.id}`)} />
            ))}
          </View>
        </>
      )}
    </ScrollView>
  );
}

/** Four-step explainer so new users understand the order → agree-price → work → pay flow. */
function HowItWorks({ stepKeys }: { stepKeys: string[] }) {
  const t = useT();
  return (
    <Card style={{ marginTop: spacing.md, gap: spacing.sm, padding: spacing.md }}>
      <Text style={{ fontSize: font.sm, fontWeight: "800", color: colors.foreground }}>{t("home.howItWorks")}</Text>
      {stepKeys.map((key, i) => (
        <View key={key} style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
          <View style={{ width: 20, height: 20, borderRadius: 10, backgroundColor: colors.primarySoft, alignItems: "center", justifyContent: "center" }}>
            <Text style={{ fontSize: font.xs, fontWeight: "800", color: colors.primary }}>{i + 1}</Text>
          </View>
          <Text style={{ flex: 1, fontSize: font.sm, color: colors.muted }}>{t(key)}</Text>
        </View>
      ))}
    </Card>
  );
}

function StatCard({ icon, label, value, tone }: { icon: keyof typeof Ionicons.glyphMap; label: string; value: string; tone: string }) {
  return (
    <Card style={{ flex: 1, gap: 6, padding: spacing.md }}>
      <Ionicons name={icon} size={20} color={tone} />
      <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground }} numberOfLines={1}>
        {value}
      </Text>
      <Text style={{ fontSize: font.xs, color: colors.muted }}>{label}</Text>
    </Card>
  );
}

function Chip({ label, active, onPress }: { label: string; active: boolean; onPress: () => void }) {
  return (
    <Pressable
      onPress={onPress}
      style={{
        backgroundColor: active ? colors.primary : colors.card,
        borderWidth: 1,
        borderColor: active ? colors.primary : colors.border,
        borderRadius: radius.pill,
        paddingVertical: 8,
        paddingHorizontal: 16,
      }}
    >
      <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>{label}</Text>
    </Pressable>
  );
}
