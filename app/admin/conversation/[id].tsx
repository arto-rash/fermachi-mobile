import { useQuery } from "@tanstack/react-query";
import { Image } from "expo-image";
import { Stack, useLocalSearchParams } from "expo-router";
import { FlatList, Text, View } from "react-native";
import { Avatar, ErrorView, LoadingView } from "@/components/ui";
import { fmtTime } from "@/lib/format";
import { useT } from "@/lib/locale";
import { AdminApi } from "@/lib/services";
import type { Message } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

/** Admin, read-only view of a user↔user conversation (no composer, #31). */
export default function AdminConversation() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const cid = Number(id);
  const t = useT();

  const meta = useQuery({
    queryKey: ["admin", "conversation", cid],
    queryFn: () => AdminApi.conversation(cid),
    enabled: Number.isFinite(cid),
  });
  const messages = useQuery({
    queryKey: ["admin", "conversation", cid, "messages"],
    queryFn: () => AdminApi.conversationMessages(cid),
    enabled: Number.isFinite(cid),
    refetchInterval: 20_000,
  });

  if (messages.isLoading) return <LoadingView />;
  if (messages.isError) return <ErrorView message={messages.error instanceof Error ? messages.error.message : t("common.error")} onRetry={() => messages.refetch()} />;

  // API returns newest-first; inverted list shows newest at the bottom.
  const data = messages.data ?? [];
  const title = (meta.data?.participants ?? []).map((p) => p.name).filter(Boolean).join("  ↔  ") || t("messages.conversation");

  return (
    <View style={{ flex: 1 }}>
      <Stack.Screen options={{ title }} />
      <FlatList
        data={data}
        inverted
        keyExtractor={(m) => String(m.id)}
        contentContainerStyle={{ padding: spacing.lg, gap: spacing.sm }}
        renderItem={({ item }) => <AdminBubble message={item} />}
      />
    </View>
  );
}

/** Every message left-aligned with its sender — the admin is a neutral observer. */
function AdminBubble({ message }: { message: Message }) {
  return (
    <View style={{ flexDirection: "row", gap: spacing.sm, alignItems: "flex-end" }}>
      <Avatar name={message.sender?.name} uri={message.sender?.avatar_url} size={28} />
      <View
        style={{
          maxWidth: "82%",
          backgroundColor: colors.card,
          borderWidth: 1,
          borderColor: colors.border,
          borderRadius: radius.lg,
          borderBottomLeftRadius: 4,
          paddingVertical: 9,
          paddingHorizontal: 13,
        }}
      >
        {message.sender && (
          <Text style={{ fontSize: font.xs, fontWeight: "700", color: colors.primary, marginBottom: 2 }}>{message.sender.name}</Text>
        )}
        {message.attachment_url ? (
          <Image source={message.attachment_url} style={{ width: 200, height: 200, borderRadius: radius.md, marginBottom: message.body ? 6 : 0 }} contentFit="cover" />
        ) : null}
        {message.body ? <Text style={{ fontSize: font.base, color: colors.foreground }}>{message.body}</Text> : null}
        <Text style={{ fontSize: 10, color: colors.mutedSoft, marginTop: 3, alignSelf: "flex-end" }}>{fmtTime(message.created_at)}</Text>
      </View>
    </View>
  );
}
