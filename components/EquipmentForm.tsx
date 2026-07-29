import { Ionicons, MaterialCommunityIcons } from "@expo/vector-icons";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useRouter } from "expo-router";
import { useEffect, useState } from "react";
import { Alert, Pressable, Text, View } from "react-native";
import { KeyboardAwareScroll } from "@/components/KeyboardAwareScroll";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { StepDots, StepPane, StepTitle, SummaryRow, WizardBar } from "@/components/Stepper";
import { Badge, Button, Card, Field, LoadingView, Muted, SectionHeader } from "@/components/ui";
import { ApiError } from "@/lib/api";
import { categoryName } from "@/lib/format";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { CatalogApi, EquipmentApi } from "@/lib/services";
import type { Category } from "@/lib/types";
import { colors, font, radius, shadow, spacing } from "@/theme";

type TypeChoice = number | "other" | null;

/**
 * Which service functions each equipment TYPE can perform (by category slug).
 * A tractor pulls implements but can't give agronomy advice; a drone only
 * sprays. Types absent here (and "Other") accept any service. Kept in sync with
 * the backend `EquipmentController::TYPE_FUNCTIONS`.
 */
const EQUIPMENT_FUNCTION_SLUGS: Record<string, string[]> = {
  tractor: ["plowing", "harrowing", "planting", "spraying", "baling", "transport"],
  harvester: ["harvesting"],
  drone: ["spraying"],
  "sprayer-rig": ["spraying"],
  irrigation: [],
};

/** A friendly icon per equipment type (categories aren't seeded with icons). */
const TYPE_ICONS: Record<string, keyof typeof MaterialCommunityIcons.glyphMap> = {
  tractor: "tractor",
  harvester: "tractor-variant",
  drone: "quadcopter",
  "sprayer-rig": "spray",
  irrigation: "water",
};
const OTHER_ICON: keyof typeof MaterialCommunityIcons.glyphMap = "dots-horizontal";

function iconFor(c: Category): keyof typeof MaterialCommunityIcons.glyphMap {
  return (c.icon as keyof typeof MaterialCommunityIcons.glyphMap) ?? TYPE_ICONS[c.slug] ?? "cog";
}

/** Allowed function slugs for a type, or null when any service is allowed. */
function allowedFunctionsFor(typeSlug: string | null): string[] | null {
  if (!typeSlug || typeSlug === "other") return null;
  return EQUIPMENT_FUNCTION_SLUGS[typeSlug] ?? null;
}

/** Create/edit a piece of machinery — a step-by-step wizard. Pass `id` to edit. */
export function EquipmentForm({ id }: { id?: number }) {
  const router = useRouter();
  const t = useT();
  const qc = useQueryClient();
  const insets = useSafeAreaInsets();
  const isEdit = id != null;

  // Equipment types are the `rental` categories (tractor, drone, …); functions
  // are the `service` categories (plowing, spraying, …).
  const types = useQuery({ queryKey: qk.categories("rental"), queryFn: () => CatalogApi.categories("rental") });
  const functions = useQuery({ queryKey: qk.categories("service"), queryFn: () => CatalogApi.categories("service") });
  const existing = useQuery({
    queryKey: qk.equipmentItem(id ?? 0),
    queryFn: () => EquipmentApi.get(id!),
    enabled: isEdit,
  });

  const [step, setStep] = useState(1);
  const [typeChoice, setTypeChoice] = useState<TypeChoice>(null);
  const [typeOther, setTypeOther] = useState("");
  const [name, setName] = useState("");
  const [serial, setSerial] = useState("");
  const [notes, setNotes] = useState("");
  const [fnIds, setFnIds] = useState<number[]>([]);
  const [errors, setErrors] = useState<Record<string, string>>({});

  // Prefill once the existing equipment loads (edit mode).
  useEffect(() => {
    const e = existing.data;
    if (!e) return;
    setTypeChoice(e.category_id ?? (e.type_other ? "other" : null));
    setTypeOther(e.type_other ?? "");
    setName(e.name);
    setSerial(e.serial_number ?? "");
    setNotes(e.notes ?? "");
    setFnIds(e.function_ids ?? []);
  }, [existing.data]);

  const save = useMutation({
    mutationFn: () => {
      const body = {
        name: name.trim(),
        serial_number: serial.trim() || null,
        category_id: typeof typeChoice === "number" ? typeChoice : null,
        type_other: typeChoice === "other" ? typeOther.trim() || null : null,
        function_ids: fnIds,
        notes: notes.trim() || null,
      };
      return isEdit ? EquipmentApi.update(id!, body) : EquipmentApi.create(body);
    },
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: qk.equipment });
      if (isEdit) qc.invalidateQueries({ queryKey: qk.equipmentItem(id!) });
      router.back();
    },
    onError: (e) => {
      if (e instanceof ApiError && e.errors) {
        const mapped: Record<string, string> = {};
        for (const [k, v] of Object.entries(e.errors)) mapped[k] = v[0];
        setErrors(mapped);
        // Bounce back to the field's step so the error is visible.
        if (mapped.name) setStep(2);
      } else {
        setStep(2);
        setErrors({ name: e instanceof Error ? e.message : t("equipment.saveFailed") });
      }
    },
  });

  const remove = useMutation({
    mutationFn: () => EquipmentApi.remove(id!),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: qk.equipment });
      router.back();
    },
  });

  function confirmDelete() {
    Alert.alert(t("equipment.remove"), t("equipment.deleteConfirm"), [
      { text: t("common.cancel"), style: "cancel" },
      { text: t("common.delete"), style: "destructive", onPress: () => remove.mutate() },
    ]);
  }

  function toggleFn(cid: number) {
    setFnIds((prev) => (prev.includes(cid) ? prev.filter((x) => x !== cid) : [...prev, cid]));
  }

  // Functions the currently-selected type can perform.
  const selectedType = typeof typeChoice === "number" ? types.data?.find((c) => c.id === typeChoice) : undefined;
  const selectedTypeSlug =
    typeof typeChoice === "number" ? (selectedType?.slug ?? null) : typeChoice === "other" ? "other" : null;
  const allowedSlugs = allowedFunctionsFor(selectedTypeSlug);
  const visibleFunctions = (functions.data ?? []).filter((c) => !allowedSlugs || allowedSlugs.includes(c.slug));

  function pickType(choice: TypeChoice) {
    setTypeChoice(choice);
    setErrors({});
    // Drop any selected functions the new type can't perform.
    const slug =
      typeof choice === "number"
        ? (types.data?.find((c) => c.id === choice)?.slug ?? null)
        : choice === "other"
          ? "other"
          : null;
    const allowed = allowedFunctionsFor(slug);
    if (allowed) {
      setFnIds((prev) =>
        prev.filter((fid) => {
          const s = functions.data?.find((c) => c.id === fid)?.slug;
          return s != null && allowed.includes(s);
        }),
      );
    }
    // Tapping a card moves straight to the details step (but "Other" waits so the
    // free-text name can be filled in place first).
    if (choice !== "other") setStep(2);
  }

  function next() {
    setErrors({});
    if (step === 1) {
      if (typeChoice == null) return setErrors({ type: t("equipment.pickType") });
      if (typeChoice === "other" && !typeOther.trim()) return setErrors({ type_other: t("common.required") });
      return setStep(2);
    }
    if (step === 2) {
      if (!name.trim()) return setErrors({ name: t("equipment.nameRequired") });
      return setStep(3);
    }
    // Final submit — re-check the earlier steps in case of jumps.
    if (typeChoice == null) {
      setStep(1);
      return setErrors({ type: t("equipment.pickType") });
    }
    if (!name.trim()) {
      setStep(2);
      return setErrors({ name: t("equipment.nameRequired") });
    }
    save.mutate();
  }

  function back() {
    setErrors({});
    setStep((s) => Math.max(1, s - 1));
  }

  const typeSummary =
    typeChoice === "other" ? typeOther.trim() || t("equipment.typeOther") : selectedType ? categoryName(selectedType.name, selectedType.slug) : "–";

  if (isEdit && existing.isLoading) return <LoadingView />;

  return (
    <View style={{ flex: 1 }}>
      <StepDots step={step} total={3} onJump={isEdit ? setStep : undefined} />
      <KeyboardAwareScroll
        contentContainerStyle={{ padding: spacing.lg, paddingTop: spacing.sm, paddingBottom: insets.bottom + 130, gap: spacing.lg }}
        bottomClearance={130}
      >
        {step === 1 && (
          <StepPane key="s1">
            <StepTitle>{t("equipment.typeStepTitle")}</StepTitle>
            <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
              {(types.data ?? []).map((c: Category) => (
                <TypeCard
                  key={c.id}
                  label={categoryName(c.name, c.slug)}
                  icon={iconFor(c)}
                  active={typeChoice === c.id}
                  onPress={() => pickType(c.id)}
                />
              ))}
              <TypeCard
                label={t("equipment.typeOther")}
                icon={OTHER_ICON}
                active={typeChoice === "other"}
                onPress={() => pickType("other")}
              />
            </View>
            {typeChoice === "other" && (
              <Field
                label={t("equipment.otherTypeLabel")}
                placeholder={t("equipment.otherTypePlaceholder")}
                value={typeOther}
                onChangeText={setTypeOther}
                error={errors.type_other}
                autoFocus
              />
            )}
            {errors.type && <Text style={{ color: colors.danger, fontSize: font.xs }}>{errors.type}</Text>}
          </StepPane>
        )}

        {step === 2 && (
          <StepPane key="s2">
            <StepTitle>{t("equipment.detailsStepTitle")}</StepTitle>
            <Card style={{ gap: spacing.md }}>
              <Field
                label={t("equipment.nameLabel")}
                placeholder={t("equipment.namePlaceholder")}
                value={name}
                onChangeText={setName}
                error={errors.name}
                required
              />
              <Field
                label={t("equipment.serialLabel")}
                placeholder={t("equipment.serialPlaceholder")}
                value={serial}
                onChangeText={setSerial}
                autoCapitalize="characters"
              />
              <Field
                label={t("equipment.notesLabel")}
                placeholder={t("equipment.notesPlaceholder")}
                value={notes}
                onChangeText={setNotes}
                multiline
                style={{ minHeight: 60, textAlignVertical: "top" }}
              />
            </Card>

            {/* Functions – only those the selected type can perform. */}
            {visibleFunctions.length > 0 && (
              <View style={{ gap: spacing.sm }}>
                <SectionHeader>{t("equipment.functionsLabel")}</SectionHeader>
                <Muted>{t("equipment.functionsHint")}</Muted>
                <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
                  {visibleFunctions.map((c: Category) => (
                    <Chip
                      key={c.id}
                      label={categoryName(c.name, c.slug)}
                      active={fnIds.includes(c.id)}
                      onPress={() => toggleFn(c.id)}
                    />
                  ))}
                </View>
              </View>
            )}
          </StepPane>
        )}

        {step === 3 && (
          <StepPane key="s3">
            <StepTitle>{t("book.stepConfirm")}</StepTitle>
            <Card style={{ gap: 2 }}>
              <SummaryRow icon="construct" label={t("equipment.typeLabel")} value={typeSummary} />
              <SummaryRow icon="pricetag" label={t("equipment.nameLabel")} value={name || "–"} />
              {fnIds.length > 0 && (
                <SummaryRow icon="build" label={t("equipment.functionsLabel")} value={t("equipment.functionsCount", { count: fnIds.length })} />
              )}
              {serial.trim() ? <SummaryRow icon="barcode" label={t("equipment.serialLabel")} value={serial.trim()} /> : null}
            </Card>

            {/* GPS – coming soon */}
            <Card style={{ gap: spacing.sm }}>
              <View style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between" }}>
                <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
                  <Ionicons name="navigate-circle-outline" size={18} color={colors.primary} />
                  <Text style={{ fontSize: font.base, fontWeight: "700", color: colors.foreground }}>
                    {t("equipment.trackingLabel")}
                  </Text>
                </View>
                <Badge label={t("equipment.trackingComingSoon")} tone="amber" />
              </View>
              <Muted>{t("equipment.trackingNote")}</Muted>
            </Card>

            {isEdit && (
              <Button
                title={t("equipment.remove")}
                icon="trash-outline"
                variant="danger"
                full
                loading={remove.isPending}
                onPress={confirmDelete}
              />
            )}
          </StepPane>
        )}
      </KeyboardAwareScroll>

      <WizardBar
        onBack={step > 1 ? back : undefined}
        nextLabel={step < 3 ? t("common.continue") : t("equipment.save")}
        nextIcon={step < 3 ? "chevron-forward" : "checkmark"}
        nextDisabled={step === 1 && typeChoice == null}
        nextLoading={save.isPending}
        onNext={next}
      />
    </View>
  );
}

/** Illustrated type card (same visual language as the register sector picker). */
function TypeCard({
  label,
  icon,
  active,
  onPress,
}: {
  label: string;
  icon: keyof typeof MaterialCommunityIcons.glyphMap;
  active: boolean;
  onPress: () => void;
}) {
  return (
    <Pressable
      onPress={onPress}
      style={{
        flexGrow: 1,
        flexBasis: "46%",
        backgroundColor: colors.card,
        borderWidth: 2,
        borderColor: active ? colors.primary : colors.border,
        borderRadius: radius.xl,
        paddingVertical: spacing.lg,
        paddingHorizontal: spacing.md,
        alignItems: "center",
        gap: spacing.sm,
        ...(active ? shadow.card : null),
      }}
    >
      {active && (
        <View style={{ position: "absolute", top: 8, right: 8, width: 22, height: 22, borderRadius: 11, backgroundColor: colors.primary, alignItems: "center", justifyContent: "center" }}>
          <Ionicons name="checkmark" size={14} color="#fff" />
        </View>
      )}
      <View style={{ width: 54, height: 54, borderRadius: 27, backgroundColor: active ? colors.primary : colors.primarySoft, alignItems: "center", justifyContent: "center" }}>
        <MaterialCommunityIcons name={icon} size={28} color={active ? "#fff" : colors.primary} />
      </View>
      <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.foreground, textAlign: "center" }} numberOfLines={2}>
        {label}
      </Text>
    </Pressable>
  );
}

function Chip({ label, active, onPress }: { label: string; active: boolean; onPress: () => void }) {
  return (
    <Pressable
      onPress={onPress}
      style={{
        backgroundColor: active ? colors.primary : colors.card,
        borderWidth: 1,
        borderColor: active ? colors.primary : colors.border,
        borderRadius: radius.pill,
        paddingVertical: 8,
        paddingHorizontal: 14,
      }}
    >
      <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>{label}</Text>
    </Pressable>
  );
}
