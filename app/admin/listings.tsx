import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { FlatList, Modal, Pressable, RefreshControl, Text, View } from "react-native";
import { ListingGallery, priceLabel } from "@/components/cards";
import { Button, Card, EmptyState, ErrorView, Field, LoadingView, Muted } from "@/components/ui";
import { categoryName } from "@/lib/format";
import { useT } from "@/lib/locale";
import { AdminApi } from "@/lib/services";
import type { Listing } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

export default function AdminListingsScreen() {
  const t = useT();
  const qc = useQueryClient();
  const [rejecting, setRejecting] = useState<Listing | null>(null);
  const [reason, setReason] = useState("");

  const q = useQuery({ queryKey: ["admin", "listings", "pending"], queryFn: () => AdminApi.listings("pending") });

  const invalidate = () => {
    qc.invalidateQueries({ queryKey: ["admin"] });
    qc.invalidateQueries({ queryKey: ["listings"] });
  };
  const approve = useMutation({ mutationFn: (id: number) => AdminApi.approveListing(id), onSuccess: invalidate });
  const reject = useMutation({
    mutationFn: ({ id, reason }: { id: number; reason: string }) => AdminApi.rejectListing(id, reason || undefined),
    onSuccess: () => {
      invalidate();
      setRejecting(null);
      setReason("");
    },
  });

  if (q.isLoading) return <LoadingView />;
  if (q.isError) return <ErrorView message={q.error instanceof Error ? q.error.message : t("common.error")} onRetry={() => q.refetch()} />;

  return (
    <>
      <FlatList
        data={q.data ?? []}
        keyExtractor={(l) => String(l.id)}
        contentContainerStyle={{ padding: spacing.lg, gap: spacing.lg, flexGrow: 1 }}
        refreshControl={<RefreshControl refreshing={q.isRefetching} onRefresh={() => q.refetch()} />}
        renderItem={({ item }) => (
          <Card style={{ gap: spacing.sm, padding: 0, overflow: "hidden" }}>
            <ListingGallery listing={item} height={170} />
            <View style={{ padding: spacing.md, gap: spacing.sm }}>
              <Text style={{ fontSize: font.md, fontWeight: "800", color: colors.foreground }}>{item.title}</Text>
              <Muted>
                {categoryName(item.category?.name, item.category?.slug)} · {priceLabel(item, t)}
              </Muted>
              <Muted style={{ fontSize: font.xs }}>{t("admin.byProvider", { name: item.provider?.name ?? "" })}</Muted>
              <View style={{ flexDirection: "row", gap: spacing.sm, marginTop: 4 }}>
                <View style={{ flex: 1 }}>
                  <Button title={t("admin.approve")} icon="checkmark" full loading={approve.isPending} onPress={() => approve.mutate(item.id)} />
                </View>
                <View style={{ flex: 1 }}>
                  <Button title={t("admin.reject")} icon="close" variant="outline" full onPress={() => setRejecting(item)} />
                </View>
              </View>
            </View>
          </Card>
        )}
        ListEmptyComponent={
          <View style={{ height: 400 }}>
            <EmptyState icon="checkmark-done-outline" title={t("admin.queueEmptyTitle")} message={t("admin.queueEmptyBody")} />
          </View>
        }
      />

      <Modal visible={!!rejecting} transparent animationType="slide" onRequestClose={() => setRejecting(null)}>
        <Pressable style={{ flex: 1, backgroundColor: "rgba(0,0,0,0.4)", justifyContent: "flex-end" }} onPress={() => setRejecting(null)}>
          <Pressable
            style={{ backgroundColor: colors.background, borderTopLeftRadius: 18, borderTopRightRadius: 18, padding: spacing.lg, gap: spacing.md }}
          >
            <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground }}>{t("admin.rejectTitle")}</Text>
            <Muted>{rejecting?.title}</Muted>
            <Field
              label={t("admin.rejectReason")}
              placeholder={t("admin.rejectReasonPlaceholder")}
              value={reason}
              onChangeText={setReason}
              multiline
              style={{ minHeight: 70, textAlignVertical: "top" }}
            />
            <Button
              title={t("admin.reject")}
              icon="close"
              variant="danger"
              full
              loading={reject.isPending}
              onPress={() => rejecting && reject.mutate({ id: rejecting.id, reason })}
            />
          </Pressable>
        </Pressable>
      </Modal>
    </>
  );
}
