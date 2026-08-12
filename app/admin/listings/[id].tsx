import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Image } from "expo-image";
import { Stack, useLocalSearchParams, useRouter } from "expo-router";
import { useMemo, useState } from "react";
import { Pressable, StyleSheet, Text, View } from "react-native";
import { KeyboardAwareScroll } from "@/components/KeyboardAwareScroll";
import { ModerationBadge, priceLabel } from "@/components/cards";
import { Button, Card, ErrorView, Field, LoadingView, Muted, SectionHeader } from "@/components/ui";
import { categoryName } from "@/lib/format";
import { useT } from "@/lib/locale";
import { AdminApi } from "@/lib/services";
import { colors, font, radius, spacing } from "@/theme";

export default function AdminListingReview() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const listingId = Number(id);
  const t = useT();
  const qc = useQueryClient();
  const router = useRouter();
  const [message, setMessage] = useState("");
  const [removed, setRemoved] = useState<Record<string, boolean>>({});
  const [photosReason, setPhotosReason] = useState("");
  const [error, setError] = useState<string | null>(null);

  const q = useQuery({
    queryKey: ["admin", "listing", listingId],
    queryFn: () => AdminApi.listing(listingId),
    enabled: Number.isFinite(listingId),
  });

  const photos = useMemo(() => {
    const l = q.data;
    if (!l) return [] as string[];
    return l.photos?.length ? l.photos : l.photo_url ? [l.photo_url] : [];
  }, [q.data]);

  const invalidate = () => {
    qc.invalidateQueries({ queryKey: ["admin"] });
    qc.invalidateQueries({ queryKey: ["listings"] });
  };
  const removedCount = photos.filter((p) => removed[p]).length;
  const approve = useMutation({
    mutationFn: () =>
      AdminApi.approveListing(listingId, {
        note: message.trim() || undefined,
        photos: photos.filter((p) => !removed[p]),
        photos_reason: removedCount > 0 ? photosReason.trim() : undefined,
      }),
    onSuccess: () => {
      invalidate();
      router.back();
    },
    onError: (e) => setError(e instanceof Error ? e.message : t("common.error")),
  });
  const reject = useMutation({
    mutationFn: () => AdminApi.rejectListing(listingId, message.trim()),
    onSuccess: () => {
      invalidate();
      router.back();
    },
    onError: (e) => setError(e instanceof Error ? e.message : t("common.error")),
  });

  function doApprove() {
    if (removedCount > 0 && !photosReason.trim()) {
      setError(t("admin.needPhotosReason"));
      return;
    }
    setError(null);
    approve.mutate();
  }
  function doReject() {
    if (!message.trim()) {
      setError(t("admin.needRejectMessage"));
      return;
    }
    setError(null);
    reject.mutate();
  }

  if (q.isLoading) return <LoadingView />;
  if (q.isError || !q.data) {
    return <ErrorView message={q.error instanceof Error ? q.error.message : t("common.error")} onRetry={() => q.refetch()} />;
  }
  const l = q.data;
  const busy = approve.isPending || reject.isPending;

  return (
    <>
      <Stack.Screen options={{ title: l.title }} />
      <KeyboardAwareScroll contentContainerStyle={{ padding: spacing.lg, gap: spacing.lg, paddingBottom: spacing.xl * 2 }}>
        <ModerationBadge status={l.approval_status} showApproved />

        {photos.length > 0 && (
          <View>
            <SectionHeader>{t("admin.photos")}</SectionHeader>
            <Muted style={{ marginBottom: spacing.sm }}>{t("admin.photosHint")}</Muted>
            <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
              {photos.map((p) => {
                const isRemoved = !!removed[p];
                return (
                  <Pressable
                    key={p}
                    onPress={() => setRemoved((r) => ({ ...r, [p]: !r[p] }))}
                    style={{ width: "31%", aspectRatio: 1 }}
                  >
                    <Image
                      source={{ uri: p }}
                      style={{ width: "100%", height: "100%", borderRadius: radius.md, opacity: isRemoved ? 0.3 : 1 }}
                      contentFit="contain"
                    />
                    {isRemoved && (
                      <View style={[StyleSheet.absoluteFillObject, { alignItems: "center", justifyContent: "center" }]}>
                        <View style={{ backgroundColor: colors.danger, borderRadius: radius.sm, paddingHorizontal: 6, paddingVertical: 2 }}>
                          <Text style={{ color: "#fff", fontSize: 11, fontWeight: "700" }}>{t("admin.removed")}</Text>
                        </View>
                      </View>
                    )}
                  </Pressable>
                );
              })}
            </View>
          </View>
        )}

        <View>
          <SectionHeader>{t("admin.details")}</SectionHeader>
          <Card style={{ gap: spacing.sm }}>
            <Row label={t("admin.seller")} value={l.provider?.name ?? ""} />
            <Row label={t("newListing.category")} value={categoryName(l.category?.name, l.category?.slug)} />
            <Row label={t("newListing.price")} value={priceLabel(l, t)} />
            {l.description ? (
              <Text style={{ color: colors.foreground, fontSize: font.sm, marginTop: 4 }}>{l.description}</Text>
            ) : null}
          </Card>
        </View>

        {removedCount > 0 && (
          <View style={{ backgroundColor: "#fdf3df", borderColor: "#eccf8a", borderWidth: 1, borderRadius: radius.md, padding: spacing.md }}>
            <Field
              label={`${t("admin.photosReason")} *`}
              placeholder={t("admin.photosReasonPlaceholder")}
              value={photosReason}
              onChangeText={setPhotosReason}
              multiline
              style={{ minHeight: 60, textAlignVertical: "top" }}
            />
          </View>
        )}

        <Field
          label={t("admin.message")}
          placeholder={t("admin.messagePlaceholder")}
          value={message}
          onChangeText={setMessage}
          multiline
          style={{ minHeight: 70, textAlignVertical: "top" }}
        />

        {error && (
          <View style={{ backgroundColor: colors.dangerSoft, borderRadius: radius.md, padding: spacing.md }}>
            <Text style={{ color: colors.danger, fontSize: font.sm }}>{error}</Text>
          </View>
        )}

        <View style={{ flexDirection: "row", gap: spacing.sm }}>
          <View style={{ flex: 1 }}>
            <Button title={t("admin.approve")} icon="checkmark" full loading={approve.isPending} disabled={busy} onPress={doApprove} />
          </View>
          <View style={{ flex: 1 }}>
            <Button title={t("admin.reject")} icon="close" variant="danger" full loading={reject.isPending} disabled={busy} onPress={doReject} />
          </View>
        </View>
      </KeyboardAwareScroll>
    </>
  );
}

function Row({ label, value }: { label: string; value: string }) {
  return (
    <View style={{ flexDirection: "row", justifyContent: "space-between", gap: spacing.md }}>
      <Text style={{ color: colors.muted, fontSize: font.sm }}>{label}</Text>
      <Text style={{ color: colors.foreground, fontSize: font.sm, fontWeight: "600", flexShrink: 1, textAlign: "right" }}>{value}</Text>
    </View>
  );
}
