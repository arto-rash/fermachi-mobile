import { Ionicons } from "@expo/vector-icons";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Stack, useRouter } from "expo-router";
import { useState } from "react";
import { Pressable, ScrollView, Text, View } from "react-native";
import Animated, { FadeInDown } from "react-native-reanimated";
import { SupportChat } from "@/components/SupportChat";
import { SupportRateModal } from "@/components/SupportRateModal";
import { ErrorView, LoadingView } from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { SupportApi } from "@/lib/services";
import { colors, font, radius, shadow, spacing } from "@/theme";

const FAQ_KEYS = ["faq1", "faq2", "faq3", "faq4", "faq5", "faq6"] as const;

type Tab = "faq" | "chat";

// Dəstək, SmartCustoms-style: answers first (an FAQ accordion), the live chat
// one tap away. Both live under one segmented header.
export default function SupportScreen() {
  const t = useT();
  const qc = useQueryClient();
  const router = useRouter();
  const { user } = useAuth();
  const [tab, setTab] = useState<Tab>("faq");
  const [rateDismissed, setRateDismissed] = useState(false);

  const q = useQuery({ queryKey: ["support", "thread"], queryFn: SupportApi.thread, refetchInterval: 20_000 });
  const send = useMutation({
    mutationFn: (vars: { body: string; attachment: string | null }) => SupportApi.send(vars.body, vars.attachment),
    onSuccess: () => qc.invalidateQueries({ queryKey: ["support", "thread"] }),
  });
  const rate = useMutation({
    mutationFn: (vars: { rating: number; feedback: string }) => SupportApi.rate(vars.rating, vars.feedback || null),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ["support", "thread"] });
      // Session's over — send the member back home, as requested (#29).
      router.replace("/");
    },
  });

  const resolved = q.data?.status === "resolved";
  // Pop the rating once the admin closes the session (until rated or dismissed).
  const showRate = resolved && !q.data?.rating && !rateDismissed;

  return (
    <View style={{ flex: 1 }}>
      <Stack.Screen options={{ title: t("support.title") }} />

      <View style={{ paddingHorizontal: spacing.lg, paddingTop: spacing.md }}>
        <View style={{ flexDirection: "row", backgroundColor: colors.borderSoft, borderRadius: radius.pill, padding: 4 }}>
          {(
            [
              { value: "faq", label: t("support.faqTab"), icon: "help-circle-outline" },
              { value: "chat", label: t("support.chatTab"), icon: "chatbubble-ellipses-outline" },
            ] as { value: Tab; label: string; icon: keyof typeof Ionicons.glyphMap }[]
          ).map((it) => {
            const active = tab === it.value;
            return (
              <Pressable
                key={it.value}
                onPress={() => setTab(it.value)}
                style={{
                  flex: 1,
                  flexDirection: "row",
                  alignItems: "center",
                  justifyContent: "center",
                  gap: 6,
                  paddingVertical: 9,
                  borderRadius: radius.pill,
                  backgroundColor: active ? colors.card : "transparent",
                }}
              >
                <Ionicons name={it.icon} size={16} color={active ? colors.primary : colors.muted} />
                <Text style={{ fontWeight: "700", fontSize: font.sm, color: active ? colors.primary : colors.muted }}>
                  {it.label}
                </Text>
              </Pressable>
            );
          })}
        </View>
      </View>

      {tab === "faq" ? (
        <Faq onAsk={() => setTab("chat")} />
      ) : q.isLoading ? (
        <LoadingView />
      ) : q.isError || !q.data ? (
        <ErrorView message={q.error instanceof Error ? q.error.message : t("common.error")} onRetry={() => q.refetch()} />
      ) : (
        <SupportChat
          messages={q.data.messages ?? []}
          currentUserId={user?.id ?? 0}
          onSend={(b, a) => send.mutate({ body: b, attachment: a ?? null })}
          sending={send.isPending}
          disabled={resolved}
          emptyHint={resolved ? t("support.resolvedBanner") : t("support.emptyHint")}
        />
      )}

      {/* Resolved session → prompt a rating, then route home (#29). */}
      <SupportRateModal
        visible={!!showRate}
        submitting={rate.isPending}
        onSubmit={(rating, feedback) => rate.mutate({ rating, feedback })}
        onDismiss={() => setRateDismissed(true)}
      />
    </View>
  );
}

function Faq({ onAsk }: { onAsk: () => void }) {
  const t = useT();
  const [open, setOpen] = useState<string | null>(FAQ_KEYS[0]);

  return (
    <ScrollView contentContainerStyle={{ padding: spacing.lg, gap: spacing.sm, paddingBottom: spacing.xxl }}>
      {FAQ_KEYS.map((key, i) => {
        const expanded = open === key;
        return (
          <Animated.View key={key} entering={FadeInDown.delay(i * 40).duration(280)}>
            <Pressable
              onPress={() => setOpen(expanded ? null : key)}
              style={{
                backgroundColor: colors.card,
                borderWidth: 1,
                borderColor: expanded ? colors.primary : colors.border,
                borderRadius: radius.xl,
                padding: spacing.lg,
                ...shadow.card,
              }}
            >
              <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.md }}>
                <View
                  style={{
                    width: 36,
                    height: 36,
                    borderRadius: 12,
                    backgroundColor: expanded ? colors.primary : colors.primarySoft,
                    alignItems: "center",
                    justifyContent: "center",
                  }}
                >
                  <Ionicons name="help" size={18} color={expanded ? "#fff" : colors.primary} />
                </View>
                <Text style={{ flex: 1, fontSize: font.base, fontWeight: "700", color: colors.foreground }}>
                  {t(`support.${key}q`)}
                </Text>
                <Ionicons name={expanded ? "chevron-up" : "chevron-down"} size={18} color={colors.mutedSoft} />
              </View>
              {expanded && (
                <Text style={{ marginTop: spacing.md, fontSize: font.sm, lineHeight: 21, color: colors.muted }}>
                  {t(`support.${key}a`)}
                </Text>
              )}
            </Pressable>
          </Animated.View>
        );
      })}

      {/* Not answered? One tap to a human. */}
      <Pressable
        onPress={onAsk}
        style={{
          marginTop: spacing.sm,
          flexDirection: "row",
          alignItems: "center",
          gap: spacing.md,
          backgroundColor: colors.primary,
          borderRadius: radius.xl,
          padding: spacing.lg,
          ...shadow.primary,
        }}
      >
        <View style={{ width: 40, height: 40, borderRadius: 14, backgroundColor: "rgba(255,255,255,0.18)", alignItems: "center", justifyContent: "center" }}>
          <Ionicons name="chatbubbles" size={20} color="#fff" />
        </View>
        <View style={{ flex: 1 }}>
          <Text style={{ color: "#fff", fontWeight: "800", fontSize: font.base }}>{t("support.askUs")}</Text>
          <Text style={{ color: "rgba(255,255,255,0.85)", fontSize: font.xs }}>{t("support.askUsHint")}</Text>
        </View>
        <Ionicons name="chevron-forward" size={18} color="rgba(255,255,255,0.85)" />
      </Pressable>
    </ScrollView>
  );
}
