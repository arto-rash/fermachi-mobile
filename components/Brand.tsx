import { Ionicons } from "@expo/vector-icons";
import { View } from "react-native";
import { Text } from "react-native";
import { useT } from "@/lib/locale";
import { colors, font } from "@/theme";

/** Fermachi wordmark with the green leaf badge used across the web app. */
export function BrandMark({ size = 44, stacked = false }: { size?: number; stacked?: boolean }) {
  const t = useT();
  return (
    <View
      style={{
        flexDirection: stacked ? "column" : "row",
        alignItems: "center",
        gap: stacked ? 10 : 12,
      }}
    >
      <View
        style={{
          width: size,
          height: size,
          borderRadius: size * 0.28,
          backgroundColor: colors.primary,
          alignItems: "center",
          justifyContent: "center",
        }}
      >
        <Ionicons name="leaf" size={size * 0.55} color={colors.accent} />
      </View>
      <View style={{ alignItems: stacked ? "center" : "flex-start" }}>
        <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.foreground, letterSpacing: -0.3 }}>
          Fermachi
        </Text>
        <Text style={{ fontSize: font.xs, color: colors.muted, fontWeight: "600" }}>
          {t("brand.tagline")}
        </Text>
      </View>
    </View>
  );
}
