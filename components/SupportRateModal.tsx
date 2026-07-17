import { Ionicons } from "@expo/vector-icons";
import { useState } from "react";
import { Modal, Pressable, Text, TextInput, View } from "react-native";
import { Button } from "@/components/ui";
import { useT } from "@/lib/locale";
import { colors, font, radius, spacing } from "@/theme";
import { useKeyboardHeight } from "@/lib/useKeyboardHeight";

/**
 * Shown after an admin resolves the member's support thread (#29): star rating +
 * optional feedback. Submitting records it (then the caller navigates home).
 */
export function SupportRateModal({
  visible,
  submitting,
  onSubmit,
  onDismiss,
}: {
  visible: boolean;
  submitting: boolean;
  onSubmit: (rating: number, feedback: string) => void;
  onDismiss: () => void;
}) {
  const t = useT();
  const [rating, setRating] = useState(0);
  const [feedback, setFeedback] = useState("");
  const keyboard = useKeyboardHeight();

  return (
    <Modal visible={visible} transparent animationType="fade" onRequestClose={onDismiss}>
      {/* Keyboard padding keeps the card centered in the space that is left,
          instead of half-hidden behind the keyboard on edge-to-edge Android. */}
      <View style={{ flex: 1, backgroundColor: "rgba(0,0,0,0.4)", justifyContent: "center", padding: spacing.lg, paddingBottom: spacing.lg + keyboard }}>
        <View style={{ backgroundColor: colors.background, borderRadius: 22, padding: spacing.xl, gap: spacing.md }}>
          <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground, textAlign: "center" }}>{t("support.rateTitle")}</Text>
          <Text style={{ fontSize: font.sm, color: colors.muted, textAlign: "center" }}>{t("support.rateSubtitle")}</Text>
          <View style={{ flexDirection: "row", justifyContent: "center", gap: spacing.sm, paddingVertical: spacing.sm }}>
            {[1, 2, 3, 4, 5].map((n) => (
              <Pressable key={n} onPress={() => setRating(n)} hitSlop={6}>
                <Ionicons name={n <= rating ? "star" : "star-outline"} size={38} color={n <= rating ? "#f5a623" : colors.border} />
              </Pressable>
            ))}
          </View>
          <TextInput
            value={feedback}
            onChangeText={setFeedback}
            placeholder={t("support.rateFeedbackPlaceholder")}
            placeholderTextColor={colors.mutedSoft}
            multiline
            style={{
              minHeight: 70,
              backgroundColor: colors.card,
              borderWidth: 1,
              borderColor: colors.border,
              borderRadius: radius.lg,
              padding: spacing.md,
              color: colors.foreground,
              textAlignVertical: "top",
            }}
          />
          <Button
            title={t("support.rateSubmit")}
            icon="checkmark"
            full
            disabled={rating === 0}
            loading={submitting}
            onPress={() => onSubmit(rating, feedback.trim())}
          />
          <Pressable onPress={onDismiss} hitSlop={8} style={{ alignItems: "center", paddingVertical: spacing.xs }}>
            <Text style={{ color: colors.muted, fontSize: font.sm }}>{t("support.rateLater")}</Text>
          </Pressable>
        </View>
      </View>
    </Modal>
  );
}
