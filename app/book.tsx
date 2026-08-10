import { Ionicons } from "@expo/vector-icons";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useLocalSearchParams, useRouter } from "expo-router";
import { useEffect, useMemo, useState } from "react";
import { Pressable, ScrollView, Text, View } from "react-native";
import { KeyboardAwareScroll } from "@/components/KeyboardAwareScroll";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { ListingCard } from "@/components/cards";
import { MapPicker, type PointResult } from "@/components/MapPicker";
import { StepDots, StepPane, StepTitle, SummaryRow, WizardBar } from "@/components/Stepper";
import { Body, Button, Card, Field, LoadingView, Muted, SectionHeader } from "@/components/ui";
import { WhenPicker } from "@/components/WhenPicker";
import { ApiError } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { categoryName, fmtMoney, fmtWhenSummary } from "@/lib/format";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { BookingApi, CatalogApi, DiscoveryApi, FarmApi } from "@/lib/services";
import type { Category, Farm, Listing, ListingType } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

/** Sensible default schedule: tomorrow at 08:00, adjustable in the WhenPicker. */
function defaultWhen(): Date {
  const d = new Date();
  d.setDate(d.getDate() + 1);
  d.setHours(8, 0, 0, 0);
  return d;
}

/** Two ways to place an order: book an existing listing, or post an open request. */
type Mode = "listing" | "request";

export default function BookScreen() {
  const t = useT();
  const { user } = useAuth();
  const params = useLocalSearchParams<{ listing_id?: string; mode?: string }>();
  const presetListingId = params.listing_id ? Number(params.listing_id) : null;
  // A preselected listing forces the listing flow; the services sheet's "post a
  // request" row deep-links straight into the request form via ?mode=request.
  const [mode, setMode] = useState<Mode>(params.mode === "request" ? "request" : "listing");

  // Admins can browse but not order (also enforced server-side).
  if (user?.roles?.includes("admin")) {
    return (
      <View style={{ flex: 1, justifyContent: "center", alignItems: "center", padding: spacing.xl }}>
        <Text style={{ fontSize: font.base, color: colors.muted, textAlign: "center" }}>
          {t("book.adminBrowseOnly")}
        </Text>
      </View>
    );
  }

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

// ---------------------------------------------------------------- Book a listing
// A 3-step wizard: 1) pick what you need, 2) the details for it, 3) confirm.
// One decision per screen; picking a listing advances automatically.
function BookListing({ presetListingId }: { presetListingId: number | null }) {
  const router = useRouter();
  const t = useT();
  const qc = useQueryClient();
  const insets = useSafeAreaInsets();

  // When no listing was preselected, let the user browse and pick one (step 1).
  const browse = useQuery({
    queryKey: qk.listings({ per_page: 50 }),
    queryFn: () => DiscoveryApi.search({ per_page: 50 }),
    enabled: presetListingId == null,
  });
  const preListing = useQuery({
    queryKey: qk.listing(presetListingId ?? -1),
    queryFn: () => DiscoveryApi.get(presetListingId!),
    enabled: presetListingId != null,
  });

  const farms = useQuery({ queryKey: qk.farms, queryFn: FarmApi.list });
  const categories = useQuery({
    queryKey: qk.categories(),
    queryFn: () => CatalogApi.categories(),
    enabled: presetListingId == null,
  });

  // A preselected listing (from a listing page) skips the picker step.
  const firstStep = presetListingId != null ? 2 : 1;
  const [step, setStep] = useState(firstStep);

  const [pickedListingId, setPickedListingId] = useState<number | null>(presetListingId);
  // Picker filters: free-text search + category chips over the browse results.
  const [search, setSearch] = useState("");
  const [pickCategoryId, setPickCategoryId] = useState<number | null>(null);
  const listing: Listing | undefined =
    preListing.data ?? browse.data?.data.find((l) => l.id === pickedListingId);

  // Listings attach to leaf categories now, so a root chip must match its
  // whole subtree, not just an exact id.
  const pickSubtree = useMemo(() => {
    if (pickCategoryId === null) return null;
    const find = (nodes: Category[]): Category | null => {
      for (const n of nodes) {
        if (n.id === pickCategoryId) return n;
        const hit = n.children?.length ? find(n.children) : null;
        if (hit) return hit;
      }
      return null;
    };
    const ids = new Set<number>();
    const collect = (n: Category) => {
      ids.add(n.id);
      n.children?.forEach(collect);
    };
    const node = find(categories.data ?? []);
    if (node) collect(node);
    else ids.add(pickCategoryId);
    return ids;
  }, [categories.data, pickCategoryId]);

  const browseResults = useMemo(() => {
    const all = browse.data?.data ?? [];
    const q = search.trim().toLowerCase();
    return all.filter(
      (l) =>
        // Imported partner listings are referral-only; the server rejects a
        // booking against them, so they never belong in the picker.
        !l.is_external &&
        (pickSubtree === null || (l.category != null && pickSubtree.has(l.category.id))) &&
        (!q || l.title.toLowerCase().includes(q)),
    );
  }, [browse.data, search, pickSubtree]);

  const [farmId, setFarmId] = useState<number | null>(null);
  const [when, setWhen] = useState<Date>(defaultWhen);
  const [quantity, setQuantity] = useState("1");
  const [hectares, setHectares] = useState("");
  // Goods: how the goods reach the buyer. Pickup is free; seller delivery
  // carries a fee the seller proposes (agreed like the price).
  const [delivery, setDelivery] = useState<"pickup" | "seller_delivery">("pickup");
  const [notes, setNotes] = useState("");
  const [error, setError] = useState<string | null>(null);

  const isGoods = listing?.type === "goods";
  const effectiveFarmId = farmId ?? farms.data?.[0]?.id ?? null;
  const selectedFarm = farms.data?.find((f: Farm) => f.id === effectiveFarmId);
  const needsFarm = listing != null && (!isGoods || delivery === "seller_delivery");

  // The farm already knows its area – prefill so the estimate (and the quote
  // the provider sees) is based on real hectares, not a guess.
  useEffect(() => {
    if (selectedFarm?.size_hectares != null) {
      setHectares((prev) => (prev ? prev : String(selectedFarm.size_hectares)));
    }
  }, [selectedFarm?.id, selectedFarm?.size_hectares]);

  const hectaresPrefilled =
    selectedFarm?.size_hectares != null && hectares === String(selectedFarm.size_hectares);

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
        // Seller delivery needs a destination – the buyer's farm.
        farm_id: isGoods ? (delivery === "seller_delivery" ? effectiveFarmId : null) : effectiveFarmId,
        scheduled_for: isGoods ? null : when.toISOString(),
        quantity: isGoods ? parseFloat(quantity) || 1 : null,
        delivery_method: isGoods ? delivery : null,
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

  function pickListing(id: number) {
    setPickedListingId(id);
    setError(null);
    setStep(2);
  }

  function validateDetails(): string | null {
    if (!listing) return t("book.pickListingFirst");
    if (isGoods) {
      if (!(parseFloat(quantity) > 0)) return t("book.enterQuantity");
      if (delivery === "seller_delivery" && !effectiveFarmId) return t("book.addFarmFirst");
    } else if (!effectiveFarmId) {
      return t("book.addFarmFirst");
    }
    return null;
  }

  function next() {
    setError(null);
    if (step === 1) {
      if (!listing) return setError(t("book.pickListingFirst"));
      return setStep(2);
    }
    if (step === 2) {
      const problem = validateDetails();
      if (problem) return setError(problem);
      return setStep(3);
    }
    const problem = validateDetails();
    if (problem) return setError(problem);
    mutation.mutate();
  }

  function back() {
    setError(null);
    setStep((s) => Math.max(firstStep, s - 1));
  }

  if ((presetListingId != null && preListing.isLoading) || farms.isLoading) return <LoadingView />;

  const deliveryLabel =
    delivery === "pickup" ? t("booking.deliveryPickup") : t("booking.deliverySeller");

  return (
    <View style={{ flex: 1 }}>
      <StepDots step={step} total={3} />
      <KeyboardAwareScroll contentContainerStyle={{ padding: spacing.lg, paddingTop: spacing.sm, paddingBottom: insets.bottom + 130, gap: spacing.lg }} bottomClearance={130}>
        {step === 1 && (
          <StepPane key="step1">
            <StepTitle>{t("book.whatDoYouNeed")}</StepTitle>

            {/* Search + category chips over the marketplace, like Discover */}
            <View style={{ gap: spacing.sm }}>
              <Field
                placeholder={t("discover.searchPlaceholder")}
                value={search}
                onChangeText={setSearch}
                autoCapitalize="none"
              />
              <ScrollView
                horizontal
                showsHorizontalScrollIndicator={false}
                style={{ flexGrow: 0, flexShrink: 0 }}
                contentContainerStyle={{ gap: spacing.sm, alignItems: "center" }}
              >
                <CategoryChip
                  label={t("common.all")}
                  active={pickCategoryId === null}
                  onPress={() => setPickCategoryId(null)}
                />
                {categories.data?.map((c) => (
                  <CategoryChip
                    key={c.id}
                    label={categoryName(c.name, c.slug)}
                    active={pickCategoryId === c.id}
                    onPress={() => setPickCategoryId(c.id)}
                  />
                ))}
              </ScrollView>

              {browse.isLoading ? (
                <View style={{ height: 120 }}><LoadingView /></View>
              ) : !browseResults.length ? (
                <Card><Body style={{ color: colors.muted }}>{t("book.noListingsAvailable")}</Body></Card>
              ) : (
                <View style={{ gap: spacing.sm }}>
                  {browseResults.map((l) => (
                    <ListingCard
                      key={l.id}
                      listing={l}
                      selected={pickedListingId === l.id}
                      onPress={() => pickListing(l.id)}
                    />
                  ))}
                </View>
              )}
            </View>
          </StepPane>
        )}

        {step === 2 && listing && (
          <StepPane key="step2">
            <StepTitle>{t("book.stepDetails")}</StepTitle>
            <SelectedListing listing={listing} />

            {isGoods ? (
              <>
                <Field
                  label={`${t("book.quantity")}${listing.unit ? ` (${listing.unit})` : ""}`}
                  placeholder={t("book.quantityPlaceholder")}
                  keyboardType="decimal-pad"
                  value={quantity}
                  onChangeText={setQuantity}
                  hint={listing.quantity_available != null ? `${listing.quantity_available} ${t("book.available")}` : undefined}
                />

                {/* Delivery: pickup is free; seller delivery has a fee proposed by
                    the seller; platform transport is on the roadmap. */}
                <View>
                  <SectionHeader>{t("booking.delivery")}</SectionHeader>
                  <View style={{ gap: spacing.sm }}>
                    <SelectRow
                      active={delivery === "pickup"}
                      title={t("booking.deliveryPickup")}
                      subtitle={t("booking.deliveryFreePickup")}
                      icon="walk-outline"
                      onPress={() => setDelivery("pickup")}
                    />
                    <SelectRow
                      active={delivery === "seller_delivery"}
                      title={t("booking.deliverySeller")}
                      subtitle={t("booking.deliveryFee")}
                      icon="car-outline"
                      onPress={() => setDelivery("seller_delivery")}
                    />
                    <View style={{ opacity: 0.45 }}>
                      <SelectRow
                        active={false}
                        title={`${t("booking.deliveryPlatform")} · ${t("booking.comingSoon")}`}
                        subtitle="Fermachi"
                        icon="cube-outline"
                        onPress={() => undefined}
                      />
                    </View>
                  </View>
                </View>
              </>
            ) : (
              <>
                <View>
                  <SectionHeader>{t("book.when")}</SectionHeader>
                  <WhenPicker value={when} onChange={setWhen} />
                </View>

                {listing.price_unit === "per_hectare" && (
                  <Field
                    label={t("book.estimatedSize")}
                    placeholder={t("book.estimatedSizePlaceholder")}
                    keyboardType="decimal-pad"
                    value={hectares}
                    onChangeText={setHectares}
                    hint={hectaresPrefilled ? t("book.farmSizePrefilled") : t("book.estimatedSizeHint")}
                  />
                )}
              </>
            )}

            {/* The farm: the work site, or the delivery destination for goods. */}
            {needsFarm && (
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
            )}
          </StepPane>
        )}

        {step === 3 && listing && (
          <StepPane key="step3">
            <StepTitle>{t("book.stepConfirm")}</StepTitle>

            <Card style={{ gap: 2 }}>
              <SummaryRow icon="pricetag" label={isGoods ? t("book.ordering") : t("book.requesting")} value={listing.title} />
              {isGoods ? (
                <>
                  <SummaryRow icon="cube" label={t("book.quantity")} value={`${quantity}${listing.unit ? ` ${listing.unit}` : ""}`} />
                  <SummaryRow icon="car" label={t("booking.delivery")} value={deliveryLabel} />
                  {delivery === "seller_delivery" && selectedFarm && (
                    <SummaryRow icon="map" label={t("book.farm")} value={selectedFarm.name} />
                  )}
                </>
              ) : (
                <>
                  {selectedFarm && <SummaryRow icon="map" label={t("book.farm")} value={selectedFarm.name} />}
                  <SummaryRow icon="calendar" label={t("book.when")} value={fmtWhenSummary(when)} />
                  {listing.price_unit === "per_hectare" && hectares ? (
                    <SummaryRow icon="resize" label={t("book.estimatedSize")} value={`${hectares} ${t("common.ha")}`} />
                  ) : null}
                </>
              )}
            </Card>

            {estimate != null && (
              <Card style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between", backgroundColor: colors.primarySoft, borderColor: colors.primarySoft }}>
                <View>
                  <Muted>{t("book.estimatedTotal")}</Muted>
                  <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.primary }}>{fmtMoney(estimate, listing?.currency)}</Text>
                </View>
                <Ionicons name="cash-outline" size={28} color={colors.primary} />
              </Card>
            )}

            <Field label={t("book.notesForProvider")} placeholder={t("book.notesPlaceholder")} value={notes} onChangeText={setNotes} multiline style={{ minHeight: 80, textAlignVertical: "top" }} />
          </StepPane>
        )}

        {error && <Text style={{ color: colors.danger, fontSize: font.sm }}>{error}</Text>}
      </KeyboardAwareScroll>

      <WizardBar
        onBack={step > firstStep ? back : undefined}
        nextLabel={step < 3 ? t("common.continue") : isGoods ? t("book.placeOrder") : t("book.sendRequest")}
        nextIcon={step < 3 ? "chevron-forward" : isGoods ? "cart" : "paper-plane"}
        nextDisabled={step === 1 && !listing}
        nextLoading={mutation.isPending}
        onNext={next}
      />
    </View>
  );
}

// ---------------------------------------------------------------- Post an open request
// Same 3-step shape: 1) what do you need, 2) where & when, 3) confirm.
function PostRequest() {
  const router = useRouter();
  const t = useT();
  const qc = useQueryClient();
  const insets = useSafeAreaInsets();

  const categories = useQuery({ queryKey: qk.categories(), queryFn: () => CatalogApi.categories() });
  const farms = useQuery({ queryKey: qk.farms, queryFn: FarmApi.list });

  const [step, setStep] = useState(1);
  const [categoryId, setCategoryId] = useState<number | null>(null);
  const [locKind, setLocKind] = useState<"farm" | "point">("farm");
  const [farmId, setFarmId] = useState<number | null>(null);
  const [point, setPoint] = useState<PointResult | null>(null);
  const [when, setWhen] = useState<Date>(defaultWhen);
  const [quantity, setQuantity] = useState("1");
  const [notes, setNotes] = useState("");
  const [error, setError] = useState<string | null>(null);
  // Suspend page scroll while a finger is on the map so it pans freely.
  const [mapActive, setMapActive] = useState(false);

  const category: Category | undefined = categories.data?.find((c) => c.id === categoryId);
  const type: ListingType | undefined = category?.type;
  const isGoods = type === "goods";
  const effectiveFarmId = farmId ?? farms.data?.[0]?.id ?? null;
  const selectedFarm = farms.data?.find((f: Farm) => f.id === effectiveFarmId);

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
        scheduled_for: isGoods ? null : when.toISOString(),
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

  function pickCategory(id: number) {
    setCategoryId(id);
    setError(null);
    setStep(2);
  }

  function validatePlace(): string | null {
    if (locKind === "farm" && !effectiveFarmId) return t("book.pickLocationFirst");
    if (locKind === "point" && !point) return t("book.pickLocationFirst");
    if (isGoods && !(parseFloat(quantity) > 0)) return t("book.enterQuantity");
    return null;
  }

  function next() {
    setError(null);
    if (step === 1) {
      if (!categoryId) return setError(t("book.pickCategoryFirst"));
      return setStep(2);
    }
    if (step === 2) {
      const problem = validatePlace();
      if (problem) return setError(problem);
      return setStep(3);
    }
    if (!categoryId) return setError(t("book.pickCategoryFirst"));
    const problem = validatePlace();
    if (problem) return setError(problem);
    mutation.mutate();
  }

  function back() {
    setError(null);
    setStep((s) => Math.max(1, s - 1));
  }

  if (categories.isLoading || farms.isLoading) return <LoadingView />;

  const locationLabel =
    locKind === "farm"
      ? selectedFarm?.name ?? "–"
      : point
        ? `${point.lat.toFixed(4)}, ${point.lng.toFixed(4)}`
        : "–";

  return (
    <View style={{ flex: 1 }}>
      <StepDots step={step} total={3} />
      <KeyboardAwareScroll
        contentContainerStyle={{ padding: spacing.lg, paddingTop: spacing.sm, paddingBottom: insets.bottom + 130, gap: spacing.lg }}
        scrollEnabled={!mapActive}
        bottomClearance={130}
      >
        {step === 1 && (
          <StepPane key="step1">
            <StepTitle>{t("book.chooseCategory")}</StepTitle>
            <Card style={{ flexDirection: "row", alignItems: "center", gap: spacing.md, backgroundColor: colors.primarySoft, borderColor: colors.primarySoft }}>
              <Ionicons name="megaphone-outline" size={22} color={colors.primary} />
              <Body style={{ flex: 1, color: colors.primary }}>{t("book.postRequestHint")}</Body>
            </Card>
            <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
              {categories.data?.map((c) => {
                const active = categoryId === c.id;
                return (
                  <Pressable
                    key={c.id}
                    onPress={() => pickCategory(c.id)}
                    style={{ backgroundColor: active ? colors.primary : colors.card, borderWidth: 1, borderColor: active ? colors.primary : colors.border, borderRadius: radius.pill, paddingVertical: 10, paddingHorizontal: 16 }}
                  >
                    <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>{categoryName(c.name, c.slug)}</Text>
                  </Pressable>
                );
              })}
            </View>
          </StepPane>
        )}

        {step === 2 && (
          <StepPane key="step2">
            <StepTitle>{t("book.whereAndWhen")}</StepTitle>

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
                )
              ) : (
                <View style={{ gap: spacing.sm }}>
                  <Muted>{t("map.pickLocationHint")}</Muted>
                  <MapPicker mode="point" center={center} onChange={setPoint} initialPoint={point} onInteractingChange={setMapActive} style={{ height: 300 }} />
                  {point && (
                    <Muted>{t("map.locationSelected")}: {point.lat.toFixed(4)}, {point.lng.toFixed(4)}</Muted>
                  )}
                </View>
              )}
            </View>

            {category &&
              (isGoods ? (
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
                  <WhenPicker value={when} onChange={setWhen} />
                </View>
              ))}
          </StepPane>
        )}

        {step === 3 && (
          <StepPane key="step3">
            <StepTitle>{t("book.stepConfirm")}</StepTitle>

            <Card style={{ gap: 2 }}>
              {category && (
                <SummaryRow icon="albums" label={t("newListing.category")} value={categoryName(category.name, category.slug)} />
              )}
              <SummaryRow icon="map" label={t("book.locationLabel")} value={locationLabel} />
              {isGoods ? (
                <SummaryRow icon="cube" label={t("book.quantity")} value={quantity} />
              ) : (
                <SummaryRow icon="calendar" label={t("book.when")} value={fmtWhenSummary(when)} />
              )}
            </Card>

            <Field label={t("book.notesForProvider")} placeholder={t("book.notesPlaceholder")} value={notes} onChangeText={setNotes} multiline style={{ minHeight: 80, textAlignVertical: "top" }} />
          </StepPane>
        )}

        {error && <Text style={{ color: colors.danger, fontSize: font.sm }}>{error}</Text>}
      </KeyboardAwareScroll>

      <WizardBar
        onBack={step > 1 ? back : undefined}
        nextLabel={step < 3 ? t("common.continue") : t("book.postRequest")}
        nextIcon={step < 3 ? "chevron-forward" : "megaphone"}
        nextDisabled={step === 1 && !categoryId}
        nextLoading={mutation.isPending}
        onNext={next}
      />
    </View>
  );
}

function CategoryChip({ label, active, onPress }: { label: string; active: boolean; onPress: () => void }) {
  return (
    <Pressable
      onPress={onPress}
      style={{
        backgroundColor: active ? colors.primary : colors.card,
        borderWidth: 1,
        borderColor: active ? colors.primary : colors.border,
        borderRadius: radius.pill,
        paddingVertical: 7,
        paddingHorizontal: 14,
      }}
    >
      <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>{label}</Text>
    </Pressable>
  );
}

function chipStyle(active: boolean) {
  return {
    // flex:1 so the two location options split the row evenly and never overflow
    // the screen width (the labels used to push the second oval off-screen).
    flex: 1,
    flexDirection: "row" as const,
    alignItems: "center" as const,
    justifyContent: "center" as const,
    gap: 6,
    backgroundColor: active ? colors.primary : colors.card,
    borderWidth: 1,
    borderColor: active ? colors.primary : colors.border,
    borderRadius: radius.pill,
    paddingVertical: 10,
    paddingHorizontal: 10,
  };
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
