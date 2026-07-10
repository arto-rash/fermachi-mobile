import { Ionicons } from "@expo/vector-icons";
import { useEffect, useRef, useState } from "react";
import { FlatList, Pressable, Text, TextInput, View } from "react-native";
import Animated, { useAnimatedKeyboard, useAnimatedStyle } from "react-native-reanimated";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { enterToSend } from "@/lib/enterToSend";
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
  onSend: (body: string) => void;
  sending: boolean;
  emptyHint?: string;
  disabled?: boolean;
}) {
  const t = useT();
  const insets = useSafeAreaInsets();
  const [draft, setDraft] = useState("");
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
    if (!body || sending || disabled) return;
    onSend(body);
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
                <Text style={{ color: mine ? "#fff" : colors.foreground, fontSize: font.sm }}>{item.body}</Text>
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
            flexDirection: "row",
            gap: spacing.sm,
            padding: spacing.md,
            paddingBottom: insets.bottom + spacing.sm,
            borderTopWidth: 1,
            borderColor: colors.border,
            alignItems: "flex-end",
          }}
        >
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
            disabled={!draft.trim() || sending}
            style={{
              backgroundColor: draft.trim() && !sending ? colors.primary : colors.border,
              borderRadius: radius.lg,
              padding: 12,
            }}
          >
            <Ionicons name="send" size={18} color="#fff" />
          </Pressable>
        </View>
      )}
    </Animated.View>
  );
}
