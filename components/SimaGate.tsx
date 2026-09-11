import { Ionicons } from "@expo/vector-icons";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { Text, View } from "react-native";
import { Button, Muted } from "@/components/ui";
import { ApiError } from "@/lib/api";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { SimaApi } from "@/lib/services";
import { colors, font, radius, spacing } from "@/theme";

/**
 * The identity step in front of bidding. Signing up and browsing run on a
 * phone number; a bid commits real money on a machine, so the auction asks
 * for SIMA, Azerbaijan's mobile e-signature.
 *
 * Two steps, because the confirmation happens in the member's SIMA app: open
 * a challenge, show the code they should see there, collect the result.
 */
export function SimaGate({ onVerified }: { onVerified?: () => void }) {
  const t = useT();
  const qc = useQueryClient();
  const { refresh } = useAuth();
  const [challenge, setChallenge] = useState<{ reference: string; code: string | null } | null>(null);
  const [err, setErr] = useState<string | null>(null);

  const startMutation = useMutation({
    mutationFn: () => SimaApi.start(),
    onSuccess: (c) => {
      setErr(null);
      if (c.verified) {
        void done();
        return;
      }
      setChallenge({ reference: c.reference, code: c.code });
    },
    onError: (e) => setErr(e instanceof ApiError ? e.message : t("auction.simaFailed")),
  });

  const confirmMutation = useMutation({
    mutationFn: () => SimaApi.confirm(challenge!.reference),
    onSuccess: () => void done(),
    onError: (e) => setErr(e instanceof ApiError ? e.message : t("auction.simaFailed")),
  });

  async function done() {
    setChallenge(null);
    setErr(null);
    // The gate lives on `user`, so the session has to catch up before the
    // bid button can appear.
    await refresh();
    qc.invalidateQueries({ queryKey: ["auction"] });
    onVerified?.();
  }

  return (
    <View
      style={{
        backgroundColor: colors.accentSoft,
        borderWidth: 1,
        borderColor: "#f0dcae",
        borderRadius: radius.lg,
        padding: spacing.md,
        gap: spacing.sm,
      }}
    >
      <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}>
        <Ionicons name="shield-checkmark-outline" size={18} color={colors.accent} />
        <Text style={{ flex: 1, fontSize: font.base, fontWeight: "800", color: colors.foreground }}>
          {t("auction.simaTitle")}
        </Text>
      </View>
      <Muted style={{ color: colors.foreground }}>{t("auction.simaWhy")}</Muted>

      {challenge ? (
        <>
          <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.foreground }}>
            {t("auction.simaWaiting")}
          </Text>
          {challenge.code ? (
            <Text style={{ fontSize: font.xl, fontWeight: "800", letterSpacing: 4, color: colors.foreground }}>
              {t("auction.simaCode", { code: challenge.code })}
            </Text>
          ) : null}
          <Button
            title={t("auction.simaConfirm")}
            icon="checkmark"
            full
            loading={confirmMutation.isPending}
            onPress={() => confirmMutation.mutate()}
          />
        </>
      ) : (
        <Button
          title={t("auction.simaStart")}
          icon="shield-checkmark"
          full
          loading={startMutation.isPending}
          onPress={() => startMutation.mutate()}
        />
      )}

      {err ? <Text style={{ color: colors.danger, fontSize: font.sm }}>{err}</Text> : null}
    </View>
  );
}
