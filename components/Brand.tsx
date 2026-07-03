import { View } from "react-native";
import { Text } from "react-native";
import { LogoMark } from "@/components/LogoMark";
import { useT } from "@/lib/locale";
import { colors, font } from "@/theme";

/** Fermachi lockup: the tile mark + wordmark, used on onboarding/auth surfaces. */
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
      <LogoMark size={size} />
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
