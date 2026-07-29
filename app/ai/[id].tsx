import { Ionicons } from "@expo/vector-icons";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Stack, useLocalSearchParams, useRouter } from "expo-router";
import { ReactNode, useEffect, useMemo, useRef, useState } from "react";
import {
  ActivityIndicator,
  Alert,
  FlatList,
  Linking,
  Platform,
  Pressable,
  ScrollView,
  Text,
  TextInput,
  View,
} from "react-native";
import { Image } from "expo-image";
import * as ImagePicker from "expo-image-picker";
import Markdown from "react-native-markdown-display";
import Animated, { useAnimatedKeyboard, useAnimatedStyle } from "react-native-reanimated";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { AiPaywallModal } from "@/components/AiPaywallModal";
import { LoadingView } from "@/components/ui";
import { ApiError } from "@/lib/api";
import { resolveAiLink } from "@/lib/aiLinks";
import { useAuth } from "@/lib/auth";
import { dayKey, fmtDate, fmtTime } from "@/lib/format";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { getRealtime } from "@/lib/realtime";
import { AiApi, UploadApi } from "@/lib/services";
import type { AiMessage } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

/** If no ai.reply.done arrives within this long (Reverb down, or a very slow
 *  model), refetch the saved thread from the server instead. */
const REPLY_FALLBACK_MS = 40_000;

/** A locally-rendered message: either a persisted AiMessage or a transient bubble. */
type RowItem =
  | { kind: "message"; message: AiMessage }
  | { kind: "day"; id: string; label: string } // WhatsApp-style day separator
  | { kind: "pending"; id: string; content: string; attachment?: string | null } // user message in-flight
  | { kind: "streaming"; id: string; content: string } // assistant reply arriving
  | { kind: "thinking"; id: string }; // awaiting the first chunk

export default function AiChatScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const conversationId = Number(id);
  const t = useT();
  const router = useRouter();
  const qc = useQueryClient();
  const insets = useSafeAreaInsets();
  const listRef = useRef<FlatList<RowItem>>(null);

  // Native keyboard tracking (same approach as the messaging chat): the true
  // keyboard height from the OS, animated in sync. KeyboardAvoidingView
  // mis-measures under headers/edge-to-edge and was wrong on several devices.
  const keyboard = useAnimatedKeyboard();
  const bottomInset = insets.bottom;
  const keyboardPad = useAnimatedStyle(() => ({
    // The composer already carries `insets.bottom` padding; subtract it so
    // the bar sits flush on the keyboard instead of floating above it.
    paddingBottom: Math.max(keyboard.height.value - bottomInset, 0),
  }));

  const { user } = useAuth();

  const [draft, setDraft] = useState("");
  // An image the farmer attached to ask about (hosted URL once uploaded).
  const [attachment, setAttachment] = useState<string | null>(null);
  const [uploading, setUploading] = useState(false);
  // The user message just sent, shown optimistically until the server refetch
  // (on ai.reply.done) includes it.
  const [pending, setPending] = useState<{ content: string; attachment: string | null } | null>(null);
  // Accumulating assistant reply (null when idle). `streamingActive` covers the
  // window from send() until done/error, including before the first chunk.
  const [streaming, setStreaming] = useState<string | null>(null);
  const [streamingActive, setStreamingActive] = useState(false);
  const [failed, setFailed] = useState<string | null>(null);
  const [paywall, setPaywall] = useState(false);

  const inflightRef = useRef<string | null>(null);
  const fallbackRef = useRef<ReturnType<typeof setTimeout> | null>(null);

  const clearFallback = () => {
    if (fallbackRef.current) {
      clearTimeout(fallbackRef.current);
      fallbackRef.current = null;
    }
  };

  // Re-arm on each chunk; fires only if the WebSocket reply never completes.
  const armFallback = () => {
    clearFallback();
    fallbackRef.current = setTimeout(() => {
      qc.invalidateQueries({ queryKey: qk.aiConversation(conversationId) });
      qc.invalidateQueries({ queryKey: qk.aiConversations });
      setStreamingActive(false);
      setStreaming(null);
      setPending(null);
    }, REPLY_FALLBACK_MS);
  };

  const convo = useQuery({
    queryKey: qk.aiConversation(conversationId),
    queryFn: () => AiApi.get(conversationId),
    enabled: Number.isFinite(conversationId),
  });

  const messages = convo.data?.messages ?? [];

  const send = useMutation({
    mutationFn: (vars: { content: string; attachment_url?: string | null }) =>
      AiApi.send(conversationId, vars.content, vars.attachment_url ?? undefined),
    onSuccess: () => {
      // 202 accepted; the reply streams in over WebSocket. Keep the optimistic
      // bubbles until ai.reply.done (handled in the realtime effect below).
      setFailed(null);
    },
    onError: (e, vars) => {
      // The send itself failed: drop the pending state, keep the text to retry.
      clearFallback();
      setStreamingActive(false);
      setStreaming(null);
      setPending(null);
      setFailed(vars.content);
      // 402 = free monthly quota spent → show the subscribe screen over the error
      // banner (#32). Keeping `failed` lets us resend the text after subscribing.
      if (e instanceof ApiError && e.status === 402) setPaywall(true);
    },
  });

  function submit(text?: string) {
    const content = (text ?? draft).trim();
    if (!content || send.isPending || streamingActive || uploading) return;
    const image = attachment;
    setDraft("");
    setAttachment(null);
    setFailed(null);
    setPending({ content, attachment: image });
    setStreaming("");
    setStreamingActive(true);
    inflightRef.current = content;
    armFallback();
    send.mutate({ content, attachment_url: image ?? undefined });
  }

  async function pickImage() {
    const perm = await ImagePicker.requestMediaLibraryPermissionsAsync();
    if (!perm.granted) {
      Alert.alert(t("imagePicker.permissionNeeded"), t("imagePicker.libraryPermission"));
      return;
    }
    const result = await ImagePicker.launchImageLibraryAsync({ mediaTypes: "images", quality: 0.7 });
    if (result.canceled || !result.assets[0]) return;
    setUploading(true);
    try {
      const { url } = await UploadApi.image(result.assets[0].uri);
      setAttachment(url);
    } catch (e) {
      Alert.alert(t("imagePicker.uploadFailed"), e instanceof Error ? e.message : t("common.failed"));
    } finally {
      setUploading(false);
    }
  }

  // Receive the streamed reply on the user's private channel (the same channel
  // RealtimeProvider uses; we only add/remove our own listeners so we don't tear
  // down its notification subscription).
  useEffect(() => {
    const echo = getRealtime();
    if (!echo || !user || !Number.isFinite(conversationId)) return;

    const channel = echo.private(`App.Models.User.${user.id}`);
    const onDelta = (e: { conversation_id?: number; content?: string }) => {
      if (e?.conversation_id !== conversationId) return;
      armFallback();
      setStreaming((prev) => (prev ?? "") + (e.content ?? ""));
    };
    const onDone = (e: { conversation_id?: number; error?: string | null }) => {
      if (e?.conversation_id !== conversationId) return;
      clearFallback();
      setStreamingActive(false);
      setStreaming(null);
      if (e?.error) {
        setPending(null);
        setFailed(inflightRef.current);
      } else {
        setPending(null);
        qc.invalidateQueries({ queryKey: qk.aiConversation(conversationId) });
        qc.invalidateQueries({ queryKey: qk.aiConversations });
      }
    };

    channel.listen(".ai.reply.delta", onDelta);
    channel.listen(".ai.reply.done", onDone);
    return () => {
      channel.stopListening(".ai.reply.delta", onDelta);
      channel.stopListening(".ai.reply.done", onDone);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [conversationId, user?.id, qc]);

  // Drop a pending fallback timer on unmount.
  useEffect(() => {
    return () => {
      if (fallbackRef.current) clearTimeout(fallbackRef.current);
    };
  }, []);

  function retry() {
    if (failed) submit(failed);
  }

  // Build the render list (oldest -> newest). FlatList is NOT inverted so
  // markdown lists/headings read top-to-bottom; we auto-scroll to the end.
  const rows = useMemo<RowItem[]>(() => {
    const todayKey = dayKey(new Date().toISOString());
    const yesterdayKey = dayKey(new Date(Date.now() - 86_400_000).toISOString());
    const dayLabel = (iso: string) => {
      const k = dayKey(iso);
      if (k === todayKey) return t("messages.today");
      if (k === yesterdayKey) return t("messages.yesterday");
      return fmtDate(iso);
    };
    // Interleave WhatsApp-style day separators before the first message of each day.
    const out: RowItem[] = [];
    let lastDay: string | null = null;
    for (const m of messages) {
      if (m.created_at) {
        const k = dayKey(m.created_at);
        if (k !== lastDay) {
          out.push({ kind: "day", id: `day-${k}`, label: dayLabel(m.created_at) });
          lastDay = k;
        }
      }
      out.push({ kind: "message", message: m });
    }
    if (pending != null) {
      out.push({ kind: "pending", id: "pending-user", content: pending.content, attachment: pending.attachment });
    }
    if (streamingActive) {
      if (streaming && streaming.length > 0) {
        out.push({ kind: "streaming", id: "streaming", content: streaming });
      } else {
        out.push({ kind: "thinking", id: "thinking" });
      }
    }
    return out;
  }, [messages, pending, streaming, streamingActive, t]);

  // Auto-scroll to the latest content whenever the list grows, a chunk arrives,
  // or a reply lands.
  useEffect(() => {
    if (rows.length === 0) return;
    const h = setTimeout(() => listRef.current?.scrollToEnd({ animated: true }), 60);
    return () => clearTimeout(h);
  }, [rows.length, streaming, convo.dataUpdatedAt]);

  const title = convo.data?.title || t("ai.title");

  if (convo.isLoading) {
    return (
      <>
        <Stack.Screen options={{ title: t("ai.title") }} />
        <LoadingView />
      </>
    );
  }

  const showEmpty = rows.length === 0;

  return (
    <Animated.View style={[{ flex: 1 }, keyboardPad]}>
      <Stack.Screen
        options={{
          title,
          // Reach the list of all AI chats (#33).
          headerRight: () => (
            <Pressable onPress={() => router.push("/ai")} hitSlop={8} style={{ paddingHorizontal: spacing.sm }}>
              <Ionicons name="chatbubbles-outline" size={22} color={colors.primary} />
            </Pressable>
          ),
        }}
      />

      {showEmpty ? (
        <EmptyIntro onPick={(p) => submit(p)} />
      ) : (
        <FlatList
          ref={listRef}
          data={rows}
          keyExtractor={(r) => (r.kind === "message" ? `m-${r.message.id}` : r.id)}
          contentContainerStyle={{ padding: spacing.lg, gap: spacing.md }}
          keyboardShouldPersistTaps="handled"
          onContentSizeChange={() => listRef.current?.scrollToEnd({ animated: false })}
          renderItem={({ item }) => {
            if (item.kind === "day") return <DaySeparator label={item.label} />;
            if (item.kind === "thinking") return <ThinkingBubble />;
            if (item.kind === "pending") return <UserBubble content={item.content} attachment={item.attachment} />;
            if (item.kind === "streaming") return <AssistantBubble content={item.content} />;
            const m = item.message;
            return m.role === "user" ? (
              <UserBubble content={m.content} attachment={m.attachment_url} createdAt={m.created_at} />
            ) : (
              <AssistantBubble content={m.content} createdAt={m.created_at} />
            );
          }}
        />
      )}

      {failed != null && !paywall && (
        <View
          style={{
            flexDirection: "row",
            alignItems: "center",
            gap: spacing.sm,
            marginHorizontal: spacing.lg,
            marginBottom: spacing.sm,
            paddingVertical: spacing.sm,
            paddingHorizontal: spacing.md,
            borderRadius: radius.md,
            backgroundColor: colors.dangerSoft,
          }}
        >
          <Ionicons name="alert-circle-outline" size={18} color={colors.danger} />
          <Text style={{ flex: 1, fontSize: font.sm, color: colors.danger }}>{t("ai.sendFailed")}</Text>
          <Pressable onPress={retry} hitSlop={8}>
            <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.danger }}>{t("ai.retry")}</Text>
          </Pressable>
        </View>
      )}

      <AiPaywallModal
        visible={paywall}
        onClose={() => setPaywall(false)}
        onSubscribed={() => retry()}
      />

      {/* AI answers can be wrong — a quiet reminder above the composer (#8). */}
      <Text style={{ fontSize: font.xs, color: colors.mutedSoft, textAlign: "center", paddingHorizontal: spacing.lg, marginBottom: 4 }}>
        {t("ai.disclaimer")}
      </Text>

      <Composer
        value={draft}
        onChange={setDraft}
        onSend={() => submit()}
        disabled={send.isPending || streamingActive}
        bottomInset={insets.bottom}
        attachment={attachment}
        uploading={uploading}
        onPickImage={pickImage}
        onRemoveImage={() => setAttachment(null)}
      />
    </Animated.View>
  );
}

/** WhatsApp-style day separator (matches the messaging chat). */
function DaySeparator({ label }: { label: string }) {
  return (
    <View style={{ alignItems: "center", paddingVertical: 2 }}>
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

// ---------------------------------------------------------------- Bubbles
function UserBubble({ content, attachment, createdAt }: { content: string; attachment?: string | null; createdAt?: string }) {
  return (
    <View style={{ flexDirection: "row", justifyContent: "flex-end" }}>
      <View
        style={{
          maxWidth: "82%",
          backgroundColor: colors.primary,
          borderRadius: radius.lg,
          borderBottomRightRadius: 4,
          paddingVertical: 9,
          paddingHorizontal: 13,
        }}
      >
        {attachment ? (
          <Image
            source={attachment}
            style={{ width: 200, height: 150, borderRadius: radius.md, marginBottom: content ? 8 : 0 }}
            contentFit="cover"
          />
        ) : null}
        {content ? <Text style={{ fontSize: font.base, color: "#fff", lineHeight: 21 }}>{content}</Text> : null}
        {createdAt && (
          <Text style={{ fontSize: 10, color: "rgba(255,255,255,0.7)", marginTop: 3, alignSelf: "flex-end" }}>
            {fmtTime(createdAt)}
          </Text>
        )}
      </View>
    </View>
  );
}

function AssistantBubble({ content, createdAt }: { content: string; createdAt?: string }) {
  const router = useRouter();
  // Render the links FermachiAI emits (features F1/F2). We override the markdown
  // `link` rule instead of relying on onLinkPress so `fermachi:` tokens become a
  // clear, tappable in-app chip that routes directly (no dependency on the OS
  // URL handler, which never opens the `fermachi:` scheme). Every other link
  // keeps the plain inline style and opens in the browser.
  const rules = useMemo(
    () => ({
      link: (node: { key: string; attributes?: { href?: string } }, children: ReactNode) => {
        const href = node.attributes?.href;
        const target = resolveAiLink(href);
        if (target) {
          return (
            <Text key={node.key} onPress={() => router.push(target as never)} style={aiLinkChipStyle}>
              {children}
              {"  ›"}
            </Text>
          );
        }
        return (
          <Text
            key={node.key}
            onPress={() => {
              if (href) Linking.openURL(href).catch(() => undefined);
            }}
            style={markdownStyles.link}
          >
            {children}
          </Text>
        );
      },
    }),
    [router],
  );
  return (
    <View style={{ flexDirection: "row", justifyContent: "flex-start", gap: spacing.sm, alignItems: "flex-start" }}>
      <View style={styles_botAvatar}>
        <Ionicons name="sparkles" size={15} color={colors.primary} />
      </View>
      <View
        style={{
          maxWidth: "82%",
          backgroundColor: colors.card,
          borderWidth: 1,
          borderColor: colors.border,
          borderRadius: radius.lg,
          borderBottomLeftRadius: 4,
          paddingVertical: 6,
          paddingHorizontal: 13,
        }}
      >
        <Markdown style={markdownStyles} rules={rules}>{content}</Markdown>
        {createdAt && (
          <Text style={{ fontSize: 10, color: colors.mutedSoft, marginTop: 1, marginBottom: 4, alignSelf: "flex-end" }}>
            {fmtTime(createdAt)}
          </Text>
        )}
      </View>
    </View>
  );
}

function ThinkingBubble() {
  const t = useT();
  return (
    <View style={{ flexDirection: "row", justifyContent: "flex-start", gap: spacing.sm, alignItems: "center" }}>
      <View style={styles_botAvatar}>
        <Ionicons name="sparkles" size={15} color={colors.primary} />
      </View>
      <View
        style={{
          flexDirection: "row",
          alignItems: "center",
          gap: spacing.sm,
          backgroundColor: colors.card,
          borderWidth: 1,
          borderColor: colors.border,
          borderRadius: radius.lg,
          borderBottomLeftRadius: 4,
          paddingVertical: 10,
          paddingHorizontal: 13,
        }}
      >
        <ActivityIndicator size="small" color={colors.primary} />
        <Text style={{ fontSize: font.sm, color: colors.muted }}>{t("ai.thinking")}</Text>
      </View>
    </View>
  );
}

// ---------------------------------------------------------------- Empty state
function EmptyIntro({ onPick }: { onPick: (prompt: string) => void }) {
  const t = useT();
  const examples = [t("ai.example1"), t("ai.example2")];
  return (
    <ScrollView contentContainerStyle={{ padding: spacing.xl, alignItems: "center", flexGrow: 1, justifyContent: "center" }}>
      <View
        style={{
          width: 72,
          height: 72,
          borderRadius: 36,
          backgroundColor: colors.primarySoft,
          alignItems: "center",
          justifyContent: "center",
          marginBottom: spacing.lg,
        }}
      >
        <Ionicons name="sparkles" size={34} color={colors.primary} />
      </View>
      <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground, textAlign: "center" }}>
        {t("ai.emptyTitle")}
      </Text>
      <Text
        style={{
          fontSize: font.base,
          color: colors.muted,
          textAlign: "center",
          marginTop: spacing.sm,
          maxWidth: 320,
          lineHeight: 21,
        }}
      >
        {t("ai.emptyIntro")}
      </Text>

      <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.muted, marginTop: spacing.xl, marginBottom: spacing.sm }}>
        {t("ai.examplesTitle")}
      </Text>
      <View style={{ gap: spacing.sm, alignSelf: "stretch" }}>
        {examples.map((ex) => (
          <Pressable
            key={ex}
            onPress={() => onPick(ex)}
            style={{
              flexDirection: "row",
              alignItems: "center",
              gap: spacing.md,
              backgroundColor: colors.card,
              borderWidth: 1,
              borderColor: colors.border,
              borderRadius: radius.lg,
              paddingVertical: spacing.md,
              paddingHorizontal: spacing.lg,
            }}
          >
            <Ionicons name="bulb-outline" size={18} color={colors.accent} />
            <Text style={{ flex: 1, fontSize: font.sm, color: colors.foreground }}>{ex}</Text>
            <Ionicons name="chevron-forward" size={16} color={colors.mutedSoft} />
          </Pressable>
        ))}
      </View>
    </ScrollView>
  );
}

// ---------------------------------------------------------------- Composer
function Composer({
  value,
  onChange,
  onSend,
  disabled,
  bottomInset,
  attachment,
  uploading,
  onPickImage,
  onRemoveImage,
}: {
  value: string;
  onChange: (v: string) => void;
  onSend: () => void;
  disabled: boolean;
  bottomInset: number;
  attachment: string | null;
  uploading: boolean;
  onPickImage: () => void;
  onRemoveImage: () => void;
}) {
  const t = useT();
  const canSend = value.trim().length > 0 && !disabled && !uploading;
  return (
    <View
      style={{
        padding: spacing.md,
        paddingBottom: bottomInset + spacing.sm,
        borderTopWidth: 1,
        borderTopColor: colors.border,
        backgroundColor: colors.card,
        gap: spacing.sm,
      }}
    >
      {(attachment || uploading) && (
        <View style={{ width: 64, height: 64, borderRadius: radius.md, overflow: "hidden", backgroundColor: colors.borderSoft, borderWidth: 1, borderColor: colors.border }}>
          {attachment ? <Image source={attachment} style={{ width: "100%", height: "100%" }} contentFit="cover" /> : null}
          {uploading && (
            <View style={{ position: "absolute", top: 0, left: 0, right: 0, bottom: 0, alignItems: "center", justifyContent: "center", backgroundColor: "rgba(0,0,0,0.3)" }}>
              <ActivityIndicator size="small" color="#fff" />
            </View>
          )}
          {attachment && !uploading && (
            <Pressable
              onPress={onRemoveImage}
              hitSlop={8}
              style={{ position: "absolute", top: 2, right: 2, width: 20, height: 20, borderRadius: 10, backgroundColor: "rgba(0,0,0,0.55)", alignItems: "center", justifyContent: "center" }}
            >
              <Ionicons name="close" size={13} color="#fff" />
            </Pressable>
          )}
        </View>
      )}
      <View style={{ flexDirection: "row", alignItems: "flex-end", gap: spacing.sm }}>
        <Pressable
          onPress={onPickImage}
          disabled={disabled || uploading}
          accessibilityRole="button"
          accessibilityLabel={t("ai.attachImage")}
          style={{
            width: 44,
            height: 44,
            borderRadius: 22,
            borderWidth: 1,
            borderColor: colors.border,
            backgroundColor: colors.background,
            alignItems: "center",
            justifyContent: "center",
          }}
        >
          <Ionicons name="image-outline" size={21} color={colors.muted} />
        </Pressable>
        <TextInput
          value={value}
          onChangeText={onChange}
          placeholder={t("ai.placeholder")}
          placeholderTextColor={colors.mutedSoft}
          multiline
          editable={!disabled}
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
          onPress={onSend}
          disabled={!canSend}
          accessibilityRole="button"
          accessibilityLabel={t("ai.send")}
          style={{
            width: 44,
            height: 44,
            borderRadius: 22,
            backgroundColor: canSend ? colors.primary : colors.border,
            alignItems: "center",
            justifyContent: "center",
          }}
        >
          {disabled ? <ActivityIndicator size="small" color="#fff" /> : <Ionicons name="send" size={20} color="#fff" />}
        </Pressable>
      </View>
    </View>
  );
}

const styles_botAvatar = {
  width: 28,
  height: 28,
  borderRadius: 14,
  backgroundColor: colors.primarySoft,
  alignItems: "center" as const,
  justifyContent: "center" as const,
  marginTop: 2,
};

// FermachiAI in-app links (fermachi: tokens) render as a bold, underlined action
// chip with a trailing chevron so it reads as tappable, not plain text (F1/F2).
const aiLinkChipStyle = {
  color: colors.primary,
  fontWeight: "700" as const,
  textDecorationLine: "underline" as const,
  lineHeight: 26,
};

// Markdown styling tuned to match the app's typography/palette.
const markdownStyles = {
  body: { color: colors.foreground, fontSize: font.base, lineHeight: 22 },
  paragraph: { marginTop: 4, marginBottom: 4 },
  heading1: { fontSize: font.lg, fontWeight: "700" as const, color: colors.foreground, marginTop: 6, marginBottom: 4 },
  heading2: { fontSize: font.md, fontWeight: "700" as const, color: colors.foreground, marginTop: 6, marginBottom: 4 },
  heading3: { fontSize: font.base, fontWeight: "700" as const, color: colors.foreground, marginTop: 6, marginBottom: 2 },
  strong: { fontWeight: "700" as const },
  bullet_list: { marginTop: 2, marginBottom: 2 },
  ordered_list: { marginTop: 2, marginBottom: 2 },
  list_item: { marginVertical: 1 },
  link: { color: colors.primary, fontWeight: "600" as const, textDecorationLine: "underline" as const },
  code_inline: {
    backgroundColor: colors.borderSoft,
    color: colors.foreground,
    borderRadius: 4,
    paddingHorizontal: 4,
    fontFamily: Platform.OS === "ios" ? "Menlo" : "monospace",
  },
  fence: {
    backgroundColor: colors.borderSoft,
    borderColor: colors.border,
    borderWidth: 1,
    borderRadius: radius.sm,
    padding: spacing.sm,
  },
  code_block: {
    backgroundColor: colors.borderSoft,
    borderColor: colors.border,
    borderWidth: 1,
    borderRadius: radius.sm,
    padding: spacing.sm,
  },
  blockquote: {
    backgroundColor: colors.borderSoft,
    borderColor: colors.border,
    borderLeftWidth: 3,
    borderLeftColor: colors.primary,
    paddingHorizontal: spacing.md,
    marginVertical: 4,
  },
};
