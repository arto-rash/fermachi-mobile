import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Stack, useLocalSearchParams, useRouter } from "expo-router";
import { useEffect, useMemo, useRef, useState } from "react";
import { Alert, Pressable, Text, View } from "react-native";
import { KeyboardAwareScroll } from "@/components/KeyboardAwareScroll";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { CategoryPicker } from "@/components/CategoryPicker";
import { type CityChoice, CityPicker } from "@/components/CityPicker";
import { ImagesField } from "@/components/ImagesField";
import { VideoField } from "@/components/VideoField";
import { StepDots, StepPane, StepTitle, SummaryRow, WizardBar } from "@/components/Stepper";
import { Card, Field, Muted, SectionHeader } from "@/components/ui";
import { ApiError } from "@/lib/api";
import { categoryName, fmtMoney, priceUnitLabel } from "@/lib/format";
import { useAuth } from "@/lib/auth";
import { cityName, guessCity, useCities } from "@/lib/cities";
import { useLocale, useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { CatalogApi, ProviderApi } from "@/lib/services";
import type { Category, ListingType, LotGrade, PriceUnit, SaleMode } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

const TYPES: { value: ListingType; labelKey: string; hintKey: string }[] = [
  { value: "rental", labelKey: "newListing.rentalLabel", hintKey: "newListing.rentalHint" },
  { value: "service", labelKey: "newListing.serviceLabel", hintKey: "newListing.serviceHint" },
  { value: "goods", labelKey: "newListing.goodsLabel", hintKey: "newListing.goodsHint" },
];

const PRICE_UNITS: PriceUnit[] = ["per_hour", "per_day", "per_hectare", "per_trip", "per_item", "per_kg"];

// Quick-pick goods units; anything else goes through the "other" free-text field.
const PRESET_UNITS = ["kq", "ton", "litr", "ədəd", "kisə"];

// Durations a seller can pick, mirroring config/marketplace.auction.durations.
const AUCTION_DURATIONS = [3, 5, 7, 10, 14];
const LOT_GRADES: LotGrade[] = ["reparable", "parts", "scrap"];
const GRADE_LABEL: Record<LotGrade, string> = {
  reparable: "auction.gradeReparable",
  parts: "auction.gradeParts",
  scrap: "auction.gradeScrap",
};
const GRADE_HINT: Record<LotGrade, string> = {
  reparable: "auction.gradeReparableHint",
  parts: "auction.gradePartsHint",
  scrap: "auction.gradeScrapHint",
};
// The key components a lot's condition report rates (mirrors the API).
const CONDITION_COMPONENTS = ["engine", "transmission", "hydraulics", "undercarriage", "cab_electrics", "tyres"] as const;
const CONDITION_RATINGS = ["works", "repair", "broken", "unknown"] as const;
const COMPONENT_LABEL: Record<string, string> = {
  engine: "auction.componentEngine",
  transmission: "auction.componentTransmission",
  hydraulics: "auction.componentHydraulics",
  undercarriage: "auction.componentUndercarriage",
  cab_electrics: "auction.componentCabElectrics",
  tyres: "auction.componentTyres",
};
const RATING_LABEL: Record<string, string> = {
  works: "auction.ratingWorks",
  repair: "auction.ratingRepair",
  broken: "auction.ratingBroken",
  unknown: "auction.ratingUnknown",
};

// A 4-step wizard: 1) what are you offering, 2) photos & name, 3) price,
// 4) location & confirm. When editing, the dots are tappable to jump around.
export default function NewListingScreen() {
  const router = useRouter();
  const t = useT();
  const { locale } = useLocale();
  const { user } = useAuth();
  const qc = useQueryClient();
  const insets = useSafeAreaInsets();

  // When an `id` is passed we edit that listing instead of creating a new one.
  const { id, mode } = useLocalSearchParams<{ id?: string; mode?: string }>();
  const editingId = id ? Number(id) : null;
  const isEditing = editingId != null;

  const [step, setStep] = useState(1);
  // "+ Hərraca çıxar" lands here with the goods shelf and auction preselected.
  const [type, setType] = useState<ListingType>(mode === "auction" ? "goods" : "rental");
  const [saleMode, setSaleMode] = useState<SaleMode>(mode === "auction" ? "auction" : "fixed");
  const [startingPrice, setStartingPrice] = useState("");
  const [reservePrice, setReservePrice] = useState("");
  const [buyNowPrice, setBuyNowPrice] = useState("");
  const [durationDays, setDurationDays] = useState(7);
  const [lotGrade, setLotGrade] = useState<LotGrade>("reparable");
  // A lot filed into a dated sale closes with the sale, so it is not asked
  // for a run length of its own.
  const [eventId, setEventId] = useState<number | null>(null);
  // What a buyer who cannot come and look is actually buying.
  const [serialNumber, setSerialNumber] = useState("");
  const [hours, setHours] = useState("");
  const [year, setYear] = useState("");
  const [maintenance, setMaintenance] = useState("");
  const [condition, setCondition] = useState<Record<string, string>>({});
  const categories = useQuery({
    queryKey: qk.categories(type),
    queryFn: () => CatalogApi.categories(type),
  });

  const [categoryId, setCategoryId] = useState<number | null>(null);
  const [title, setTitle] = useState("");
  const [description, setDescription] = useState("");
  const [photoUrls, setPhotoUrls] = useState<string[]>([]);
  const [videoUrl, setVideoUrl] = useState<string | null>(null);
  const [price, setPrice] = useState("");
  const [priceUnit, setPriceUnit] = useState<PriceUnit>("per_day");
  // Goods-specific. `unit` holds the final value (a preset label or, in "other"
  // mode, whatever the user types).
  const [unit, setUnit] = useState("");
  const [unitMode, setUnitMode] = useState<"preset" | "other">("preset");
  const [quantity, setQuantity] = useState("");
  // Attribute fields (rental/service)
  const [make, setMake] = useState("");
  const [model, setModel] = useState("");
  const [hp, setHp] = useState("");
  // Where it is. Every type names a city; rentals and services are also
  // pinned (the device's exact point when shared, else the town centre).
  const cities = useCities();
  const [city, setCity] = useState<CityChoice | null>(null);
  const cityEntry = cities.data?.find((c) => c.slug === city?.slug) ?? null;
  const [errors, setErrors] = useState<Record<string, string>>({});

  const isGoods = type === "goods";
  // Only goods can be auctioned: a lot changes hands, a rental does not.
  const isAuction = isGoods && saleMode === "auction";
  // The categories index is a tree now; the picked node may sit two levels
  // down, so resolve it (and its breadcrumb) by walking, not a flat find.
  const selected = useMemo(() => {
    const walk = (nodes: Category[], path: Category[]): { node: Category; path: Category[] } | null => {
      for (const n of nodes) {
        if (n.id === categoryId) return { node: n, path: [...path, n] };
        const hit = n.children?.length ? walk(n.children, [...path, n]) : null;
        if (hit) return hit;
      }
      return null;
    };
    return categoryId != null ? walk(categories.data ?? [], []) : null;
  }, [categories.data, categoryId]);
  const selectedCategory = selected?.node;

  function pickType(next: ListingType) {
    setType(next);
    setCategoryId(null);
    setPriceUnit(next === "goods" ? "per_item" : "per_day");
    if (next !== "goods") setSaleMode("fixed");
  }

  function pickCategory(id: number) {
    setCategoryId(id);
    setErrors({});
    setStep(2);
  }

  // When editing, load the listing once and prefill every field.
  const existing = useQuery({
    queryKey: editingId != null ? qk.providerListing(editingId) : ["provider-listing-edit-none"],
    queryFn: () => ProviderApi.get(editingId!),
    enabled: isEditing,
  });
  const prefilled = useRef(false);
  // Bidders bid on what they saw, so a running (or settling) lot cannot change.
  const auctionLocked = ["scheduled", "live", "sold", "reserve_not_met"].includes(
    existing.data?.auction?.status ?? "",
  );
  useEffect(() => {
    const l = existing.data;
    if (!l || prefilled.current) return;
    prefilled.current = true;
    setType(l.type);
    setCategoryId(l.category_id ?? l.category?.id ?? null);
    setTitle(l.title ?? "");
    setDescription(l.description ?? "");
    setPhotoUrls(l.photos?.length ? l.photos : l.photo_url ? [l.photo_url] : []);
    setVideoUrl(l.video_url ?? null);
    setPrice(l.price != null ? String(l.price) : "");
    if (l.price_unit) setPriceUnit(l.price_unit);
    if (l.unit) {
      setUnit(l.unit);
      setUnitMode(PRESET_UNITS.includes(l.unit) ? "preset" : "other");
    }
    setQuantity(l.quantity_available != null ? String(l.quantity_available) : "");
    if (l.location?.city) {
      setCity({
        slug: l.location.city,
        lat: l.location.lat ?? 0,
        lng: l.location.lng ?? 0,
        // Kept as-is on save: an existing pin is the seller's, not ours to move.
        exact: l.location.lat != null && l.location.lng != null,
      });
    }
    setSaleMode(l.sale_mode ?? "fixed");
    if (l.lot_grade) setLotGrade(l.lot_grade);
    if (l.auction) {
      setStartingPrice(String(l.auction.starting_price));
      setReservePrice(l.auction.reserve_price != null ? String(l.auction.reserve_price) : "");
      setBuyNowPrice(l.auction.buy_now_price != null ? String(l.auction.buy_now_price) : "");
      if (l.auction.duration_days) setDurationDays(l.auction.duration_days);
    }
    const a = (l.attributes ?? {}) as Record<string, unknown>;
    if (a.make) setMake(String(a.make));
    if (a.model) setModel(String(a.model));
    if (a.horsepower) setHp(String(a.horsepower));
    if (a.serial_number) setSerialNumber(String(a.serial_number));
    if (a.hours) setHours(String(a.hours));
    if (a.year) setYear(String(a.year));
    if (a.maintenance_history) setMaintenance(String(a.maintenance_history));
    if (a.condition && typeof a.condition === "object") {
      setCondition(a.condition as Record<string, string>);
    }
  }, [existing.data]);

  // A new listing starts in the seller's own region when the profile names
  // one we recognise. Edits keep what the listing already says.
  const guessed = useRef(false);
  useEffect(() => {
    if (isEditing || guessed.current || city || !cities.data) return;
    guessed.current = true;
    const g = guessCity(cities.data, user?.region);
    if (g) setCity({ slug: g.slug, lat: g.lat, lng: g.lng, exact: false });
  }, [isEditing, city, cities.data, user?.region]);

  const mutation = useMutation({
    mutationFn: () => {
      const attributes: Record<string, unknown> = {};
      if (isAuction) {
        // The machine data a distant buyer is buying, plus the condition
        // report the brief calls the buyer's assurance.
        if (make.trim()) attributes.make = make.trim();
        if (model.trim()) attributes.model = model.trim();
        if (year) attributes.year = parseInt(year, 10);
        if (hours) attributes.hours = parseInt(hours, 10);
        if (serialNumber.trim()) attributes.serial_number = serialNumber.trim();
        if (maintenance.trim()) attributes.maintenance_history = maintenance.trim();
        const rated = Object.fromEntries(Object.entries(condition).filter(([, v]) => v));
        if (Object.keys(rated).length) attributes.condition = rated;
      }
      if (!isGoods) {
        if (make.trim()) attributes.make = make.trim();
        if (model.trim()) attributes.model = model.trim();
        if (hp) attributes.horsepower = parseInt(hp, 10);
      }
      const body = {
        type,
        sale_mode: saleMode,
        lot_grade: isAuction ? lotGrade : null,
        auction: isAuction
          ? {
              starting_price: parseInt(startingPrice, 10),
              reserve_price: reservePrice ? parseInt(reservePrice, 10) : null,
              buy_now_price: buyNowPrice ? parseInt(buyNowPrice, 10) : null,
              event_id: eventId,
              duration_days: eventId != null ? null : durationDays,
            }
          : null,
        category_id: categoryId!,
        title: title.trim(),
        description: description.trim() || null,
        status: "available" as const,
        // A lot has no asking price: the auction row carries the numbers.
        price: isAuction ? null : price ? parseFloat(price) : null,
        price_unit: isAuction ? null : (selectedCategory?.default_price_unit ?? priceUnit),
        currency: "AZN",
        unit: isGoods ? unit.trim() || null : null,
        quantity_available: isGoods && quantity ? parseFloat(quantity) : null,
        city: city?.slug ?? null,
        // Goods stay unpinned so a "nearby" search keeps showing them.
        current_lat: isGoods || !city ? null : city.exact ? city.lat : (cityEntry?.lat ?? city.lat),
        current_lng: isGoods || !city ? null : city.exact ? city.lng : (cityEntry?.lng ?? city.lng),
        service_radius_km: isGoods ? null : 100,
        photo_urls: photoUrls,
        video_url: videoUrl,
        attributes,
      };
      return isEditing ? ProviderApi.update(editingId!, body) : ProviderApi.create(body);
    },
    onSuccess: () => {
      // Confirm + leave immediately — never make the user wait on an animation.
      qc.invalidateQueries({ queryKey: qk.providerListings });
      if (editingId != null) qc.invalidateQueries({ queryKey: qk.providerListing(editingId) });
      Alert.alert(
        t(isEditing ? "newListing.updatedTitle" : "newListing.submittedTitle"),
        t(isEditing ? "newListing.updatedBody" : "newListing.submittedBody"),
        [{ text: "OK", onPress: () => router.back() }],
      );
    },
    onError: (e) => {
      if (e instanceof ApiError && e.errors) {
        const mapped: Record<string, string> = {};
        for (const [k, v] of Object.entries(e.errors)) mapped[k] = v[0];
        setErrors(mapped);
      } else {
        setErrors({ title: e instanceof Error ? e.message : t("common.failed") });
      }
    },
  });

  function next() {
    setErrors({});
    if (step === 1) {
      if (!categoryId) return setErrors({ category_id: t("newListing.pickCategory") });
      return setStep(2);
    }
    if (step === 2) {
      if (!title.trim()) return setErrors({ title: t("common.required") });
      return setStep(3);
    }
    if (step === 3) {
      if (isAuction && !parseInt(startingPrice, 10)) {
        return setErrors({ starting_price: t("common.required") });
      }
      if (isAuction && reservePrice && parseInt(reservePrice, 10) < parseInt(startingPrice, 10)) {
        return setErrors({ reserve_price: t("auction.formReserveHint") });
      }
      return setStep(4);
    }
    // Final submit — re-check the earlier steps in case of jumps.
    if (!categoryId) {
      setStep(1);
      return setErrors({ category_id: t("newListing.pickCategory") });
    }
    if (!title.trim()) {
      setStep(2);
      return setErrors({ title: t("common.required") });
    }
    if (!city) return setErrors({ city: t("newListing.cityPick") });
    mutation.mutate();
  }

  function back() {
    setErrors({});
    setStep((s) => Math.max(1, s - 1));
  }

  const effectivePriceUnit = selectedCategory?.default_price_unit ?? priceUnit;

  return (
    <View style={{ flex: 1 }}>
      {isEditing && <Stack.Screen options={{ title: t("newListing.editNavTitle") }} />}
      <StepDots step={step} total={4} onJump={isEditing ? setStep : undefined} />
      <KeyboardAwareScroll contentContainerStyle={{ padding: spacing.lg, paddingTop: spacing.sm, paddingBottom: insets.bottom + 130, gap: spacing.lg }} bottomClearance={130}>
        {step === 1 && (
          <StepPane key="step1">
            <StepTitle>{t("newListing.whatAreYouListing")}</StepTitle>
            <View style={{ gap: spacing.sm }}>
              {TYPES.map((ty) => {
                const active = type === ty.value;
                return (
                  <Pressable
                    key={ty.value}
                    onPress={() => pickType(ty.value)}
                    style={{
                      flexDirection: "row",
                      alignItems: "center",
                      gap: spacing.md,
                      backgroundColor: active ? colors.primarySoft : colors.card,
                      borderWidth: 1.5,
                      borderColor: active ? colors.primary : colors.border,
                      borderRadius: radius.lg,
                      padding: spacing.md,
                    }}
                  >
                    <View style={{ flex: 1, gap: 2 }}>
                      <Text style={{ fontWeight: "700", fontSize: font.base, color: active ? colors.primary : colors.foreground }}>{t(ty.labelKey)}</Text>
                      <Text style={{ fontSize: font.xs, color: colors.muted }}>{t(ty.hintKey)}</Text>
                    </View>
                    <View
                      style={{
                        width: 22,
                        height: 22,
                        borderRadius: 11,
                        borderWidth: 2,
                        borderColor: active ? colors.primary : colors.border,
                        backgroundColor: active ? colors.primary : "transparent",
                        alignItems: "center",
                        justifyContent: "center",
                      }}
                    >
                      {active && <View style={{ width: 8, height: 8, borderRadius: 4, backgroundColor: "#fff" }} />}
                    </View>
                  </Pressable>
                );
              })}
            </View>

            <View>
              <SectionHeader>{t("newListing.category")}</SectionHeader>
              <CategoryPicker
                categories={categories.data ?? []}
                selectedId={categoryId}
                onPick={(c) => pickCategory(c.id)}
              />
              {errors.category_id && <Text style={{ color: colors.danger, fontSize: font.xs, marginTop: 6 }}>{errors.category_id}</Text>}
            </View>
          </StepPane>
        )}

        {step === 2 && (
          <StepPane key="step2">
            <StepTitle>{t("newListing.details")}</StepTitle>
            <Card style={{ gap: spacing.md }}>
              <View style={{ gap: 6 }}>
                <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>{t("newListing.photos")}</Text>
                <ImagesField value={photoUrls} onChange={setPhotoUrls} />
              </View>
              <View style={{ gap: 6 }}>
                <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>{t("video.sectionTitle")}</Text>
                <VideoField value={videoUrl} onChange={setVideoUrl} />
              </View>
              <Field label={t("newListing.title")} placeholder={isGoods ? t("newListing.titlePlaceholderGoods") : t("newListing.titlePlaceholderEquip")} value={title} onChangeText={setTitle} error={errors.title} required />
              <Field label={t("newListing.description")} placeholder={t("newListing.descriptionPlaceholder")} value={description} onChangeText={setDescription} multiline style={{ minHeight: 70, textAlignVertical: "top" }} />
            </Card>
          </StepPane>
        )}

        {step === 3 && (
          <StepPane key="step3">
            <StepTitle>{isAuction ? t("auction.saleAuction") : t("newListing.priceAzn")}</StepTitle>

            {/* Goods can be sold at a price or auctioned. Rentals and services
                are always priced, so the choice only shows for goods. */}
            {isGoods && (
              <View style={{ gap: spacing.sm }}>
                <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>
                  {t("auction.saleMode")}
                </Text>
                <View style={{ flexDirection: "row", gap: spacing.sm }}>
                  {(["fixed", "auction"] as SaleMode[]).map((m) => {
                    const active = saleMode === m;
                    return (
                      <Pressable
                        key={m}
                        disabled={auctionLocked}
                        onPress={() => setSaleMode(m)}
                        style={{
                          flex: 1,
                          backgroundColor: active ? colors.primarySoft : colors.card,
                          borderWidth: 1.5,
                          borderColor: active ? colors.primary : colors.border,
                          borderRadius: radius.lg,
                          padding: spacing.md,
                          opacity: auctionLocked ? 0.5 : 1,
                          gap: 2,
                        }}
                      >
                        <Text
                          style={{
                            fontWeight: "700",
                            fontSize: font.base,
                            color: active ? colors.primary : colors.foreground,
                          }}
                        >
                          {m === "auction" ? t("auction.saleAuction") : t("auction.saleFixed")}
                        </Text>
                        {m === "auction" && (
                          <Text style={{ fontSize: font.xs, color: colors.muted }}>
                            {t("auction.saleAuctionHint")}
                          </Text>
                        )}
                      </Pressable>
                    );
                  })}
                </View>
                {auctionLocked && (
                  <Text style={{ color: colors.danger, fontSize: font.xs }}>{t("auction.formLocked")}</Text>
                )}
              </View>
            )}

            {isAuction && (
              <Card style={{ gap: spacing.md }}>
                {/* Three markets buy three different things, so the lot says
                    which one it is in before anything else. */}
                <View style={{ gap: spacing.sm }}>
                  <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>
                    {t("auction.grade")}
                  </Text>
                  {LOT_GRADES.map((g) => {
                    const active = lotGrade === g;
                    return (
                      <Pressable
                        key={g}
                        onPress={() => setLotGrade(g)}
                        style={{
                          backgroundColor: active ? colors.primarySoft : colors.card,
                          borderWidth: 1.5,
                          borderColor: active ? colors.primary : colors.border,
                          borderRadius: radius.lg,
                          padding: spacing.md,
                          gap: 2,
                        }}
                      >
                        <Text
                          style={{
                            fontWeight: "700",
                            fontSize: font.base,
                            color: active ? colors.primary : colors.foreground,
                          }}
                        >
                          {t(GRADE_LABEL[g])}
                        </Text>
                        <Text style={{ fontSize: font.xs, color: colors.muted }}>{t(GRADE_HINT[g])}</Text>
                      </Pressable>
                    );
                  })}
                </View>

                <Field
                  label={t("auction.formStartingPrice")}
                  placeholder="300"
                  keyboardType="number-pad"
                  value={startingPrice}
                  onChangeText={(v) => setStartingPrice(v.replace(/[^0-9]/g, ""))}
                  error={errors.starting_price}
                  required
                />
                <Field
                  label={t("auction.formReservePrice")}
                  placeholder={t("common.optional")}
                  keyboardType="number-pad"
                  value={reservePrice}
                  onChangeText={(v) => setReservePrice(v.replace(/[^0-9]/g, ""))}
                  hint={t("auction.formReserveHint")}
                  error={errors.reserve_price}
                />
                <Field
                  label={t("auction.buyNowPrice")}
                  placeholder={t("common.optional")}
                  keyboardType="number-pad"
                  value={buyNowPrice}
                  onChangeText={(v) => setBuyNowPrice(v.replace(/[^0-9]/g, ""))}
                  hint={t("auction.buyNowHint")}
                />
                <View style={{ gap: spacing.sm }}>
                  <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>
                    {t("auction.formDuration")}
                  </Text>
                  <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
                    {AUCTION_DURATIONS.map((d) => {
                      const active = durationDays === d;
                      return (
                        <Pressable
                          key={d}
                          onPress={() => setDurationDays(d)}
                          style={{
                            backgroundColor: active ? colors.primary : colors.card,
                            borderWidth: 1,
                            borderColor: active ? colors.primary : colors.border,
                            borderRadius: radius.pill,
                            paddingVertical: 8,
                            paddingHorizontal: 16,
                          }}
                        >
                          <Text
                            style={{
                              color: active ? "#fff" : colors.foreground,
                              fontWeight: "600",
                              fontSize: font.sm,
                            }}
                          >
                            {t("auction.formDays", { n: d })}
                          </Text>
                        </Pressable>
                      );
                    })}
                  </View>
                </View>
                <Muted>{t("auction.formCommission")}</Muted>
                <Muted>{t("auction.formStartsAfterApproval")}</Muted>
              </Card>
            )}

            {/* What a buyer who cannot come and look is buying. The brief
                calls this the buyer's assurance, so the seller fills it in. */}
            {isAuction && (
              <Card style={{ gap: spacing.md }}>
                <SectionHeader>{t("auction.machine")}</SectionHeader>
                <View style={{ flexDirection: "row", gap: spacing.md }}>
                  <View style={{ flex: 1 }}>
                    <Field label={t("auction.make")} placeholder="MTZ Belarus" value={make} onChangeText={setMake} />
                  </View>
                  <View style={{ flex: 1 }}>
                    <Field label={t("auction.model")} placeholder="1221.3" value={model} onChangeText={setModel} />
                  </View>
                </View>
                <View style={{ flexDirection: "row", gap: spacing.md }}>
                  <View style={{ flex: 1 }}>
                    <Field
                      label={t("auction.year")}
                      placeholder="2016"
                      keyboardType="number-pad"
                      value={year}
                      onChangeText={(v) => setYear(v.replace(/[^0-9]/g, ""))}
                    />
                  </View>
                  <View style={{ flex: 1 }}>
                    <Field
                      label={t("auction.hours")}
                      placeholder="6200"
                      keyboardType="number-pad"
                      value={hours}
                      onChangeText={(v) => setHours(v.replace(/[^0-9]/g, ""))}
                    />
                  </View>
                </View>
                <Field
                  label={t("auction.serialNumber")}
                  placeholder={t("common.optional")}
                  value={serialNumber}
                  onChangeText={setSerialNumber}
                />
                <Field
                  label={t("auction.maintenance")}
                  placeholder={t("common.optional")}
                  value={maintenance}
                  onChangeText={setMaintenance}
                  multiline
                  style={{ minHeight: 70, textAlignVertical: "top" }}
                />

                <View style={{ gap: spacing.sm }}>
                  <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>
                    {t("auction.condition")}
                  </Text>
                  {CONDITION_COMPONENTS.map((component) => (
                    <View key={component} style={{ gap: 6 }}>
                      <Text style={{ fontSize: font.xs, color: colors.muted }}>{t(COMPONENT_LABEL[component])}</Text>
                      <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
                        {CONDITION_RATINGS.map((r) => {
                          const active = condition[component] === r;
                          return (
                            <Pressable
                              key={r}
                              onPress={() =>
                                setCondition((prev) => ({ ...prev, [component]: active ? "" : r }))
                              }
                              style={{
                                backgroundColor: active ? colors.primary : colors.card,
                                borderWidth: 1,
                                borderColor: active ? colors.primary : colors.border,
                                borderRadius: radius.pill,
                                paddingVertical: 6,
                                paddingHorizontal: 12,
                              }}
                            >
                              <Text
                                style={{
                                  color: active ? "#fff" : colors.foreground,
                                  fontWeight: "600",
                                  fontSize: font.xs,
                                }}
                              >
                                {t(RATING_LABEL[r])}
                              </Text>
                            </Pressable>
                          );
                        })}
                      </View>
                    </View>
                  ))}
                </View>
              </Card>
            )}

            {!isAuction && (
            <Card style={{ gap: spacing.md }}>
              <Field label={t("newListing.price")} placeholder={t("newListing.pricePlaceholder")} keyboardType="decimal-pad" value={price} onChangeText={setPrice} />
              <View style={{ gap: spacing.sm }}>
                <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>{t("newListing.unit")}</Text>
                <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
                  {PRICE_UNITS.map((u) => {
                    const active = priceUnit === u;
                    return (
                      <Pressable
                        key={u}
                        onPress={() => setPriceUnit(u)}
                        style={{
                          backgroundColor: active ? colors.primary : colors.card,
                          borderWidth: 1,
                          borderColor: active ? colors.primary : colors.border,
                          borderRadius: radius.pill,
                          paddingVertical: 7,
                          paddingHorizontal: 12,
                        }}
                      >
                        <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.xs }}>{priceUnitLabel(u).replace("/", "")}</Text>
                      </Pressable>
                    );
                  })}
                </View>
              </View>
            </Card>
            )}

            {isGoods && (
              <Card style={{ gap: spacing.md }}>
                <SectionHeader>{isAuction ? t("auction.lotQuantity") : t("newListing.stock")}</SectionHeader>
                <Field label={t("newListing.quantityAvailable")} placeholder="100" keyboardType="decimal-pad" value={quantity} onChangeText={setQuantity} />
                <View style={{ gap: spacing.sm }}>
                  <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>{t("newListing.unit")}</Text>
                  <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
                    {PRESET_UNITS.map((u) => {
                      const active = unitMode === "preset" && unit === u;
                      return (
                        <Pressable
                          key={u}
                          onPress={() => { setUnitMode("preset"); setUnit(u); }}
                          style={{
                            backgroundColor: active ? colors.primary : colors.card,
                            borderWidth: 1,
                            borderColor: active ? colors.primary : colors.border,
                            borderRadius: radius.pill,
                            paddingVertical: 8,
                            paddingHorizontal: 16,
                          }}
                        >
                          <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>{u}</Text>
                        </Pressable>
                      );
                    })}
                    <Pressable
                      onPress={() => { setUnitMode("other"); setUnit(""); }}
                      style={{
                        backgroundColor: unitMode === "other" ? colors.primary : colors.card,
                        borderWidth: 1,
                        borderColor: unitMode === "other" ? colors.primary : colors.border,
                        borderRadius: radius.pill,
                        paddingVertical: 8,
                        paddingHorizontal: 16,
                      }}
                    >
                      <Text style={{ color: unitMode === "other" ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>{t("newListing.unitOther")}</Text>
                    </Pressable>
                  </View>
                  {unitMode === "other" && (
                    <Field placeholder={t("newListing.unitPlaceholder")} value={unit} onChangeText={setUnit} autoFocus />
                  )}
                </View>
              </Card>
            )}

            {!isGoods && (
              <Card style={{ gap: spacing.md }}>
                <SectionHeader>{t("newListing.specs")}</SectionHeader>
                <View style={{ flexDirection: "row", gap: spacing.md }}>
                  <View style={{ flex: 1 }}>
                    <Field label={t("newListing.make")} placeholder="John Deere" value={make} onChangeText={setMake} />
                  </View>
                  <View style={{ flex: 1 }}>
                    <Field label={t("newListing.model")} placeholder="6155M" value={model} onChangeText={setModel} />
                  </View>
                </View>
                <Field label={t("newListing.horsepower")} placeholder="155" keyboardType="number-pad" value={hp} onChangeText={setHp} />
              </Card>
            )}
          </StepPane>
        )}

        {step === 4 && (
          <StepPane key="step4">
            <StepTitle>{t("book.stepConfirm")}</StepTitle>

            <CityPicker
              label={t(isGoods ? "newListing.goodsCityLabel" : "newListing.cityLabel")}
              value={city?.slug ?? null}
              exact={city?.exact}
              onChange={(c) => {
                setCity(c);
                setErrors((e) => ({ ...e, city: "" }));
              }}
              error={errors.city || undefined}
            />

            <Card style={{ gap: 2 }}>
              <SummaryRow icon="pricetags" label={t("newListing.title")} value={title || "–"} />
              {selected && (
                <SummaryRow
                  icon="albums"
                  label={t("newListing.category")}
                  value={selected.path.map((c) => categoryName(c.name, c.slug)).join(" › ")}
                />
              )}
              {isAuction ? (
                <>
                  <SummaryRow icon="hammer" label={t("auction.saleMode")} value={t("auction.saleAuction")} />
                  <SummaryRow icon="build" label={t("auction.grade")} value={t(GRADE_LABEL[lotGrade])} />
                  <SummaryRow
                    icon="cash"
                    label={t("auction.startingPrice")}
                    value={startingPrice ? fmtMoney(parseInt(startingPrice, 10)) : "–"}
                  />
                  {reservePrice ? (
                    <SummaryRow
                      icon="lock-closed"
                      label={t("auction.reservePrice")}
                      value={fmtMoney(parseInt(reservePrice, 10))}
                    />
                  ) : null}
                  {buyNowPrice ? (
                    <SummaryRow
                      icon="flash"
                      label={t("auction.buyNowPrice")}
                      value={fmtMoney(parseInt(buyNowPrice, 10))}
                    />
                  ) : null}
                  <SummaryRow
                    icon="time"
                    label={t("auction.formDuration")}
                    value={t("auction.formDays", { n: durationDays })}
                  />
                </>
              ) : (
                <SummaryRow
                  icon="cash"
                  label={t("newListing.price")}
                  value={price ? `${fmtMoney(parseFloat(price))} ${priceUnitLabel(effectivePriceUnit)}` : "–"}
                />
              )}
              {isGoods && quantity ? (
                <SummaryRow icon="cube" label={t("newListing.quantityAvailable")} value={`${quantity}${unit ? ` ${unit}` : ""}`} />
              ) : null}
              <SummaryRow
                icon="location"
                label={t(isGoods ? "newListing.goodsCityLabel" : "newListing.cityLabel")}
                value={cityEntry ? cityName(cityEntry, locale) : "–"}
              />
            </Card>
          </StepPane>
        )}
      </KeyboardAwareScroll>

      <WizardBar
        onBack={step > 1 ? back : undefined}
        nextLabel={step < 4 ? t("common.continue") : t(isEditing ? "newListing.saveChanges" : "newListing.createListing")}
        nextIcon={step < 4 ? "chevron-forward" : "checkmark"}
        nextDisabled={(step === 1 && !categoryId) || (step === 4 && !city)}
        nextLoading={mutation.isPending}
        onNext={next}
      />
    </View>
  );
}
