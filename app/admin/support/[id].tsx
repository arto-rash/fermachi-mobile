import { Ionicons } from "@expo/vector-icons";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Stack, useLocalSearchParams } from "expo-router";
import { Pressable, Text, View } from "react-native";
import { SupportChat } from "@/components/SupportChat";
import { ErrorView, LoadingView } from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { AdminApi } from "@/lib/services";
import { colors, font, spacing } from "@/theme";

export default function AdminSupportThread() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const threadId = Number(id);
  const t = useT();
  const qc = useQueryClient();
  const { user } = useAuth();

  const q = useQuery({
    queryKey: ["admin", "support", threadId],
    queryFn: () => AdminApi.supportThread(threadId),
    enabled: Number.isFinite(threadId),
    refetchInterval: 15_000,
  });

  const invalidate = () => qc.invalidateQueries({ queryKey: ["admin", "support"] });
  const reply = useMutation({
    mutationFn: (vars: { body: string; attachment: string | null }) => AdminApi.supportReply(threadId, vars.body, vars.attachment),
    onSuccess: invalidate,
  });
  const resolve = useMutation({ mutationFn: () => AdminApi.supportResolve(threadId), onSuccess: invalidate });

  const resolved = q.data?.status === "resolved";

  return (
    <>
      <Stack.Screen
        options={{
          title: q.data?.user?.name ?? t("admin.supportThreadTitle"),
          headerRight: () =>
            !resolved && q.data ? (
              <Pressable onPress={() => resolve.mutate()} hitSlop={8} style={{ paddingHorizontal: spacing.sm }}>
                <Text style={{ color: colors.primary, fontWeight: "700" }}>{t("admin.resolve")}</Text>
              </Pressable>
            ) : null,
        }}
      />
      {q.isLoading ? (
        <LoadingView />
      ) : q.isError || !q.data ? (
        <ErrorView message={q.error instanceof Error ? q.error.message : t("common.error")} onRetry={() => q.refetch()} />
      ) : (
        <View style={{ flex: 1 }}>
          {q.data.rating ? (
            <View style={{ margin: spacing.lg, marginBottom: 0, padding: spacing.md, backgroundColor: colors.primarySoft, borderRadius: 14, gap: 6 }}>
              <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
                <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.primary }}>{t("admin.ratingLabel")}</Text>
                <View style={{ flexDirection: "row", gap: 1 }}>
                  {[1, 2, 3, 4, 5].map((n) => (
                    <Ionicons key={n} name={n <= (q.data!.rating ?? 0) ? "star" : "star-outline"} size={16} color="#f5a623" />
                  ))}
                </View>
              </View>
              {q.data.feedback ? <Text style={{ fontSize: font.sm, color: colors.foreground }}>{q.data.feedback}</Text> : null}
            </View>
          ) : null}
          <SupportChat
            messages={q.data.messages ?? []}
            currentUserId={user?.id ?? 0}
            onSend={(b, a) => reply.mutate({ body: b, attachment: a ?? null })}
            sending={reply.isPending}
            disabled={resolved}
            emptyHint={resolved ? t("admin.supportResolvedNote") : undefined}
          />
        </View>
      )}
    </>
  );
}
