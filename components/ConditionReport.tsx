import { Text, View } from "react-native";
import { Badge, Body, Card, InfoRow, Muted, SectionHeader } from "@/components/ui";
import { useT } from "@/lib/locale";
import { titleCase } from "@/lib/format";
import { colors, font, spacing, type StatusTone } from "@/theme";

/** Attribute keys the report presents itself; the rest show as plain specs. */
export const REPORTED_KEYS = ["make", "model", "year", "hours", "serial_number", "maintenance_history", "condition"];

const COMPONENT_KEY: Record<string, string> = {
  engine: "auction.componentEngine",
  transmission: "auction.componentTransmission",
  hydraulics: "auction.componentHydraulics",
  undercarriage: "auction.componentUndercarriage",
  cab_electrics: "auction.componentCabElectrics",
  tyres: "auction.componentTyres",
};

const RATING_KEY: Record<string, string> = {
  works: "auction.ratingWorks",
  repair: "auction.ratingRepair",
  broken: "auction.ratingBroken",
  unknown: "auction.ratingUnknown",
};

const RATING_TONE: Record<string, StatusTone> = {
  works: "green",
  repair: "amber",
  broken: "red",
  unknown: "gray",
};

/**
 * What a buyer who cannot come and look is actually buying: the machine's
 * identity, its hours, what has been done to it, and how each key component
 * rated at inspection. The brief calls this the buyer's assurance, so it
 * stands on its own rather than being lost among the specs.
 */
export function ConditionReport({ attributes }: { attributes: Record<string, unknown> }) {
  const t = useT();
  const condition = (attributes.condition ?? {}) as Record<string, string>;
  const maintenance =
    typeof attributes.maintenance_history === "string" ? attributes.maintenance_history : null;
  const components = Object.entries(condition);

  const machine: { label: string; value: string }[] = [];
  const push = (key: string, labelKey: string, suffix = "") => {
    const v = attributes[key];
    if (v !== undefined && v !== null && v !== "") {
      machine.push({ label: t(labelKey), value: `${v}${suffix}` });
    }
  };
  push("make", "auction.make");
  push("model", "auction.model");
  push("year", "auction.year");
  push("hours", "auction.hours");
  push("serial_number", "auction.serialNumber");

  if (machine.length === 0 && components.length === 0 && !maintenance) return null;

  return (
    <Card style={{ gap: spacing.sm }}>
      <SectionHeader>{t("auction.machine")}</SectionHeader>
      {components.length > 0 ? <Muted>{t("auction.conditionHint")}</Muted> : null}

      {machine.map((row) => (
        <InfoRow key={row.label} icon="information-circle-outline" label={row.label} value={row.value} />
      ))}

      {components.length > 0 && (
        <View style={{ gap: spacing.sm, marginTop: spacing.sm }}>
          <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.foreground }}>
            {t("auction.condition")}
          </Text>
          {components.map(([key, rating]) => (
            <View
              key={key}
              style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between", gap: spacing.sm }}
            >
              <Text style={{ flex: 1, fontSize: font.sm, color: colors.foreground }}>
                {COMPONENT_KEY[key] ? t(COMPONENT_KEY[key]) : titleCase(key)}
              </Text>
              <Badge label={t(RATING_KEY[rating] ?? RATING_KEY.unknown)} tone={RATING_TONE[rating] ?? "gray"} />
            </View>
          ))}
        </View>
      )}

      {maintenance ? (
        <View style={{ gap: 4, marginTop: spacing.sm }}>
          <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.foreground }}>
            {t("auction.maintenance")}
          </Text>
          <Body style={{ color: colors.muted }}>{maintenance}</Body>
        </View>
      ) : null}
    </Card>
  );
}

/** What the lot is worth buying for, as a badge. */
export function LotGradeBadge({ grade }: { grade?: string | null }) {
  const t = useT();
  if (!grade) return null;

  const label: Record<string, string> = {
    reparable: "auction.gradeReparable",
    parts: "auction.gradeParts",
    scrap: "auction.gradeScrap",
  };
  const tone: Record<string, StatusTone> = { reparable: "green", parts: "amber", scrap: "gray" };

  return <Badge label={t(label[grade] ?? label.reparable)} tone={tone[grade] ?? "gray"} />;
}
