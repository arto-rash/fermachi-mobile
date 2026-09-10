import { useMutation, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { Modal, Pressable, Text, View } from "react-native";
import { Button, Field, Muted } from "@/components/ui";
import { ApiError } from "@/lib/api";
import { fmtMoney } from "@/lib/format";
import { useKeyboardHeight } from "@/lib/useKeyboardHeight";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { AuctionApi } from "@/lib/services";
import type { Auction } from "@/lib/types";
import { colors, font, spacing } from "@/theme";

/**
 * The bid box, as a bottom sheet. The member names the most they will pay;
 * the server bids the minimum needed to keep them ahead, so the quick steps
 * offer the minimum and a couple of increments above it rather than a price.
 */
export function BidSheet({
  auction,
  visible,
  onClose,
}: {
  auction: Auction;
  visible: boolean;
  onClose: () => void;
}) {
  const t = useT();
  const qc = useQueryClient();
  const keyboard = useKeyboardHeight();
  const [amount, setAmount] = useState(String(auction.min_next_bid));
  const [err, setErr] = useState<string | null>(null);
  const [result, setResult] = useState<string | null>(null);

  const mutation = useMutation({
    mutationFn: () => AuctionApi.bid(auction.id, Math.round(Number(amount))),
    onSuccess: ({ auction: fresh, outcome }) => {
      qc.setQueryData(qk.auction(auction.id), fresh);
      qc.invalidateQueries({ queryKey: qk.auctionBids(auction.id) });
      qc.invalidateQueries({ queryKey: ["auctions"] });
      qc.invalidateQueries({ queryKey: ["my-auctions"] });
      setAmount(String(fresh.min_next_bid));
      setResult(
        outcome.reason === "tie_lost"
          ? t("auction.tieLost")
          : outcome.reason === "outbid"
            ? t("auction.outbid")
            : outcome.reason === "raised"
              ? t("auction.raised")
              : t("auction.youLead"),
      );
      if (outcome.am_leading) setTimeout(onClose, 900);
    },
    onError: (e) => {
      setResult(null);
      // The server names the minimum when a bid is short, so use it.
      const body = e instanceof ApiError ? (e.body as { min_next_bid?: number } | null) : null;
      if (body?.min_next_bid) setAmount(String(body.min_next_bid));
      setErr(e instanceof ApiError ? e.message : t("auction.couldNotBid"));
      qc.invalidateQueries({ queryKey: qk.auction(auction.id) });
    },
  });

  const quick = [0, 1, 4].map((n) => auction.min_next_bid + auction.increment * n);

  return (
    <Modal visible={visible} transparent animationType="slide" onRequestClose={onClose}>
      <Pressable style={{ flex: 1, backgroundColor: "rgba(0,0,0,0.35)" }} onPress={onClose} />
      <View
        style={{
          backgroundColor: colors.background,
          borderTopLeftRadius: 20,
          borderTopRightRadius: 20,
          padding: spacing.lg,
          paddingBottom: keyboard > 0 ? keyboard + spacing.md : spacing.xxl,
          gap: spacing.md,
        }}
      >
        <View
          style={{
            alignSelf: "center",
            width: 40,
            height: 4,
            borderRadius: 2,
            backgroundColor: colors.border,
            marginBottom: spacing.sm,
          }}
        />
        <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground }}>
          {t("auction.placeBid")}
        </Text>
        <Muted>{t("auction.minNext", { price: fmtMoney(auction.min_next_bid, auction.currency) })}</Muted>

        <Field
          label={t("auction.yourMax")}
          keyboardType="number-pad"
          value={amount}
          onChangeText={(v) => {
            setErr(null);
            setResult(null);
            setAmount(v.replace(/[^0-9]/g, ""));
          }}
          autoFocus
        />

        <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
          {quick.map((v) => {
            const active = Number(amount) === v;
            return (
              <Pressable
                key={v}
                onPress={() => {
                  setErr(null);
                  setAmount(String(v));
                }}
                style={{
                  backgroundColor: active ? colors.primary : colors.card,
                  borderWidth: 1,
                  borderColor: active ? colors.primary : colors.border,
                  borderRadius: 999,
                  paddingVertical: 8,
                  paddingHorizontal: 14,
                }}
              >
                <Text style={{ color: active ? "#fff" : colors.foreground, fontWeight: "600", fontSize: font.sm }}>
                  {fmtMoney(v, auction.currency)}
                </Text>
              </Pressable>
            );
          })}
        </View>

        <Muted style={{ fontSize: font.xs }}>{t("auction.yourMaxHint")}</Muted>
        <Muted style={{ fontSize: font.xs }}>{t("auction.bidsFinal")}</Muted>

        {result && (
          <Text style={{ color: colors.primary, fontSize: font.sm, fontWeight: "700" }}>{result}</Text>
        )}
        {err && <Text style={{ color: colors.danger, fontSize: font.sm }}>{err}</Text>}

        <Button
          title={t("auction.placeBid")}
          icon="hammer"
          full
          loading={mutation.isPending}
          disabled={!amount}
          onPress={() => mutation.mutate()}
        />
      </View>
    </Modal>
  );
}
