import { Ionicons, MaterialCommunityIcons } from "@expo/vector-icons";
import { Stack, useRouter } from "expo-router";
import { ScrollView, Text, View } from "react-native";
import { conditionLabel } from "@/components/WeatherBanner";
import { Button, Card, EmptyState, LoadingView } from "@/components/ui";
import { useFarmWeather } from "@/lib/useFarmWeather";
import { useLocale, useT } from "@/lib/locale";
import type { WeatherCondition } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

type Ion = keyof typeof Ionicons.glyphMap;

const CONDITION_ICON: Record<WeatherCondition, Ion> = {
  clear: "sunny-outline",
  partly_cloudy: "partly-sunny-outline",
  cloudy: "cloudy-outline",
  rain: "rainy-outline",
  storm: "thunderstorm-outline",
  snow: "snow-outline",
  fog: "cloudy-outline",
};

const INTL: Record<string, string> = { az: "az-AZ", en: "en-GB", ru: "ru-RU" };

/** The forecast in full for the land the member farms. */
export default function WeatherScreen() {
  const t = useT();
  const { locale } = useLocale();
  const router = useRouter();
  const { weather: w, loading, needsLocation, asking, denied, ask } = useFarmWeather();

  if (loading) return <LoadingView />;

  if (!w) {
    return (
      <>
        <Stack.Screen options={{ title: t("weather.title") }} />
        <View style={{ flex: 1, backgroundColor: colors.background }}>
          <EmptyState
            icon="cloudy-outline"
            title={t("weather.unavailable")}
            message={denied ? t("weather.askDenied") : t("weather.askBlurb")}
            action={
              needsLocation && !denied ? (
                <Button
                  title={t("weather.askAction")}
                  icon="navigate-outline"
                  loading={asking}
                  onPress={ask}
                />
              ) : (
                <Button title={t("nav.myFarms")} icon="map-outline" onPress={() => router.push("/(tabs)/farms")} />
              )
            }
          />
        </View>
      </>
    );
  }

  const dayName = (iso: string, i: number) => {
    if (i === 0) return t("weather.today");
    if (i === 1) return t("weather.tomorrow");
    return new Date(iso).toLocaleDateString(INTL[locale] ?? "az-AZ", { weekday: "short" });
  };

  return (
    <>
      <Stack.Screen options={{ title: t("weather.title") }} />
      <ScrollView
        style={{ flex: 1, backgroundColor: colors.background }}
        contentContainerStyle={{ padding: spacing.lg, gap: spacing.md }}
      >
        <Text style={{ fontSize: font.sm, color: colors.muted }}>
          {w.place ? t("weather.forFarm", { name: w.place }) : t("weather.nearYou")}
        </Text>

        <Card style={{ padding: spacing.lg, flexDirection: "row", alignItems: "center", gap: spacing.md }}>
          <View
            style={{
              width: 56,
              height: 56,
              borderRadius: radius.lg,
              backgroundColor: colors.primarySoft,
              alignItems: "center",
              justifyContent: "center",
            }}
          >
            <Ionicons name={CONDITION_ICON[w.condition] ?? "cloudy-outline"} size={28} color={colors.primary} />
          </View>
          <View style={{ flex: 1 }}>
            <Text style={{ fontSize: font.xxl, fontWeight: "800", color: colors.foreground }}>
              {w.temperature_c}°
            </Text>
            <Text style={{ fontSize: font.sm, color: colors.muted }}>
              {conditionLabel(t, w.condition)} · {t("weather.feelsLike", { t: w.feels_like_c })}
            </Text>
          </View>
        </Card>

        {/* The advice is why this screen is worth opening, so it stands alone. */}
        <Card style={{ padding: spacing.lg, flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
          <MaterialCommunityIcons name="information-outline" size={18} color={colors.primary} />
          <Text style={{ flex: 1, fontSize: font.base, fontWeight: "700", color: colors.foreground }}>
            {w.advice.message}
          </Text>
        </Card>

        <Card style={{ padding: spacing.lg, flexDirection: "row", flexWrap: "wrap", gap: spacing.lg }}>
          <Text style={{ fontSize: font.sm, color: colors.muted }}>
            {t("weather.wind", { kmh: w.wind_kmh })}
          </Text>
          <Text style={{ fontSize: font.sm, color: colors.muted }}>
            {t("weather.humidity", { pct: w.humidity })}
          </Text>
          {w.days[0] && (
            <Text style={{ fontSize: font.sm, color: colors.muted }}>
              {t("weather.nightLow", { t: w.days[0].min_c })}
            </Text>
          )}
        </Card>

        {w.days.length > 0 && (
          <Card style={{ paddingVertical: spacing.sm }}>
            <Text
              style={{
                paddingHorizontal: spacing.lg,
                paddingVertical: spacing.sm,
                fontSize: font.sm,
                fontWeight: "700",
                color: colors.foreground,
              }}
            >
              {t("weather.outlook")}
            </Text>
            {w.days.map((d, i) => (
              <View
                key={d.date}
                style={{
                  flexDirection: "row",
                  alignItems: "center",
                  gap: spacing.md,
                  paddingHorizontal: spacing.lg,
                  paddingVertical: spacing.sm,
                  borderTopWidth: 1,
                  borderTopColor: colors.borderSoft,
                }}
              >
                <Text style={{ width: 72, fontSize: font.sm, fontWeight: "700", color: colors.foreground }}>
                  {dayName(d.date, i)}
                </Text>
                <Ionicons name={CONDITION_ICON[d.condition] ?? "cloudy-outline"} size={18} color={colors.primary} />
                <Text style={{ flex: 1, fontSize: font.sm, color: colors.muted }} numberOfLines={1}>
                  {d.rain_chance > 0
                    ? t("weather.rainChance", { pct: d.rain_chance })
                    : conditionLabel(t, d.condition)}
                </Text>
                <Text style={{ fontSize: font.sm, color: colors.foreground, fontWeight: "700" }}>{d.max_c}°</Text>
                <Text style={{ fontSize: font.sm, color: colors.muted }}>{d.min_c}°</Text>
              </View>
            ))}
          </Card>
        )}

        {/* Their free tier is free on condition we say where it came from. */}
        <Text style={{ fontSize: font.xs, color: colors.mutedSoft }}>{t("weather.attribution")}</Text>
      </ScrollView>
    </>
  );
}
