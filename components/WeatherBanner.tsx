import { Ionicons, MaterialCommunityIcons } from "@expo/vector-icons";
import { Text, View } from "react-native";
import { Bouncy } from "@/components/Bouncy";
import { useT } from "@/lib/locale";
import { useFarmWeather } from "@/lib/useFarmWeather";
import type { WeatherAdviceKey, WeatherCondition } from "@/lib/types";
import { colors, font, radius, shadow, spacing } from "@/theme";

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

/** Ionicons has no wind glyph, so that one rule borrows MaterialCommunityIcons. */
const ADVICE_ICON: Partial<Record<WeatherAdviceKey, Ion>> = {
  frost: "snow-outline",
  rain: "rainy-outline",
  heat: "sunny-outline",
};

export function conditionLabel(t: ReturnType<typeof useT>, condition: string): string {
  const key = condition
    .split("_")
    .map((p, i) => (i === 0 ? p : p[0].toUpperCase() + p.slice(1)))
    .join("");
  return t(`weather.condition${key[0].toUpperCase()}${key.slice(1)}`);
}

/**
 * Today's weather for the land the member farms.
 *
 * Leads with the line that changes a decision rather than the temperature, and
 * renders nothing at all when there is no farm, no coordinates or no provider.
 */
export function WeatherBanner({ onPress }: { onPress: () => void }) {
  const t = useT();
  const { weather: data, needsLocation, asking, denied, ask } = useFarmWeather();

  // Nothing on the account to forecast for: offer the phone's location rather
  // than showing an empty space. The prompt only fires on a tap.
  if (!data) {
    if (!needsLocation || denied) return null;

    return (
      <Bouncy
        onPress={ask}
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
          <Ionicons name={asking ? "navigate" : "navigate-outline"} size={22} color={colors.primary} />
        </View>
        <View style={{ flex: 1, gap: 2 }}>
          <Text style={{ fontSize: font.md, fontWeight: "800", color: colors.foreground }}>
            {t("weather.askTitle")}
          </Text>
          <Text style={{ fontSize: font.sm, color: colors.muted }} numberOfLines={2}>
            {t("weather.askBlurb")}
          </Text>
        </View>
        <Ionicons name="chevron-forward" size={20} color={colors.mutedSoft} />
      </Bouncy>
    );
  }

  const isWind = data.advice.key === "wind";
  const icon = ADVICE_ICON[data.advice.key] ?? CONDITION_ICON[data.condition] ?? "cloudy-outline";
  const where = data.place ?? t("weather.nearYou");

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
        {isWind ? (
          <MaterialCommunityIcons name="weather-windy" size={22} color={colors.primary} />
        ) : (
          <Ionicons name={icon} size={22} color={colors.primary} />
        )}
      </View>
      <View style={{ flex: 1, gap: 2 }}>
        <Text style={{ fontSize: font.md, fontWeight: "800", color: colors.foreground }}>
          {data.temperature_c}° {conditionLabel(t, data.condition)}
        </Text>
        <Text style={{ fontSize: font.sm, color: colors.muted }} numberOfLines={2}>
          {where} · {data.advice.message}
        </Text>
      </View>
      <Ionicons name="chevron-forward" size={20} color={colors.mutedSoft} />
    </Bouncy>
  );
}
