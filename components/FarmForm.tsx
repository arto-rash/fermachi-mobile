import { useMutation, useQueryClient } from "@tanstack/react-query";
import { useRouter } from "expo-router";
import { useEffect, useMemo, useRef, useState } from "react";
import { Alert, Switch, Text, View } from "react-native";
import { KeyboardAwareScroll } from "@/components/KeyboardAwareScroll";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { MapPicker, type PointResult, type PolygonResult } from "@/components/MapPicker";
import { StepDots, StepPane, StepTitle, SummaryRow, WizardBar } from "@/components/Stepper";
import { Button, Field, Muted } from "@/components/ui";
import { ApiError } from "@/lib/api";
import { DEFAULT_CENTER, getCurrentLocation, type LngLat, reverseGeocodeRegion } from "@/lib/geo";
import { useLocale } from "@/lib/locale";
import { FarmApi, type FarmBody } from "@/lib/services";
import type { Farm } from "@/lib/types";
import { colors, font, spacing } from "@/theme";

/**
 * Shared create/edit farm form. The map is the source of truth for location:
 * it defaults to a single point at the user's current location, with an
 * optional "draw field boundary" toggle that switches the picker to polygon mode.
 */
export function FarmForm({ farm }: { farm?: Farm }) {
  const router = useRouter();
  const { t, locale } = useLocale();
  const qc = useQueryClient();
  const insets = useSafeAreaInsets();
  const editing = farm != null;

  const [step, setStep] = useState(1);
  const [name, setName] = useState(farm?.name ?? "");
  const [crop, setCrop] = useState(farm?.primary_crop ?? "");
  const [soil, setSoil] = useState(farm?.soil_type ?? "");
  const [notes, setNotes] = useState(farm?.notes ?? "");
  const [size, setSize] = useState(farm?.size_hectares != null ? String(farm.size_hectares) : "");
  // Auto-filled region from reverse geocoding (or kept from the existing farm).
  const [region, setRegion] = useState<string | null>(farm?.region ?? null);

  // Drawing is opt-in. An existing boundary turns it on automatically.
  const [drawing, setDrawing] = useState(Boolean(farm?.boundary));
  const [poly, setPoly] = useState<PolygonResult | null>(null);

  // Single-point selection (the default mode).
  const initialPoint = useMemo<PointResult | null>(
    () => (farm ? { lat: Number(farm.latitude), lng: Number(farm.longitude) } : null),
    [farm],
  );
  const [point, setPoint] = useState<PointResult | null>(initialPoint);

  // Map center: existing farm coords, else the device location (resolved async).
  const [center, setCenter] = useState<LngLat>(
    farm ? [Number(farm.longitude), Number(farm.latitude)] : DEFAULT_CENTER,
  );
  const [locating, setLocating] = useState(!editing);
  const [errors, setErrors] = useState<Record<string, string>>({});
  // Suspend the form's scroll while a finger is on the map so it pans freely.
  const [mapActive, setMapActive] = useState(false);

  // On a new farm, resolve the current location once and drop the marker there.
  useEffect(() => {
    if (editing) return;
    let cancelled = false;
    (async () => {
      const loc = await getCurrentLocation();
      if (cancelled) return;
      setCenter(loc.center);
      if (loc.fromDevice) setPoint({ lat: loc.lat, lng: loc.lng });
      setLocating(false);
    })();
    return () => {
      cancelled = true;
    };
  }, [editing]);

  // Reverse-geocode whenever the chosen coordinates change (non-blocking).
  const lastGeocoded = useRef<string>("");
  const coords = useMemo(() => {
    if (drawing && poly) return { lat: poly.centroid[1], lng: poly.centroid[0] };
    if (point) return { lat: point.lat, lng: point.lng };
    return null;
  }, [drawing, poly, point]);

  useEffect(() => {
    if (!coords) return;
    const key = `${coords.lat.toFixed(4)},${coords.lng.toFixed(4)}`;
    if (key === lastGeocoded.current) return;
    // The point moved: drop the now-stale region so a wrong one is never shown or
    // saved while the fresh lookup is in flight (#21). Keep an edited farm's saved
    // region on the very first pass (before any user move).
    if (lastGeocoded.current !== "") setRegion(null);
    lastGeocoded.current = key;
    let cancelled = false;
    (async () => {
      const r = await reverseGeocodeRegion(coords.lat, coords.lng, locale);
      if (!cancelled && r) setRegion(r);
    })();
    return () => {
      cancelled = true;
    };
  }, [coords, locale]);

  // When editing a farm that already has a boundary, keep it if the user turns
  // the toggle on but doesn't redraw – so "edit just the name" still works.
  const keepExistingBoundary = drawing && !poly && editing && farm?.boundary != null;

  const mutation = useMutation({
    mutationFn: () => {
      const usePoly = drawing && poly;
      let latitude: number;
      let longitude: number;
      let boundary: FarmBody["boundary"] = null;
      let sizeNum: number | null;

      if (usePoly) {
        latitude = poly.centroid[1];
        longitude = poly.centroid[0];
        boundary = poly.boundary;
        sizeNum = poly.areaHectares; // polygon area wins
      } else if (keepExistingBoundary) {
        latitude = Number(farm!.latitude);
        longitude = Number(farm!.longitude);
        boundary = farm!.boundary;
        sizeNum = farm!.size_hectares ?? null;
      } else {
        latitude = point!.lat;
        longitude = point!.lng;
        sizeNum = size.trim() ? parseFloat(size) : null; // optional manual size
      }

      const body: FarmBody = {
        name: name.trim(),
        latitude,
        longitude,
        size_hectares: Number.isFinite(sizeNum as number) ? (sizeNum as number) : null,
        region,
        primary_crop: crop.trim() || null,
        soil_type: soil.trim() || null,
        notes: notes.trim() || null,
        boundary,
      };
      return editing ? FarmApi.update(farm!.id, body) : FarmApi.create(body);
    },
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ["farms"] });
      if (editing) qc.invalidateQueries({ queryKey: ["farm", farm!.id] });
      router.back();
    },
    onError: (e) => {
      if (e instanceof ApiError && e.errors) {
        const mapped: Record<string, string> = {};
        for (const [k, v] of Object.entries(e.errors)) mapped[k] = v[0];
        setErrors(mapped);
      } else {
        setErrors({ name: e instanceof Error ? e.message : t("common.failed") });
      }
    },
  });

  const deleteMutation = useMutation({
    mutationFn: () => FarmApi.remove(farm!.id),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ["farms"] });
      router.back();
    },
    onError: (e) => Alert.alert(t("farms.couldNotDelete"), e instanceof Error ? e.message : t("common.error")),
  });

  function confirmDelete() {
    Alert.alert(t("farms.deleteFarm"), t("farms.deleteFarmConfirm"), [
      { text: t("common.cancel"), style: "cancel" },
      { text: t("common.delete"), style: "destructive", onPress: () => deleteMutation.mutate() },
    ]);
  }

  function validateLocation(): Record<string, string> {
    const e: Record<string, string> = {};
    if (!name.trim()) e.name = t("common.required");
    if (drawing) {
      if (!poly && !keepExistingBoundary) e.boundary = t("farms.drawBoundaryFirst");
    } else if (!point) {
      e.location = t("farms.pickLocationFirst");
    }
    return e;
  }

  function goNext() {
    setErrors({});
    if (step === 1) {
      const e = validateLocation();
      if (Object.keys(e).length) return setErrors(e);
      return setStep(2);
    }
    if (step === 2) return setStep(3);
    // Final submit — re-check the location step in case of an edit-mode jump.
    const e = validateLocation();
    if (Object.keys(e).length) {
      setStep(1);
      return setErrors(e);
    }
    mutation.mutate();
  }

  function goBack() {
    setErrors({});
    setStep((s) => Math.max(1, s - 1));
  }

  // Human-readable location summary for the confirm step.
  const locationSummary = drawing
    ? poly
      ? `${poly.areaHectares.toFixed(2)} ${t("common.ha")}`
      : keepExistingBoundary
        ? t("farms.boundary")
        : "–"
    : point
      ? `${point.lat.toFixed(4)}, ${point.lng.toFixed(4)}`
      : "–";

  return (
    <View style={{ flex: 1 }}>
      <StepDots step={step} total={3} onJump={editing ? setStep : undefined} />
      <KeyboardAwareScroll
        contentContainerStyle={{ padding: spacing.lg, paddingTop: spacing.sm, paddingBottom: insets.bottom + 130, gap: spacing.lg }}
        scrollEnabled={!mapActive}
        bottomClearance={130}
      >
        {step === 1 && (
          <StepPane key="s1">
            <StepTitle>{t("farms.stepLocationTitle")}</StepTitle>
            <Field label={t("farms.farmName")} placeholder={t("farms.farmNamePlaceholder")} value={name} onChangeText={setName} error={errors.name} required />

            {/* Location: point by default, polygon when "draw boundary" is on. */}
            <View style={{ gap: spacing.sm }}>
              <View style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between" }}>
                <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>
                  {drawing ? t("farms.boundary") : t("common.location")}
                </Text>
                <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
                  <Text style={{ fontSize: font.sm, color: colors.muted }}>{t("farms.drawFieldBoundary")}</Text>
                  <Switch
                    value={drawing}
                    onValueChange={setDrawing}
                    trackColor={{ true: colors.primary, false: colors.border }}
                  />
                </View>
              </View>

              <Muted>{drawing ? t("farms.boundaryHint") : t("farms.pointHint")}</Muted>

              {!locating && !editing && !point && <Muted>{t("farms.locationUnavailable")}</Muted>}

              {drawing ? (
                <MapPicker
                  mode="polygon"
                  center={center}
                  initialBoundary={farm?.boundary ?? null}
                  onChange={setPoly}
                  onInteractingChange={setMapActive}
                  style={{ height: 340 }}
                />
              ) : (
                <MapPicker
                  mode="point"
                  center={center}
                  initialPoint={point}
                  onChange={setPoint}
                  onInteractingChange={setMapActive}
                  style={{ height: 340 }}
                />
              )}

              {drawing && poly ? (
                <Muted>
                  {t("farms.drawnArea")}: {poly.areaHectares.toFixed(2)} {t("common.ha")} · {t("farms.coordinates")}: {poly.centroid[1].toFixed(4)}, {poly.centroid[0].toFixed(4)}
                </Muted>
              ) : !drawing && point ? (
                <Muted>
                  {t("map.locationSelected")}: {point.lat.toFixed(4)}, {point.lng.toFixed(4)}
                </Muted>
              ) : null}

              {region && (
                <Muted>
                  {t("farms.region")}: {region}
                </Muted>
              )}
              {(errors.boundary || errors.location) && (
                <Text style={{ fontSize: font.xs, color: colors.danger }}>{errors.boundary || errors.location}</Text>
              )}
            </View>
          </StepPane>
        )}

        {step === 2 && (
          <StepPane key="s2">
            <StepTitle>{t("farms.stepDetailsTitle")}</StepTitle>
            {/* Manual size only when no boundary is drawn – and it's optional. */}
            {!drawing && (
              <Field
                label={`${t("farms.sizeHectares")} ${t("common.optional")}`}
                placeholder={t("farms.sizePlaceholder")}
                keyboardType="decimal-pad"
                value={size}
                onChangeText={setSize}
                error={errors.size_hectares}
              />
            )}
            <Field label={t("farms.primaryCrop")} placeholder={t("farms.cropPlaceholder")} value={crop} onChangeText={setCrop} error={errors.primary_crop} />
            <Field label={t("farms.soilType")} placeholder={t("farms.soilTypePlaceholder")} value={soil} onChangeText={setSoil} error={errors.soil_type} />
            <Field
              label={t("farms.notes")}
              placeholder={t("farms.notesPlaceholder")}
              value={notes}
              onChangeText={setNotes}
              error={errors.notes}
              multiline
              style={{ minHeight: 80, textAlignVertical: "top" }}
            />
          </StepPane>
        )}

        {step === 3 && (
          <StepPane key="s3">
            <StepTitle>{t("book.stepConfirm")}</StepTitle>
            <View style={{ backgroundColor: colors.card, borderRadius: 16, borderWidth: 1, borderColor: colors.border, padding: spacing.md, gap: 2 }}>
              <SummaryRow icon="leaf" label={t("farms.farmName")} value={name || "–"} />
              <SummaryRow icon="location" label={t("common.location")} value={locationSummary} />
              {region ? <SummaryRow icon="map" label={t("farms.region")} value={region} /> : null}
              {crop.trim() ? <SummaryRow icon="nutrition" label={t("farms.primaryCrop")} value={crop.trim()} /> : null}
            </View>

            {editing && (
              <Button
                title={t("farms.deleteFarm")}
                icon="trash-outline"
                variant="danger"
                full
                loading={deleteMutation.isPending}
                onPress={confirmDelete}
              />
            )}
          </StepPane>
        )}
      </KeyboardAwareScroll>

      <WizardBar
        onBack={step > 1 ? goBack : undefined}
        nextLabel={step < 3 ? t("common.continue") : editing ? t("farms.saveChanges") : t("farms.saveFarm")}
        nextIcon={step < 3 ? "chevron-forward" : "checkmark"}
        nextLoading={mutation.isPending}
        onNext={goNext}
      />
    </View>
  );
}
