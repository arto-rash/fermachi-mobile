import { Ionicons } from "@expo/vector-icons";
import { useMemo, useState } from "react";
import { ActivityIndicator, FlatList, Modal, Pressable, Text, TextInput, View } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { cityName, nearestCity, searchCities, useCities } from "@/lib/cities";
import { getCurrentLocation } from "@/lib/geo";
import { useLocale, useT } from "@/lib/locale";
import { useKeyboardHeight } from "@/lib/useKeyboardHeight";
import { colors, font, radius, spacing } from "@/theme";

export interface CityChoice {
  slug: string;
  lat: number;
  lng: number;
  /** True when lat/lng is the device's own fix, not the town centre. */
  exact: boolean;
}

/**
 * Where a listing is: a field showing the chosen city that opens a searchable
 * sheet of every city and district. "Use my location" picks the nearest one
 * from the device's position and keeps the exact point.
 */
export function CityPicker({
  label,
  value,
  exact = false,
  onChange,
  error,
}: {
  label?: string;
  value: string | null;
  exact?: boolean;
  onChange: (choice: CityChoice) => void;
  error?: string;
}) {
  const t = useT();
  const { locale } = useLocale();
  const insets = useSafeAreaInsets();
  const keyboardPad = useKeyboardHeight();
  const cities = useCities();
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState("");
  const [locating, setLocating] = useState(false);
  const [locateFailed, setLocateFailed] = useState(false);

  const list = cities.data ?? [];
  const current = list.find((c) => c.slug === value) ?? null;
  const filtered = useMemo(() => searchCities(list, query), [list, query]);

  function close() {
    setOpen(false);
    setQuery("");
    setLocateFailed(false);
  }

  function pick(choice: CityChoice) {
    onChange(choice);
    close();
  }

  async function locateMe() {
    setLocating(true);
    setLocateFailed(false);
    try {
      const here = await getCurrentLocation();
      const near = here.fromDevice ? nearestCity(list, here.lat, here.lng) : null;
      if (near) pick({ slug: near.slug, lat: here.lat, lng: here.lng, exact: true });
      else setLocateFailed(true);
    } finally {
      setLocating(false);
    }
  }

  return (
    <View style={{ gap: 6 }}>
      {label && <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>{label}</Text>}
      <Pressable
        onPress={() => setOpen(true)}
        style={{
          flexDirection: "row",
          alignItems: "center",
          gap: spacing.sm,
          backgroundColor: "#fff",
          borderWidth: 1,
          borderColor: error ? colors.danger : colors.border,
          borderRadius: radius.md,
          paddingVertical: 12,
          paddingHorizontal: 14,
        }}
      >
        <Ionicons name="location" size={18} color={current ? colors.primary : colors.muted} />
        <Text
          style={{ flex: 1, fontSize: font.base, color: current ? colors.foreground : colors.mutedSoft, fontWeight: current ? "600" : "400" }}
          numberOfLines={1}
        >
          {current ? cityName(current, locale) : t("newListing.cityPick")}
        </Text>
        {current && exact && (
          <Text style={{ fontSize: font.xs, color: colors.primary, fontWeight: "600" }}>{t("newListing.cityExact")}</Text>
        )}
        <Ionicons name="chevron-down" size={16} color={colors.muted} />
      </Pressable>
      {error && <Text style={{ fontSize: font.xs, color: colors.danger }}>{error}</Text>}

      <Modal visible={open} animationType="slide" transparent onRequestClose={close}>
        <View style={{ flex: 1, backgroundColor: "rgba(0,0,0,0.35)", justifyContent: "flex-end" }}>
          <View
            style={{
              backgroundColor: colors.background,
              borderTopLeftRadius: 22,
              borderTopRightRadius: 22,
              paddingTop: spacing.md,
              paddingBottom: insets.bottom + spacing.md,
              maxHeight: "82%",
            }}
          >
            <View style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between", paddingHorizontal: spacing.lg, paddingBottom: spacing.sm }}>
              <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground }}>{t("newListing.cityPick")}</Text>
              <Pressable onPress={close} hitSlop={8}>
                <Ionicons name="close" size={24} color={colors.muted} />
              </Pressable>
            </View>
            <View style={{ paddingHorizontal: spacing.lg, paddingBottom: spacing.sm }}>
              <TextInput
                value={query}
                onChangeText={setQuery}
                placeholder={t("newListing.citySearch")}
                placeholderTextColor={colors.mutedSoft}
                autoCorrect={false}
                style={{
                  backgroundColor: "#fff",
                  borderWidth: 1,
                  borderColor: colors.border,
                  borderRadius: radius.md,
                  paddingVertical: 10,
                  paddingHorizontal: 14,
                  color: colors.foreground,
                  fontSize: font.base,
                }}
              />
            </View>

            {!query && (
              <Pressable
                onPress={locateMe}
                disabled={locating || !list.length}
                style={{ flexDirection: "row", alignItems: "center", gap: spacing.md, paddingHorizontal: spacing.lg, paddingVertical: spacing.md }}
              >
                {locating ? (
                  <ActivityIndicator size="small" color={colors.primary} />
                ) : (
                  <Ionicons name="navigate" size={20} color={colors.primary} />
                )}
                <View style={{ flex: 1 }}>
                  <Text style={{ fontSize: font.base, color: colors.primary, fontWeight: "700" }}>
                    {locating ? t("newListing.cityLocating") : t("newListing.cityUseMine")}
                  </Text>
                  {locateFailed && (
                    <Text style={{ fontSize: font.xs, color: colors.muted }}>{t("newListing.cityNoFix")}</Text>
                  )}
                </View>
              </Pressable>
            )}

            {cities.isLoading ? (
              <ActivityIndicator style={{ marginVertical: spacing.lg }} color={colors.primary} />
            ) : (
              <FlatList
                data={filtered}
                keyExtractor={(c) => c.slug}
                keyboardShouldPersistTaps="handled"
                contentContainerStyle={{ paddingBottom: keyboardPad }}
                ListEmptyComponent={
                  <Text style={{ textAlign: "center", color: colors.muted, paddingVertical: spacing.lg }}>{t("newListing.cityNone")}</Text>
                }
                renderItem={({ item }) => {
                  const on = item.slug === value;
                  return (
                    <Pressable
                      onPress={() => pick({ slug: item.slug, lat: item.lat, lng: item.lng, exact: false })}
                      style={{
                        flexDirection: "row",
                        alignItems: "center",
                        gap: spacing.md,
                        paddingHorizontal: spacing.lg,
                        paddingVertical: spacing.md,
                        backgroundColor: on ? colors.primarySoft : "transparent",
                      }}
                    >
                      <Text style={{ flex: 1, fontSize: font.base, color: colors.foreground }} numberOfLines={1}>
                        {cityName(item, locale)}
                      </Text>
                      {on && <Ionicons name="checkmark" size={18} color={colors.primary} />}
                    </Pressable>
                  );
                }}
              />
            )}
          </View>
        </View>
      </Modal>
    </View>
  );
}
