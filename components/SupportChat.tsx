import { Ionicons } from "@expo/vector-icons";
import { Image } from "expo-image";
import { useEffect, useRef, useState } from "react";
import { ActivityIndicator, FlatList, Pressable, Text, TextInput, View } from "react-native";
import Animated, { useAnimatedKeyboard, useAnimatedStyle } from "react-native-reanimated";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { enterToSend } from "@/lib/enterToSend";
import { useImageAttachment } from "@/lib/useImageAttachment";
import { fmtTime } from "@/lib/format";
import { useT } from "@/lib/locale";
import type { SupportMessage } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

/**
 * Presentational support chat: message bubbles + an input bar. Used by both the
 * member screen and the admin thread screen; the caller owns data + mutations.
 */
export function SupportChat({
  messages,
  currentUserId,
  onSend,
  sending,
  emptyHint,
  disabled,
}: {
  messages: SupportMessage[];
  currentUserId: number;
  onSend: (body: string, attachmentUrl?: string | null) => void;
  sending: boolean;
  emptyHint?: string;
  disabled?: boolean;
}) {
  const t = useT();
  const insets = useSafeAreaInsets();
  const [draft, setDraft] = useState("");
  const photo = useImageAttachment();
  const listRef = useRef<FlatList<SupportMessage>>(null);

  // Same keyboard handling as the user↔user chat (app/conversation/[id].tsx):
  // Reanimated's native keyboard tracker reports the true height on every device
  // and animates the padding in sync, so the input bar sits flush on top of the
  // keyboard. The old KeyboardAvoidingView mis-measured under the header on
  // edge-to-edge Android and left the input (and the send button) covered.
  const keyboard = useAnimatedKeyboard();
  const bottomInset = insets.bottom;
  const keyboardPad = useAnimatedStyle(() => ({
    // The input bar already carries `insets.bottom` padding; subtract it so the
    // bar sits flush on the keyboard instead of floating above it.
    paddingBottom: Math.max(keyboard.height.value - bottomInset, 0),
  }));

  useEffect(() => {
    if (messages.length) {
      const id = setTimeout(() => listRef.current?.scrollToEnd({ animated: true }), 60);
      return () => clearTimeout(id);
    }
  }, [messages.length]);

  const submit = () => {
    const body = draft.trim();
    if ((!body && !photo.attachment) || sending || disabled || photo.uploading) return;
    onSend(body, photo.attachment);
    photo.clear();
    setDraft("");
  };

  return (
    <Animated.View style={[{ flex: 1 }, keyboardPad]}>
      <FlatList
        ref={listRef}
        data={messages}
        keyExtractor={(m) => String(m.id)}
        contentContainerStyle={{ padding: spacing.lg, gap: spacing.sm, flexGrow: 1 }}
        ListEmptyComponent={
          emptyHint ? (
            <Text style={{ color: colors.muted, textAlign: "center", marginTop: spacing.xl }}>{emptyHint}</Text>
          ) : null
        }
        renderItem={({ item }) => {
          const mine = item.sender_id === currentUserId;
          return (
            <View style={{ alignSelf: mine ? "flex-end" : "flex-start", maxWidth: "82%" }}>
              <View
                style={{
                  backgroundColor: mine ? colors.primary : colors.card,
                  borderColor: mine ? colors.primary : colors.border,
                  borderWidth: 1,
                  borderRadius: radius.lg,
                  paddingHorizontal: spacing.md,
                  paddingVertical: spacing.sm,
                }}
              >
                {item.attachment_url ? (
                  <Image
                    source={item.attachment_url}
                    style={{ width: 200, height: 200, borderRadius: radius.md, marginBottom: item.body ? 6 : 0 }}
                    contentFit="cover"
                  />
                ) : null}
                {item.body ? (
                  <Text style={{ color: mine ? "#fff" : colors.foreground, fontSize: font.sm }}>{item.body}</Text>
                ) : null}
              </View>
              <Text style={{ color: colors.muted, fontSize: 11, marginTop: 2, alignSelf: mine ? "flex-end" : "flex-start" }}>
                {fmtTime(item.created_at)}
              </Text>
            </View>
          );
        }}
      />
      {!disabled && (
        <View
          style={{
            padding: spacing.md,
            paddingBottom: insets.bottom + spacing.sm,
            borderTopWidth: 1,
            borderColor: colors.border,
            gap: spacing.sm,
          }}
        >
          {(photo.attachment || photo.uploading) && (
            <View style={{ flexDirection: "row" }}>
              <View>
                {photo.attachment ? (
                  <Image source={photo.attachment} style={{ width: 72, height: 72, borderRadius: radius.md }} contentFit="cover" />
                ) : (
                  <View style={{ width: 72, height: 72, borderRadius: radius.md, backgroundColor: colors.card, alignItems: "center", justifyContent: "center" }}>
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
          <View style={{ flexDirection: "row", gap: spacing.sm, alignItems: "flex-end" }}>
            <Pressable
              onPress={photo.pick}
              disabled={photo.uploading}
              style={{ backgroundColor: colors.card, borderRadius: radius.lg, borderWidth: 1, borderColor: colors.border, padding: 12 }}
            >
              <Ionicons name="image-outline" size={18} color={colors.muted} />
            </Pressable>
            <TextInput
              value={draft}
              onChangeText={setDraft}
              onKeyPress={enterToSend(submit)}
              placeholder={t("support.inputPlaceholder")}
              placeholderTextColor={colors.muted}
              multiline
              style={{
                flex: 1,
                maxHeight: 120,
                backgroundColor: colors.card,
                borderWidth: 1,
                borderColor: colors.border,
                borderRadius: radius.lg,
                paddingHorizontal: spacing.md,
                paddingVertical: spacing.sm,
                color: colors.foreground,
              }}
            />
            <Pressable
              onPress={submit}
              disabled={(!draft.trim() && !photo.attachment) || sending}
              style={{
                backgroundColor: (draft.trim() || photo.attachment) && !sending ? colors.primary : colors.border,
                borderRadius: radius.lg,
                padding: 12,
              }}
            >
              <Ionicons name="send" size={18} color="#fff" />
            </Pressable>
          </View>
        </View>
      )}
    </Animated.View>
  );
}
