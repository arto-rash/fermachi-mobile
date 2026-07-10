import { Ionicons } from "@expo/vector-icons";
import { useEffect, useState } from "react";
import { Modal, Pressable, Text, View } from "react-native";
import { Button } from "@/components/ui";
import { setEmailUnverifiedHandler } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { AuthApi } from "@/lib/services";
import { colors, font, radius, spacing } from "@/theme";

// Global gate: when a transactional call is refused for an unverified email
// (403 + code email_unverified from the API interceptor), this pops with a
// resend action. Mounted once at the root so every gated action reuses it.
export function VerifyGateModal() {
  const { user } = useAuth();
  const t = useT();
  const [visible, setVisible] = useState(false);
  const [sending, setSending] = useState(false);
  const [msg, setMsg] = useState<string | null>(null);

  useEffect(() => {
    setEmailUnverifiedHandler(() => {
      setMsg(null);
      setVisible(true);
    });
    return () => setEmailUnverifiedHandler(null);
  }, []);

  const resend = async () => {
    setSending(true);
    try {
      await AuthApi.resendVerification();
      setMsg(t("verify.resendSent"));
    } catch {
      setMsg(t("verify.resendFailed"));
    } finally {
      setSending(false);
    }
  };

  return (
    <Modal visible={visible} transparent animationType="fade" onRequestClose={() => setVisible(false)}>
      <Pressable
        onPress={() => setVisible(false)}
        style={{ flex: 1, backgroundColor: "rgba(0,0,0,0.45)", justifyContent: "center", padding: spacing.xl }}
      >
        <Pressable
          onPress={() => {}}
          style={{ backgroundColor: colors.card, borderRadius: radius.xl, padding: spacing.xl, gap: spacing.md }}
        >
          <View
            style={{
              alignSelf: "center",
              width: 56,
              height: 56,
              borderRadius: 28,
              backgroundColor: "#fff7e6",
              alignItems: "center",
              justifyContent: "center",
            }}
          >
            <Ionicons name="mail-unread-outline" size={26} color="#7a5a12" />
          </View>
          <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground, textAlign: "center" }}>
            {t("verify.gateTitle")}
          </Text>
          <Text style={{ fontSize: font.sm, color: colors.muted, textAlign: "center", lineHeight: 20 }}>
            {t("verify.gateBody")}
          </Text>
          {user?.email ? (
            <Text style={{ fontSize: font.sm, color: colors.muted, textAlign: "center" }}>
              {t("verify.sentTo")}{" "}
              <Text style={{ color: colors.foreground, fontWeight: "700" }}>{user.email}</Text>
            </Text>
          ) : null}
          {msg ? (
            <Text style={{ fontSize: font.sm, color: colors.primary, textAlign: "center" }}>{msg}</Text>
          ) : null}
          <Button title={t("verify.resend")} onPress={resend} loading={sending} full />
          <Pressable onPress={() => setVisible(false)} hitSlop={8} style={{ alignSelf: "center", paddingVertical: spacing.sm }}>
            <Text style={{ color: colors.muted, fontSize: font.sm, fontWeight: "600" }}>{t("verify.dismiss")}</Text>
          </Pressable>
        </Pressable>
      </Pressable>
    </Modal>
  );
}
