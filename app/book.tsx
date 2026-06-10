import { Ionicons } from "@expo/vector-icons";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useLocalSearchParams, useRouter } from "expo-router";
import { useMemo, useState } from "react";
import { KeyboardAvoidingView, Platform, Pressable, ScrollView, Text, View } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { priceLabel } from "@/components/cards";
import { MapPicker, type PointResult } from "@/components/MapPicker";
import { Body, Button, Card, Field, LoadingView, Muted, SectionHeader } from "@/components/ui";
import { ApiError } from "@/lib/api";
import { fmtMoney, fmtWeekday } from "@/lib/format";
import { useT, type Translator } from "@/lib/locale";
import { qk } from "@/lib/query";
import { BookingApi, CatalogApi, DiscoveryApi, FarmApi } from "@/lib/services";
import type { Category, Farm, Listing, ListingType } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

const TYPE_LABEL_KEY: Record<Listing["type"], string> = {
  rental: "listing.typeRental",
  service: "listing.typeService",
  goods: "listing.typeGoods",
};

/** Quick date presets so we don't need a native date picker dependency. */
function presetDates(t: Translator) {
  const now = Date.now();
  const mk = (daysAhead: number, hour: number, label: string) => {
    const d = new Date(now + daysAhead * 86_400_000);
    d.setHours(hour, 0, 0, 0);
    return { iso: d.toISOString(), label, sub: fmtWeekday(d) };
  };
  return [
    mk(1, 8, t("book.tomorrow")),
    mk(2, 8, t("book.inDays", { n: 2 })),
    mk(3, 8, t("book.inDays", { n: 3 })),
    mk(7, 8, t("book.nextWeek")),
  ];
}

/** Two ways to place an order: book an existing listing, or post an open request. */
type Mode = "listing" | "request";

export default function BookScreen() {
  const params = useLocalSearchParams<{ listing_id?: string }>();
  const presetListingId = params.listing_id ? Number(params.listing_id) : null;
  // A preselected listing forces the listing flow.
  const [mode, setMode] = useState<Mode>("listing");

  if (presetListingId != null) {
    return <BookListing presetListingId={presetListingId} />;
  }
  return (
    <View style={{ flex: 1 }}>
      <View style={{ padding: spacing.lg, paddingBottom: 0 }}>
        <ModeToggle mode={mode} onChange={setMode} />
      </View>
      {mode === "listing" ? <BookListing presetListingId={null} /> : <PostRequest />}
    </View>
  );
}

function ModeToggle({ mode, onChange }: { mode: Mode; onChange: (m: Mode) => void }) {
  const t = useT();
  const items: { value: Mode; label: string; icon: keyof typeof Ionicons.glyphMap }[] = [
    { value: "listing", label: t("book.modeBookListing"), icon: "pricetag-outline" },
    { value: "request", label: t("book.modePostRequest"), icon: "megaphone-outline" },
  ];
  return (
    <View style={{ flexDirection: "row", backgroundColor: colors.borderSoft, borderRadius: radius.pill, padding: 4 }}>
      {items.map((it) => {
        const active = mode === it.value;
        return (
          <Pressable
            key={it.value}
            onPress={() => onChange(it.value)}
            style={{ flex: 1, flexDirection: "row", alignItems: "center", justifyContent: "center", gap: 6, paddingVertical: 9, borderRadius: radius.pill, backgroundColor: active ? colors.card : "transparent" }}
          >
            <Ionicons name={it.icon} size={16} color={active ? colors.primary : colors.muted} />
            <Text style={{ fontWeight: "700", fontSize: font.sm, color: active ? colors.primary : colors.muted }}>{it.label}</Text>
          </Pressable>
        );
      })}
    </View>
  );
}

// ---------------------------------------------------------------- Book a listing (existing flow)
function BookListing({ presetListingId }: { presetListingId: number | null }) {
  const router = useRouter();
  const t = useT();
  const qc = useQueryClient();
  const insets = useSafeAreaInsets();

  // When no listing was preselected, let the user browse and pick one.
  const browse = useQuery({
    queryKey: qk.listings({ per_page: 30 }),
    queryFn: () => DiscoveryApi.search({ per_page: 30 }),
    enabled: presetListingId == null,
  });
  const preListing = useQuery({
    queryKey: qk.listing(presetListingId ?? -1),
    queryFn: () => DiscoveryApi.get(presetListingId!),
    enabled: presetListingId != null,
  });

  const farms = useQuery({ queryKey: qk.farms, queryFn: FarmApi.list });
  const dates = useMemo(() => presetDates(t), [t]);

  const [pickedListingId, setPickedListingId] = useState<number | null>(presetListingId);
  const listing: Listing | undefined =
    preListing.data ?? browse.data?.data.find((l) => l.id === pickedListingId);

  const [farmId, setFarmId] = useState<number | null>(null);
  const [scheduledFor, setScheduledFor] = useState<string>(dates[0].iso);
  const [quantity, setQuantity] = useState("1");
  const [hectares, setHectares] = useState("");
  const [notes, setNotes] = useState("");
  const [error, setError] = useState<string | null>(null);

  const isGoods = listing?.type === "goods";
  const effectiveFarmId = farmId ?? farms.data?.[0]?.id ?? null;

  const estimate = useMemo(() => {
    if (!listing?.price) return null;
    if (isGoods) {
      const q = parseFloat(quantity);
      return q > 0 ? listing.price * q : null;
    }
    if (listing.price_unit === "per_hectare") {
      const ha = parseFloat(hectares);
      return ha > 0 ? listing.price * ha : null;
    }
    return listing.price;
  }, [listing, isGoods, quantity, hectares]);

  const mutation = useMutation({
    mutationFn: () =>
      BookingApi.create({
        listing_id: listing!.id,
        farm_id: isGoods ? null : effectiveFarmId,
        scheduled_for: isGoods ? null : scheduledFor,
        quantity: isGoods ? parseFloat(quantity) || 1 : null,
        estimated_hectares: !isGoods && hectares ? parseFloat(hectares) : null,
        notes: notes || null,
      }),
    onSuccess: (booking) => {
      qc.invalidateQueries({ queryKey: ["bookings"] });
      router.replace(`/booking/${booking.id}`);
    },
    onError: (e) => {
      if (e instanceof ApiError) {
        setError(e.errors ? Object.values(e.errors)[0]?.[0] ?? e.message : e.message);
      } else {
        setError(t("book.couldNotPlaceOrder"));
      }
    },
  });

  function submit() {
    setError(null);
    if (!listing) return setError(t("book.pickListingFirst"));
    if (isGoods) {
      if (!(parseFloat(quantity) > 0)) return setError(t("book.enterQuantity"));
    } else if (!effectiveFarmId) {
      return setError(t("book.addFarmFirst"));
    }
    mutation.mutate();
  }

  if ((presetListingId != null && preListing.isLoading) || farms.isLoading) return <LoadingView />;

  return (
    <KeyboardAvoidingView style={{ flex: 1 }} behavior={Platform.OS === "ios" ? "padding" : undefined}>
      <ScrollView contentContainerStyle={{ padding: spacing.lg, paddingBottom: insets.bottom + 120, gap: spacing.lg }} keyboardShouldPersistTaps="handled">
        {/* Listing picker / preselected */}
        {presetListingId != null ? (
          listing && <SelectedListing listing={listing} />
        ) : (
          <View>
            <SectionHeader>{t("book.whatDoYouNeed")}</SectionHeader>
            {browse.isLoading ? (
              <View style={{ height: 120 }}><LoadingView /></View>
            ) : !browse.data?.data.length ? (
              <Card><Body style={{ color: colors.muted }}>{t("book.noListingsAvailable")}</Body></Card>
            ) : (
              <View style={{ gap: spacing.sm }}>
                {browse.data.data.map((l) => (
                  <SelectRow
                    key={l.id}
                    active={pickedListingId === l.id}
                    title={l.title}
                    subtitle={`${l.category?.name ?? t(TYPE_LABEL_KEY[l.type])} · ${priceLabel(l, t)}`}
                    icon="pricetag-outline"
                    onPress={() => setPickedListingId(l.id)}
                  />
                ))}
              </View>
            )}
          </View>
        )}

        {listing && isGoods && (
          <Field
            label={`${t("book.quantity")}${listing.unit ? ` (${listing.unit})` : ""}`}
            placeholder={t("book.quantityPlaceholder")}
            keyboardType="decimal-pad"
            value={quantity}
            onChangeText={setQuantity}
            hint={listing.quantity_available != null ? `${listing.quantity_available} ${t("book.available")}` : undefined}
          />
        )}

        {listing && !isGoods && (
          <>
            <View>
              <SectionHeader>{t("book.whichFarm")}</SectionHeader>
              {farms.data?.length ? (
                <View style={{ gap: spacing.sm }}>
                  {farms.data.map((f: Farm) => (
                    <SelectRow
                      key={f.id}
                      active={effectiveFarmId === f.id}
                      title={f.name}
                      subtitle={[f.size_hectares != null ? `${f.size_hectares} ${t("common.ha")}` : null, f.region ?? f.address ?? t("book.locationSet")].filter(Boolean).join(" · ")}
                      icon="map-outline"
                      onPress={() => setFarmId(f.id)}
                    />
                  ))}
                </View>
              ) : (
                <Card style={{ gap: spacing.md }}>
                  <Body style={{ color: colors.muted }}>{t("book.noFarmsYet")}</Body>
                  <Button title={t("book.addAFarm")} icon="add" variant="outline" onPress={() => router.push("/farm/new")} />
                </Card>
              )}
            </View>

            <View>
              <SectionHeader>{t("book.when")}</SectionHeader>
              <View style={{ gap: spacing.sm }}>
                {dates.map((d) => (
                  <SelectRow
                    key={d.iso}
                    active={scheduledFor === d.iso}
                    title={d.label}
                    subtitle={`${d.sub} · 08:00`}
                    icon="calendar-outline"
                    onPress={() => setScheduledFor(d.iso)}
                  />
                ))}
              </View>
            </View>

            {listing.price_unit === "per_hectare" && (
              <Field
                label={t("book.estimatedSize")}
                placeholder={t("book.estimatedSizePlaceholder")}
                keyboardType="decimal-pad"
                value={hectares}
                onChangeText={setHectares}
                hint={t("book.estimatedSizeHint")}
              />
            )}
          </>
        )}

        {listing && (
          <Field label={t("book.notesForProvider")} placeholder={t("book.notesPlaceholder")} value={notes} onChangeText={setNotes} multiline style={{ minHeight: 80, textAlignVertical: "top" }} />
        )}

        {estimate != null && (
          <Card style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between", backgroundColor: colors.primarySoft, borderColor: colors.primarySoft }}>
            <View>
              <Muted>{t("book.estimatedTotal")}</Muted>
              <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.primary }}>{fmtMoney(estimate, listing?.currency)}</Text>
            </View>
            <Ionicons name="cash-outline" size={28} color={colors.primary} />
          </Card>
        )}

        {error && <Text style={{ color: colors.danger, fontSize: font.sm }}>{error}</Text>}
      </ScrollView>

      <BottomBar>
        <Button
          title={isGoods ? t("book.placeOrder") : t("book.sendRequest")}
          icon={isGoods ? "cart" : "paper-plane"}
          full
          disabled={!listing}
          loading={mutation.isPending}
          onPress={submit}
        />
      </BottomBar>
    </KeyboardAvoidingView>
  );
}

// ---------------------------------------------------------------- Post an open request
function PostRequest() {
  const router = useRouter();
  const t = useT();
  const qc = useQueryClient();
  const insets = useSafeAreaInsets();

  const categories = useQuery({ queryKey: qk.categories(), queryFn: () => CatalogApi.categories() });
  const farms = useQuery({ queryKey: qk.farms, queryFn: FarmApi.list });
  const dates = useMemo(() => presetDates(t), [t]);

  const [categoryId, setCategoryId] = useState<number | null>(null);
  const [locKind, setLocKind] = useState<"farm" | "point">("farm");
  const [farmId, setFarmId] = useState<number | null>(null);
  const [point, setPoint] = useState<PointResult | null>(null);
  const [scheduledFor, setScheduledFor] = useState<string>(dates[0].iso);
  const [quantity, setQuantity] = useState("1");
  const [notes, setNotes] = useState("");
  const [error, setError] = useState<string | null>(null);

  const category: Category | undefined = categories.data?.find((c) => c.id === categoryId);
  const type: ListingType | undefined = category?.type;
  const isGoods = type === "goods";
  const effectiveFarmId = farmId ?? farms.data?.[0]?.id ?? null;

  // Default the map center on the first farm, else Azerbaijan.
  const center = useMemo<[number, number]>(() => {
    const f = farms.data?.[0];
    if (f) return [Number(f.longitude), Number(f.latitude)];
    return [47.5769, 40.1431];
  }, [farms.data]);

  const mutation = useMutation({
    mutationFn: () =>
      BookingApi.create({
        category_id: categoryId,
        farm_id: locKind === "farm" ? effectiveFarmId : null,
        location_lat: locKind === "point" ? point?.lat ?? null : null,
        location_lng: locKind === "point" ? point?.lng ?? null : null,
        scheduled_for: isGoods ? null : scheduledFor,
        quantity: isGoods ? parseFloat(quantity) || 1 : null,
        notes: notes || null,
      }),
    onSuccess: (booking) => {
      qc.invalidateQueries({ queryKey: ["bookings"] });
      qc.invalidateQueries({ queryKey: ["open-requests"] });
      router.replace(`/booking/${booking.id}`);
    },
    onError: (e) => {
      if (e instanceof ApiError) {
        setError(e.errors ? Object.values(e.errors)[0]?.[0] ?? e.message : e.message);
      } else {
        setError(t("book.couldNotPostRequest"));
      }
    },
  });

  function submit() {
    setError(null);
    if (!categoryId) return setError(t("book.pickCategoryFirst"));
    if (locKind === "farm" && !effectiveFarmId) return setError(t("book.pickLocationFirst"));
    if (locKind === "point" && !point) return setError(t("book.pickLocationFirst"));
    if (isGoods && !(parseFloat(quantity) > 0)) return setError(t("book.enterQuantity"));
    mutation.mutate();
  }

  if (categories.isLoading || farms.isLoading) return <LoadingView />;

  return (
    <KeyboardAvoidingView style={{ flex: 1 }} behavior={Platform.OS === "ios" ? "padding" : undefined}>
      <ScrollView contentContainerStyle={{ padding: spacing.lg, paddingBottom: insets.bottom + 120, gap: spacing.lg }} keyboardShouldPersistTaps="handled">
        <Card style={{ flexDirection: "row", alignItems: "center", gap: spacing.md, backgroundColor: colors.primarySoft, borderColor: colors.primarySoft }}>
          <Ionicons name="megaphone-outline" size={22} color={colors.primary} />
          <Body style={{ flex: 1, color: colors.primary }}>{t("book.postRequestHint")}</Body>
        </Card>

        {/* Category */}
        <View>
          <SectionHeader>{t("book.chooseCategory")}</SectionHeader>
          <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
            {categories.data?.map((c) => {
              const active = categoryId === c.id;
              return (
                <Pressable
                  key={c.id}
                  onPress={() => setCategoryId(c.id)}
                  style={{ backgroundColor: active ? colors.primary : colors.card, borderWidth: 1, borderColor: active ? colors.primary : colors.border, borderRadius: radius.pill, paddingVertical: 8, paddingHorizontal: 16 }}
                >
                  <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>{c.name}</Text>
                </Pressable>
              );
            })}
          </View>
        </View>

        {/* Location */}
        <View>
          <SectionHeader>{t("book.locationLabel")}</SectionHeader>
          <View style={{ flexDirection: "row", gap: spacing.sm, marginBottom: spacing.sm }}>
            <Pressable onPress={() => setLocKind("farm")} style={chipStyle(locKind === "farm")}>
              <Ionicons name="map-outline" size={15} color={locKind === "farm" ? "#fff" : colors.muted} />
              <Text style={{ color: locKind === "farm" ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>{t("book.useMyFarm")}</Text>
            </Pressable>
            <Pressable onPress={() => setLocKind("point")} style={chipStyle(locKind === "point")}>
              <Ionicons name="location-outline" size={15} color={locKind === "point" ? "#fff" : colors.muted} />
              <Text style={{ color: locKind === "point" ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>{t("book.dropPin")}</Text>
            </Pressable>
          </View>

          {locKind === "farm" ? (
            farms.data?.length ? (
              <View style={{ gap: spacing.sm }}>
                {farms.data.map((f: Farm) => (
                  <SelectRow
                    key={f.id}
                    active={effectiveFarmId === f.id}
                    title={f.name}
                    subtitle={`${f.size_hectares} ${t("common.ha")} · ${f.region ?? f.address ?? t("book.locationSet")}`}
                    icon="map-outline"
                    onPress={() => setFarmId(f.id)}
                  />
                ))}
              </View>
            ) : (
              <Card style={{ gap: spacing.md }}>
                <Body style={{ color: colors.muted }}>{t("book.noFarmsYet")}</Body>
                <Button title={t("book.addAFarm")} icon="add" variant="outline" onPress={() => router.push("/farm/new")} />
              </Card>
            )
          ) : (
            <View style={{ gap: spacing.sm }}>
              <Muted>{t("map.pickLocationHint")}</Muted>
              <MapPicker mode="point" center={center} onChange={setPoint} initialPoint={point} style={{ height: 300 }} />
              {point && (
                <Muted>{t("map.locationSelected")}: {point.lat.toFixed(4)}, {point.lng.toFixed(4)}</Muted>
              )}
            </View>
          )}
        </View>

        {/* Schedule (rental/service) or quantity (goods) */}
        {category && (
          isGoods ? (
            <Field
              label={t("book.quantity")}
              placeholder={t("book.quantityPlaceholder")}
              keyboardType="decimal-pad"
              value={quantity}
              onChangeText={setQuantity}
            />
          ) : (
            <View>
              <SectionHeader>{t("book.when")}</SectionHeader>
              <View style={{ gap: spacing.sm }}>
                {dates.map((d) => (
                  <SelectRow
                    key={d.iso}
                    active={scheduledFor === d.iso}
                    title={d.label}
                    subtitle={`${d.sub} · 08:00`}
                    icon="calendar-outline"
                    onPress={() => setScheduledFor(d.iso)}
                  />
                ))}
              </View>
            </View>
          )
        )}

        <Field label={t("book.notesForProvider")} placeholder={t("book.notesPlaceholder")} value={notes} onChangeText={setNotes} multiline style={{ minHeight: 80, textAlignVertical: "top" }} />

        {error && <Text style={{ color: colors.danger, fontSize: font.sm }}>{error}</Text>}
      </ScrollView>

      <BottomBar>
        <Button
          title={t("book.postRequest")}
          icon="megaphone"
          full
          disabled={!categoryId}
          loading={mutation.isPending}
          onPress={submit}
        />
      </BottomBar>
    </KeyboardAvoidingView>
  );
}

function chipStyle(active: boolean) {
  return {
    flexDirection: "row" as const,
    alignItems: "center" as const,
    gap: 6,
    backgroundColor: active ? colors.primary : colors.card,
    borderWidth: 1,
    borderColor: active ? colors.primary : colors.border,
    borderRadius: radius.pill,
    paddingVertical: 8,
    paddingHorizontal: 14,
  };
}

function BottomBar({ children }: { children: React.ReactNode }) {
  const insets = useSafeAreaInsets();
  return (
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
      {children}
    </View>
  );
}

function SelectedListing({ listing }: { listing: Listing }) {
  const t = useT();
  return (
    <Card style={{ flexDirection: "row", alignItems: "center", gap: spacing.md }}>
      <View style={{ width: 40, height: 40, borderRadius: 20, backgroundColor: colors.primarySoft, alignItems: "center", justifyContent: "center" }}>
        <Ionicons name="pricetag" size={20} color={colors.primary} />
      </View>
      <View style={{ flex: 1 }}>
        <Muted>{listing.type === "goods" ? t("book.ordering") : t("book.requesting")}</Muted>
        <Text style={{ fontSize: font.base, fontWeight: "700", color: colors.foreground }}>{listing.title}</Text>
      </View>
    </Card>
  );
}

function SelectRow({
  active,
  title,
  subtitle,
  icon,
  onPress,
}: {
  active: boolean;
  title: string;
  subtitle: string;
  icon: keyof typeof Ionicons.glyphMap;
  onPress: () => void;
}) {
  return (
    <Pressable
      onPress={onPress}
      style={{
        flexDirection: "row",
        alignItems: "center",
        gap: spacing.md,
        backgroundColor: colors.card,
        borderWidth: 1.5,
        borderColor: active ? colors.primary : colors.border,
        borderRadius: radius.md,
        padding: spacing.md,
      }}
    >
      <Ionicons name={icon} size={20} color={active ? colors.primary : colors.muted} />
      <View style={{ flex: 1 }}>
        <Text style={{ fontSize: font.base, fontWeight: "600", color: colors.foreground }}>{title}</Text>
        <Text style={{ fontSize: font.xs, color: colors.muted }}>{subtitle}</Text>
      </View>
      <Ionicons name={active ? "radio-button-on" : "radio-button-off"} size={20} color={active ? colors.primary : colors.mutedSoft} />
    </Pressable>
  );
}
