import { Ionicons } from "@expo/vector-icons";
import { useMutation } from "@tanstack/react-query";
import { Modal, Pressable, Text, View } from "react-native";
import { Button } from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { AiApi } from "@/lib/services";
import { colors, font, spacing } from "@/theme";

/**
 * Blocks FermachiAI once the free monthly quota is spent (#32). Subscribing is
 * stubbed (payments aren't wired) — it activates premium and the caller retries.
 */
export function AiPaywallModal({
  visible,
  onClose,
  onSubscribed,
}: {
  visible: boolean;
  onClose: () => void;
  onSubscribed?: () => void;
}) {
  const t = useT();
  const { refresh } = useAuth();
  const sub = useMutation({
    mutationFn: () => AiApi.subscribe(),
    onSuccess: async () => {
      await refresh();
      onClose();
      onSubscribed?.();
    },
  });

  return (
    <Modal visible={visible} transparent animationType="fade" onRequestClose={onClose}>
      <View style={{ flex: 1, backgroundColor: "rgba(0,0,0,0.4)", justifyContent: "center", padding: spacing.lg }}>
        <View style={{ backgroundColor: colors.background, borderRadius: 22, padding: spacing.xl, gap: spacing.md }}>
          <View style={{ alignItems: "center" }}>
            <View style={{ width: 56, height: 56, borderRadius: 28, backgroundColor: colors.primarySoft, alignItems: "center", justifyContent: "center" }}>
              <Ionicons name="sparkles" size={28} color={colors.primary} />
            </View>
          </View>
          <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground, textAlign: "center" }}>{t("ai.paywallTitle")}</Text>
          <Text style={{ fontSize: font.sm, color: colors.muted, textAlign: "center", lineHeight: 20 }}>{t("ai.paywallBody")}</Text>
          <Button title={t("ai.subscribeCta")} icon="sparkles" full loading={sub.isPending} onPress={() => sub.mutate()} />
          <Pressable onPress={onClose} hitSlop={8} style={{ alignItems: "center", paddingVertical: spacing.xs }}>
            <Text style={{ color: colors.muted, fontSize: font.sm }}>{t("common.cancel")}</Text>
          </Pressable>
        </View>
      </View>
    </Modal>
  );
}
