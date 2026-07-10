import { Ionicons } from "@expo/vector-icons";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Stack, useLocalSearchParams } from "expo-router";
import { useEffect, useState } from "react";
import { ActivityIndicator, FlatList, Pressable, Text, TextInput, View } from "react-native";
import Animated, { useAnimatedKeyboard, useAnimatedStyle } from "react-native-reanimated";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { Image } from "expo-image";
import { Avatar, LoadingView } from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { enterToSend } from "@/lib/enterToSend";
import { useImageAttachment } from "@/lib/useImageAttachment";
import { dayKey, fmtDate, fmtTime } from "@/lib/format";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { getRealtime } from "@/lib/realtime";
import { MessagingApi } from "@/lib/services";
import type { Message } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

export default function ConversationScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const conversationId = Number(id);
  const t = useT();
  const qc = useQueryClient();
  const insets = useSafeAreaInsets();
  const { user } = useAuth();
  const [draft, setDraft] = useState("");
  const photo = useImageAttachment();

  // Keyboard handling via Reanimated's native keyboard tracker – the one
  // mechanism that reports the true keyboard height on every device (RN's
  // KeyboardAvoidingView mis-measures under headers/edge-to-edge, and manual
  // window measurements disagree across OEMs). The hook also takes over from
  // any OS window resizing, so the height is never double-counted, and the
  // padding animates in sync with the keyboard like a native chat app.
  const keyboard = useAnimatedKeyboard();
  const bottomInset = insets.bottom;
  const keyboardPad = useAnimatedStyle(() => ({
    // The input bar already carries `insets.bottom` padding; subtract it so
    // the bar sits flush on the keyboard instead of floating above it.
    paddingBottom: Math.max(keyboard.height.value - bottomInset, 0),
  }));

  const meta = useQuery({
    queryKey: qk.conversation(conversationId),
    queryFn: () => MessagingApi.conversation(conversationId),
    enabled: Number.isFinite(conversationId),
  });

  const messages = useQuery({
    queryKey: qk.messages(conversationId),
    queryFn: () => MessagingApi.messages(conversationId),
    enabled: Number.isFinite(conversationId),
    // Realtime delivers new messages instantly; this is just a safety net.
    refetchInterval: 20_000,
  });

  // Live message stream for this thread (instant; falls back to the poll above).
  useEffect(() => {
    const echo = getRealtime();
    if (!echo || !Number.isFinite(conversationId)) return;
    const channel = echo.private(`conversation.${conversationId}`);
    channel.listen(".message.sent", () => {
      qc.invalidateQueries({ queryKey: qk.messages(conversationId) });
      qc.invalidateQueries({ queryKey: qk.conversations });
    });
    return () => {
      try {
        echo.leave(`conversation.${conversationId}`);
      } catch {
        // ignore
      }
    };
  }, [conversationId, qc]);

  // Mark the thread read whenever it's opened/refreshed, and refresh the
  // conversation list so unread badges clear right away.
  useEffect(() => {
    if (Number.isFinite(conversationId)) {
      MessagingApi.markRead(conversationId)
        .then(() => qc.invalidateQueries({ queryKey: qk.conversations }))
        .catch(() => undefined);
    }
  }, [conversationId, messages.dataUpdatedAt, qc]);

  const send = useMutation({
    mutationFn: (vars: { body: string; attachment: string | null }) =>
      MessagingApi.send(conversationId, vars.body, vars.attachment),
    onSuccess: () => {
      setDraft("");
      photo.clear();
      qc.invalidateQueries({ queryKey: qk.messages(conversationId) });
      qc.invalidateQueries({ queryKey: qk.conversations });
    },
  });

  function submit() {
    const body = draft.trim();
    if ((!body && !photo.attachment) || send.isPending || photo.uploading) return;
    send.mutate({ body, attachment: photo.attachment });
  }

  const title =
    (meta.data?.participants ?? []).filter((p) => p.id !== user?.id).map((p) => p.name).filter(Boolean).join(", ") ||
    meta.data?.subject ||
    t("messages.conversation");

  // API returns newest-first; FlatList inverted shows newest at the bottom.
  const data = messages.data ?? [];

  // WhatsApp-style day separators: Today / Yesterday / the date.
  const todayKey = dayKey(new Date().toISOString());
  const yesterdayKey = dayKey(new Date(Date.now() - 86_400_000).toISOString());
  const dayLabel = (iso: string) => {
    const k = dayKey(iso);
    if (k === todayKey) return t("messages.today");
    if (k === yesterdayKey) return t("messages.yesterday");
    return fmtDate(iso);
  };

  if (messages.isLoading) return <LoadingView />;

  return (
    <Animated.View style={[{ flex: 1 }, keyboardPad]}>
      <Stack.Screen options={{ title }} />
      <FlatList
        data={data}
        inverted
        keyExtractor={(m) => String(m.id)}
        contentContainerStyle={{ padding: spacing.lg, gap: spacing.sm }}
        renderItem={({ item, index }) => {
          // `data` is newest-first; in an inverted list data[index + 1] is the
          // message shown just ABOVE this one (older). Show the day label above
          // the first (oldest) message of each day.
          const older = data[index + 1];
          const newDay = !older || dayKey(older.created_at) !== dayKey(item.created_at);
          return (
            <View>
              {newDay && <DaySeparator label={dayLabel(item.created_at)} />}
              <Bubble message={item} mine={item.sender_id === user?.id} />
            </View>
          );
        }}
      />
      <View
        style={{
          padding: spacing.md,
          paddingBottom: insets.bottom + spacing.sm,
          borderTopWidth: 1,
          borderTopColor: colors.border,
          backgroundColor: colors.card,
          gap: spacing.sm,
        }}
      >
        {/* Attached photo preview (tap the x to drop it). */}
        {(photo.attachment || photo.uploading) && (
          <View style={{ flexDirection: "row" }}>
            <View>
              {photo.attachment ? (
                <Image source={photo.attachment} style={{ width: 72, height: 72, borderRadius: radius.md }} contentFit="cover" />
              ) : (
                <View style={{ width: 72, height: 72, borderRadius: radius.md, backgroundColor: colors.background, alignItems: "center", justifyContent: "center" }}>
                  <ActivityIndicator color={colors.primary} />
                </View>
              )}
              {photo.attachment && (
                <Pressable
                  onPress={photo.clear}
                  hitSlop={8}
                  style={{ position: "absolute", top: -6, right: -6, width: 22, height: 22, borderRadius: 11, backgroundColor: colors.foreground, alignItems: "center", justifyContent: "center" }}
                >
                  <Ionicons name="close" size={14} color="#fff" />
                </Pressable>
              )}
            </View>
          </View>
        )}
        <View style={{ flexDirection: "row", alignItems: "flex-end", gap: spacing.sm }}>
          <Pressable
            onPress={photo.pick}
            disabled={photo.uploading}
            style={{ width: 44, height: 44, borderRadius: 22, backgroundColor: colors.background, alignItems: "center", justifyContent: "center", borderWidth: 1, borderColor: colors.border }}
          >
            <Ionicons name="image-outline" size={20} color={colors.muted} />
          </Pressable>
          <TextInput
            value={draft}
            onChangeText={setDraft}
            onKeyPress={enterToSend(submit)}
            placeholder={t("messages.messagePlaceholder")}
            placeholderTextColor={colors.mutedSoft}
            multiline
            style={{
              flex: 1,
              maxHeight: 120,
              backgroundColor: colors.background,
              borderWidth: 1,
              borderColor: colors.border,
              borderRadius: radius.lg,
              paddingHorizontal: 14,
              paddingTop: 10,
              paddingBottom: 10,
              fontSize: font.base,
              color: colors.foreground,
            }}
          />
          <Pressable
            onPress={submit}
            disabled={(!draft.trim() && !photo.attachment) || send.isPending}
            style={{
              width: 44,
              height: 44,
              borderRadius: 22,
              backgroundColor: draft.trim() || photo.attachment ? colors.primary : colors.border,
              alignItems: "center",
              justifyContent: "center",
            }}
          >
            <Ionicons name="send" size={20} color="#fff" />
          </Pressable>
        </View>
      </View>
    </Animated.View>
  );
}

function DaySeparator({ label }: { label: string }) {
  return (
    <View style={{ alignItems: "center", paddingVertical: spacing.sm }}>
      <Text
        style={{
          fontSize: font.xs,
          fontWeight: "600",
          color: colors.muted,
          backgroundColor: colors.graySoft,
          paddingHorizontal: 10,
          paddingVertical: 3,
          borderRadius: radius.pill,
          overflow: "hidden",
        }}
      >
        {label}
      </Text>
    </View>
  );
}

function Bubble({ message, mine }: { message: Message; mine: boolean }) {
  return (
    <View style={{ flexDirection: "row", justifyContent: mine ? "flex-end" : "flex-start", gap: spacing.sm, alignItems: "flex-end" }}>
      {!mine && <Avatar name={message.sender?.name} size={28} />}
      <View
        style={{
          maxWidth: "78%",
          backgroundColor: mine ? colors.primary : colors.card,
          borderWidth: mine ? 0 : 1,
          borderColor: colors.border,
          borderRadius: radius.lg,
          borderBottomRightRadius: mine ? 4 : radius.lg,
          borderBottomLeftRadius: mine ? radius.lg : 4,
          paddingVertical: 9,
          paddingHorizontal: 13,
        }}
      >
        {!mine && message.sender && (
          <Text style={{ fontSize: font.xs, fontWeight: "700", color: colors.primary, marginBottom: 2 }}>{message.sender.name}</Text>
        )}
        {message.attachment_url ? (
          <Image
            source={message.attachment_url}
            style={{ width: 210, height: 210, borderRadius: radius.md, marginBottom: message.body ? 6 : 0 }}
            contentFit="cover"
          />
        ) : null}
        {message.body ? (
          <Text style={{ fontSize: font.base, color: mine ? "#fff" : colors.foreground }}>{message.body}</Text>
        ) : null}
        <Text style={{ fontSize: 10, color: mine ? "rgba(255,255,255,0.7)" : colors.mutedSoft, marginTop: 3, alignSelf: "flex-end" }}>
          {fmtTime(message.created_at)}
        </Text>
      </View>
    </View>
  );
}
