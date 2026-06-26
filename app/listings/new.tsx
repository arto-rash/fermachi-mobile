import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useRouter } from "expo-router";
import { useMemo, useState } from "react";
import { Alert, KeyboardAvoidingView, Platform, Pressable, ScrollView, Text, View } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { ImagesField } from "@/components/ImagesField";
import { RandomCelebration } from "@/components/Delights";
import { Button, Card, Field, Muted, SectionHeader } from "@/components/ui";
import { ApiError } from "@/lib/api";
import { categoryName, priceUnitLabel } from "@/lib/format";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { CatalogApi, ProviderApi } from "@/lib/services";
import type { Category, ListingType, PriceUnit } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

const TYPES: { value: ListingType; labelKey: string; hintKey: string }[] = [
  { value: "rental", labelKey: "newListing.rentalLabel", hintKey: "newListing.rentalHint" },
  { value: "service", labelKey: "newListing.serviceLabel", hintKey: "newListing.serviceHint" },
  { value: "goods", labelKey: "newListing.goodsLabel", hintKey: "newListing.goodsHint" },
];

const PRICE_UNITS: PriceUnit[] = ["per_hour", "per_day", "per_hectare", "per_trip", "per_item", "per_kg"];

// A few common Azerbaijani regions for a quick coordinate prefill (rental/service).
const REGIONS: { name: string; lat: number; lng: number }[] = [
  { name: "Bakı", lat: 40.4093, lng: 49.8671 },
  { name: "Gəncə", lat: 40.6828, lng: 46.3606 },
  { name: "Şəki", lat: 41.1919, lng: 47.1706 },
  { name: "Lənkəran", lat: 38.7536, lng: 48.8512 },
  { name: "Mingəçevir", lat: 40.764, lng: 47.0595 },
];

export default function NewListingScreen() {
  const router = useRouter();
  const t = useT();
  const qc = useQueryClient();
  const insets = useSafeAreaInsets();

  const [type, setType] = useState<ListingType>("rental");
  const categories = useQuery({
    queryKey: qk.categories(type),
    queryFn: () => CatalogApi.categories(type),
  });

  const [categoryId, setCategoryId] = useState<number | null>(null);
  const [title, setTitle] = useState("");
  const [description, setDescription] = useState("");
  const [photoUrls, setPhotoUrls] = useState<string[]>([]);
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
  // Location (rental/service)
  const [region, setRegion] = useState(REGIONS[1]);
  const [errors, setErrors] = useState<Record<string, string>>({});

  const isGoods = type === "goods";
  const selectedCategory = useMemo(
    () => categories.data?.find((c) => c.id === categoryId),
    [categories.data, categoryId],
  );

  function pickType(next: ListingType) {
    setType(next);
    setCategoryId(null);
    setPriceUnit(next === "goods" ? "per_item" : "per_day");
  }

  const [celebrating, setCelebrating] = useState(false);

  const mutation = useMutation({
    mutationFn: () => {
      const attributes: Record<string, unknown> = {};
      if (!isGoods) {
        if (make.trim()) attributes.make = make.trim();
        if (model.trim()) attributes.model = model.trim();
        if (hp) attributes.horsepower = parseInt(hp, 10);
      }
      return ProviderApi.create({
        type,
        category_id: categoryId!,
        title: title.trim(),
        description: description.trim() || null,
        status: "available",
        price: price ? parseFloat(price) : null,
        price_unit: selectedCategory?.default_price_unit ?? priceUnit,
        currency: "AZN",
        unit: isGoods ? unit.trim() || null : null,
        quantity_available: isGoods && quantity ? parseFloat(quantity) : null,
        location_lat: isGoods ? null : region.lat,
        location_lng: isGoods ? null : region.lng,
        service_radius_km: isGoods ? null : 100,
        photo_urls: photoUrls,
        attributes,
      });
    },
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: qk.providerListings });
      setCelebrating(true); // the tractor drives by, then we inform + go back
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

  function submit() {
    setErrors({});
    const next: Record<string, string> = {};
    if (!title.trim()) next.title = t("common.required");
    if (!categoryId) next.category_id = t("newListing.pickCategory");
    if (Object.keys(next).length) return setErrors(next);
    mutation.mutate();
  }

  return (
    <KeyboardAvoidingView style={{ flex: 1 }} behavior={Platform.OS === "ios" ? "padding" : undefined}>
      <ScrollView contentContainerStyle={{ padding: spacing.lg, paddingBottom: insets.bottom + spacing.xl, gap: spacing.lg }} keyboardShouldPersistTaps="handled">
        <View style={{ gap: spacing.sm }}>
          <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>{t("newListing.whatAreYouListing")}</Text>
          <View style={{ flexDirection: "row", gap: spacing.sm }}>
            {TYPES.map((ty) => {
              const active = type === ty.value;
              return (
                <Pressable
                  key={ty.value}
                  onPress={() => pickType(ty.value)}
                  style={{
                    flex: 1,
                    backgroundColor: active ? colors.primarySoft : colors.card,
                    borderWidth: 1.5,
                    borderColor: active ? colors.primary : colors.border,
                    borderRadius: radius.md,
                    padding: spacing.md,
                    alignItems: "center",
                    gap: 2,
                  }}
                >
                  <Text style={{ fontWeight: "700", fontSize: font.sm, color: active ? colors.primary : colors.foreground }}>{t(ty.labelKey)}</Text>
                  <Text style={{ fontSize: 10, color: colors.muted, textAlign: "center" }}>{t(ty.hintKey)}</Text>
                </Pressable>
              );
            })}
          </View>
        </View>

        <View>
          <SectionHeader>{t("newListing.category")}</SectionHeader>
          <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
            {categories.data?.map((c: Category) => {
              const active = categoryId === c.id;
              return (
                <Pressable
                  key={c.id}
                  onPress={() => setCategoryId(c.id)}
                  style={{
                    backgroundColor: active ? colors.primary : colors.card,
                    borderWidth: 1,
                    borderColor: active ? colors.primary : colors.border,
                    borderRadius: radius.pill,
                    paddingVertical: 8,
                    paddingHorizontal: 14,
                  }}
                >
                  <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>{categoryName(c.name, c.slug)}</Text>
                </Pressable>
              );
            })}
          </View>
          {errors.category_id && <Text style={{ color: colors.danger, fontSize: font.xs, marginTop: 6 }}>{errors.category_id}</Text>}
        </View>

        <Card style={{ gap: spacing.md }}>
          <SectionHeader>{t("newListing.details")}</SectionHeader>
          <View style={{ gap: 6 }}>
            <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>{t("newListing.photos")}</Text>
            <ImagesField value={photoUrls} onChange={setPhotoUrls} />
          </View>
          <Field label={t("newListing.title")} placeholder={isGoods ? t("newListing.titlePlaceholderGoods") : t("newListing.titlePlaceholderEquip")} value={title} onChangeText={setTitle} error={errors.title} required />
          <Field label={t("newListing.description")} placeholder={t("newListing.descriptionPlaceholder")} value={description} onChangeText={setDescription} multiline style={{ minHeight: 70, textAlignVertical: "top" }} />
        </Card>

        <Card style={{ gap: spacing.md }}>
          <SectionHeader>{t("newListing.priceAzn")}</SectionHeader>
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

        {isGoods ? (
          <Card style={{ gap: spacing.md }}>
            <SectionHeader>{t("newListing.stock")}</SectionHeader>
            <Field label={t("newListing.quantityAvailable")} placeholder="100" keyboardType="decimal-pad" value={quantity} onChangeText={setQuantity} />
            <View style={{ gap: spacing.sm }}>
              <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>{t("newListing.unit")}</Text>
              <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
                {["kg", "ton", "litr", "ədəd", "kisə"].map((u) => {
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
        ) : (
          <>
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

            <View style={{ gap: spacing.sm }}>
              <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>{t("newListing.baseLocation")}</Text>
              <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
                {REGIONS.map((r) => {
                  const active = r.name === region.name;
                  return (
                    <Pressable
                      key={r.name}
                      onPress={() => setRegion(r)}
                      style={{
                        backgroundColor: active ? colors.primary : colors.card,
                        borderWidth: 1,
                        borderColor: active ? colors.primary : colors.border,
                        borderRadius: radius.pill,
                        paddingVertical: 8,
                        paddingHorizontal: 15,
                      }}
                    >
                      <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>{r.name}</Text>
                    </Pressable>
                  );
                })}
              </View>
              <Muted>{t("newListing.coordinates")}: {region.lat.toFixed(3)}, {region.lng.toFixed(3)}</Muted>
            </View>
          </>
        )}

        <Button title={t("newListing.createListing")} icon="checkmark" full loading={mutation.isPending} onPress={submit} />
      </ScrollView>
      {celebrating && (
        <RandomCelebration
          onDone={() =>
            Alert.alert(t("newListing.submittedTitle"), t("newListing.submittedBody"), [
              { text: "OK", onPress: () => router.back() },
            ])
          }
        />
      )}
    </KeyboardAvoidingView>
  );
}
