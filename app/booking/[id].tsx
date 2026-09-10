import { Ionicons } from "@expo/vector-icons";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Stack, useLocalSearchParams, useRouter } from "expo-router";
import { useCallback, useEffect, useRef, useState } from "react";
import { Alert, AppState, Linking, Modal, Pressable, ScrollView, Text, View } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { Avatar, Body, Button, Card, Field, InfoRow, LoadingView, Muted, SectionHeader, Stars } from "@/components/ui";
import { WhenPicker } from "@/components/WhenPicker";
import { ApiError } from "@/lib/api";
import { useKeyboardHeight } from "@/lib/useKeyboardHeight";
import { useAuth } from "@/lib/auth";
import { categoryName, fmtDateTime, fmtMoney } from "@/lib/format";
import { useT, type Translator } from "@/lib/locale";
import { qk } from "@/lib/query";
import { BookingApi, MessagingApi } from "@/lib/services";
import type { Booking, Listing, PaymentMethod } from "@/lib/types";
import { colors, font, radius, spacing, statusTone, toneStyles } from "@/theme";

const TYPE_LABEL_KEY: Record<Listing["type"], string> = {
  rental: "listing.typeRental",
  service: "listing.typeService",
  goods: "listing.typeGoods",
};

type Panel = null | "accept" | "complete" | "review" | "pay" | "cancel" | "propose" | "withdraw";

export default function BookingDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const bookingId = Number(id);
  const router = useRouter();
  const t = useT();
  const qc = useQueryClient();
  const insets = useSafeAreaInsets();
  const { user } = useAuth();
  const [panel, setPanel] = useState<Panel>(null);

  const query = useQuery({
    queryKey: qk.booking(bookingId),
    queryFn: () => BookingApi.get(bookingId),
    enabled: Number.isFinite(bookingId),
  });

  // The chat thread is created server-side on accept. Prefer the booking's own
  // conversation_id (a shared per-user thread); fall back to the older
  // one-conversation-per-booking lookup so this works against an un-updated API.
  const conversations = useQuery({ queryKey: qk.conversations, queryFn: MessagingApi.conversations });
  const convoId = query.data?.conversation_id ?? conversations.data?.find((c) => c.booking_id === bookingId)?.id ?? null;

  function refresh() {
    qc.invalidateQueries({ queryKey: qk.booking(bookingId) });
    qc.invalidateQueries({ queryKey: ["bookings"] });
  }

  const startMutation = useMutation({ mutationFn: () => BookingApi.start(bookingId), onSuccess: refresh });
  function doStart() {
    startMutation.mutate(undefined, {
      onError: (e) => Alert.alert(t("booking.couldNotStart"), e instanceof Error ? e.message : t("common.error")),
    });
  }

  const agreeMutation = useMutation({ mutationFn: () => BookingApi.agreePrice(bookingId), onSuccess: refresh });
  function doAgree() {
    agreeMutation.mutate(undefined, {
      onError: (e) => Alert.alert(t("booking.couldNotAgree"), e instanceof Error ? e.message : t("common.error")),
    });
  }

  // Customer releases the held escrow once the provider has marked the job done.
  const confirmDoneMutation = useMutation({ mutationFn: () => BookingApi.confirmDone(bookingId), onSuccess: refresh });
  function doConfirmDone() {
    Alert.alert(t("booking.confirmDone"), t("booking.confirmDoneBody"), [
      { text: t("common.cancel"), style: "cancel" },
      {
        text: t("booking.confirmDoneCta"),
        onPress: () =>
          confirmDoneMutation.mutate(undefined, {
            onError: (e) => Alert.alert(t("booking.couldNotConfirm"), e instanceof Error ? e.message : t("common.error")),
          }),
      },
    ]);
  }

  if (query.isLoading) return <LoadingView />;
  if (query.isError || !query.data) return <Body style={{ padding: spacing.xl }}>{t("booking.couldNotLoad")}</Body>;

  const b = query.data;
  const isOrder = b.kind === "order";
  const isCustomer = user?.id === b.customer?.id;
  const isProvider = user?.id === b.provider?.id;
  const counterparty = isProvider ? b.customer : b.provider;
  const terminal = ["completed", "cancelled", "declined"].includes(b.status);
  const price = b.final_price ?? b.agreed_price ?? b.quoted_price;

  // Price negotiation state: both sides must lock the price before work starts.
  const agreed = b.agreed_price != null;
  const expired = !!b.is_expired;
  const negotiable = !!b.provider && !expired && ["pending", "accepted", "scheduled"].includes(b.status);
  const proposedByMe = b.price_proposed_by != null && b.price_proposed_by === user?.id;

  // Jobs may start at most 2h before their scheduled time (server-enforced).
  const startWindowOpen =
    b.scheduled_for == null ||
    Date.now() >= new Date(b.scheduled_for).getTime() - 2 * 3_600_000;

  // Cancelling is free while pending or before the free-cancel deadline;
  // later it's still possible but a fee applies (warned in the panel).
  const cancelDeadlinePassed =
    b.status !== "pending" && b.cancellable_until != null && new Date(b.cancellable_until).getTime() < Date.now();
  const canCancel = !terminal && b.status !== "in_progress";

  // A cancelled booking with an unpaid late-cancellation fee is payable.
  const owesCancelFee = b.status === "cancelled" && (b.cancellation_fee ?? 0) > 0 && !b.is_paid;

  // Escrow: the buyer funds upfront (held), then both sides confirm done to
  // release the payout. Mirror the server rules so we hide actions it'd reject.
  const funded = !!b.is_funded;
  const providerMarkedDone = b.provider_done_at != null;
  const customerConfirmedDone = b.customer_done_at != null;
  const inEscrow = funded && !b.is_paid && !terminal;
  // Fund escrow once the price is agreed, before work, exactly once.
  const canFund = isCustomer && agreed && !funded && !terminal && ["accepted", "scheduled", "in_progress"].includes(b.status);
  // After the provider marks done, the customer confirms to release the payout.
  const canConfirmDone =
    isCustomer && funded && providerMarkedDone && !customerConfirmedDone && !terminal &&
    (isOrder ? b.status === "accepted" || b.status === "scheduled" : b.status === "in_progress");

  // A plain-language "what to do next" line so the order's state is never a
  // guessing game (the most common confusion in the flow).
  let nextStep: string | null = null;
  if (!terminal) {
    if (isCustomer) {
      if (b.status === "pending") nextStep = t("booking.nextWaitingAccept");
      else if (!agreed) nextStep = t("booking.nextAgreePrice");
      else if (canFund) nextStep = t("booking.nextFund");
      else if (canConfirmDone) nextStep = t("booking.nextConfirm");
      else if (inEscrow) nextStep = t("booking.nextWaitingWork");
    } else if (isProvider) {
      if (b.status === "pending") nextStep = t("booking.nextReviewRequest");
      else if (!agreed) nextStep = t("booking.nextAgreePrice");
      else if (!funded) nextStep = t("booking.nextWaitingPayment");
      else if (providerMarkedDone && !customerConfirmedDone) nextStep = t("booking.nextWaitingCustomerConfirm");
      else nextStep = t("booking.nextDoWork");
    }
  }

  // Which actions are available?
  const actions: { id: string; label: string; icon: keyof typeof Ionicons.glyphMap; variant?: "primary" | "outline" | "danger"; onPress: () => void }[] = [];

  if (isCustomer) {
    if (canCancel) actions.push({ id: "cancel", label: isOrder ? t("booking.cancelOrder") : t("booking.cancelRequest"), icon: "close-circle-outline", variant: "danger", onPress: () => setPanel("cancel") });
    if (owesCancelFee) {
      actions.push({ id: "pay", label: t("booking.payCancellationFee"), icon: "card-outline", onPress: () => setPanel("pay") });
    }
    // Fund escrow upfront, once the price is agreed.
    if (canFund) actions.push({ id: "pay", label: t("booking.payIntoEscrow"), icon: "lock-closed-outline", onPress: () => setPanel("pay") });
    // Release the held payout once the provider has marked the job done.
    if (canConfirmDone) actions.push({ id: "confirmDone", label: t("booking.confirmDone"), icon: "checkmark-done-outline", onPress: () => doConfirmDone() });
    if (b.status === "completed") {
      // One-shot actions disappear once done – no rating twice.
      if (!b.has_my_review) actions.push({ id: "review", label: t("booking.leaveReview"), icon: "star-outline", variant: "outline", onPress: () => setPanel("review") });
    }
  }
  if (isProvider && !isCustomer) {
    if (b.status === "pending" && !expired) {
      actions.push({ id: "accept", label: t("booking.accept"), icon: "checkmark-circle-outline", onPress: () => setPanel("accept") });
    }
    if (b.status === "pending") {
      actions.push({ id: "decline", label: t("booking.decline"), icon: "close-circle-outline", variant: "danger", onPress: () => setPanel("cancel") });
    }
    // Orders go straight from accepted to completed; bookings have a start step.
    // Neither can happen until the price is agreed, and a job only starts
    // close to its scheduled time.
    // A job can only start once the buyer has funded escrow.
    if (!isOrder && agreed && funded && startWindowOpen && (b.status === "accepted" || b.status === "scheduled")) {
      actions.push({ id: "start", label: t("booking.startJob"), icon: "play-circle-outline", onPress: () => doStart() });
    }
    // Provider marks their side done (once) — the customer then confirms to release.
    if (!providerMarkedDone && funded && agreed && (b.status === "in_progress" || (isOrder && (b.status === "accepted" || b.status === "scheduled")))) {
      actions.push({ id: "complete", label: t("booking.markDone"), icon: "checkmark-done-outline", onPress: () => setPanel("complete") });
    }
    // A provider may back out before work starts.
    if ((isOrder && b.status === "accepted") || (!isOrder && (b.status === "accepted" || b.status === "scheduled"))) {
      actions.push({ id: "withdraw", label: t("booking.withdraw"), icon: "exit-outline", variant: "danger", onPress: () => setPanel("withdraw") });
    }
    if (b.status === "completed" && !b.has_my_review) {
      actions.push({ id: "review", label: t("booking.leaveReview"), icon: "star-outline", variant: "outline", onPress: () => setPanel("review") });
    }
  }
  // Provider is ready but the start window hasn't opened yet – explain.
  const showStartWindowHint =
    isProvider && !isOrder && agreed && !startWindowOpen &&
    (b.status === "accepted" || b.status === "scheduled");

  const tone = toneStyles[expired ? "red" : statusTone(b.status)];
  const headerTitle = b.listing?.title ?? (categoryName(b.category?.name, b.category?.slug) || (isOrder ? t("booking.order") : t("booking.booking")));

  return (
    <View style={{ flex: 1 }}>
      <Stack.Screen options={{ title: `#${b.reference}` }} />
      <ScrollView contentContainerStyle={{ padding: spacing.lg, paddingBottom: actions.length ? 140 : insets.bottom + spacing.xl, gap: spacing.md }}>
        {/* Status banner */}
        <View style={{ backgroundColor: tone.bg, borderRadius: radius.lg, padding: spacing.lg, flexDirection: "row", alignItems: "center", gap: spacing.md }}>
          <View style={{ width: 44, height: 44, borderRadius: 22, backgroundColor: "rgba(255,255,255,0.6)", alignItems: "center", justifyContent: "center" }}>
            <Ionicons name={statusIcon(b.status)} size={24} color={tone.fg} />
          </View>
          <View style={{ flex: 1 }}>
            <Text style={{ fontSize: font.lg, fontWeight: "800", color: tone.fg }}>
              {expired ? t("booking.expired") : statusHeadline(b, t)}
            </Text>
            <Text style={{ fontSize: font.sm, color: tone.fg, opacity: 0.85 }}>
              {expired ? t("booking.expiredHint") : headerTitle}
            </Text>
          </View>
        </View>

        {/* A won lot settles as an ordinary order, but the deadline is the
            auction's, so say so where the buyer is looking. */}
        {b.auction_id != null && (
          <View
            style={{
              flexDirection: "row",
              alignItems: "center",
              gap: spacing.sm,
              backgroundColor: colors.card,
              borderWidth: 1,
              borderColor: colors.border,
              borderRadius: radius.lg,
              paddingVertical: spacing.md,
              paddingHorizontal: spacing.lg,
            }}
          >
            <Ionicons name="hammer-outline" size={18} color={colors.primary} />
            <View style={{ flex: 1 }}>
              <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.foreground }}>
                {t("auction.orderFromAuction")}
              </Text>
              {b.auction_payment_due_at && !b.is_funded && (
                <Text style={{ fontSize: font.xs, color: colors.muted }}>
                  {t("auction.payBy", { date: fmtDateTime(b.auction_payment_due_at) })}
                </Text>
              )}
            </View>
            <Pressable onPress={() => router.push(`/auction/${b.auction_id}`)} hitSlop={8}>
              <Text style={{ color: colors.primary, fontWeight: "700", fontSize: font.sm }}>
                {t("auction.lot")}
              </Text>
            </Pressable>
          </View>
        )}

        {/* Plain "what to do next" so the order status is never a guessing game. */}
        {nextStep && !expired && (
          <View style={{ flexDirection: "row", gap: spacing.sm, alignItems: "center", backgroundColor: colors.primarySoft, borderRadius: radius.lg, paddingVertical: spacing.md, paddingHorizontal: spacing.lg }}>
            <Ionicons name="chevron-forward-circle" size={20} color={colors.primary} />
            <Text style={{ flex: 1, fontSize: font.sm, fontWeight: "600", color: colors.primary }}>{nextStep}</Text>
          </View>
        )}

        {(price != null || negotiable) && (
          <Card style={{ gap: spacing.sm }}>
            <View style={{ flexDirection: "row", justifyContent: "space-between", alignItems: "center" }}>
              <View style={{ flex: 1 }}>
                <Muted>
                  {b.final_price != null
                    ? t("booking.finalPrice")
                    : agreed
                      ? t("booking.agreedPrice")
                      : b.quoted_price != null
                        ? b.price_proposed_by == null
                          ? t("booking.quotedPrice")
                          : proposedByMe
                            ? t("booking.yourProposal")
                            : t("booking.theirProposal")
                        : t("booking.priceAgreement")}
                </Muted>
                {price != null ? (
                  <Text style={{ fontSize: font.xxl, fontWeight: "800", color: colors.primary }}>{fmtMoney(price, b.currency)}</Text>
                ) : (
                  <Text style={{ fontSize: font.md, fontWeight: "700", color: colors.muted }}>{t("booking.noPriceYet")}</Text>
                )}
                {/* Buyer service fee (0 today, so hidden; also hidden on cancellation fees). */}
                {isCustomer && (b.buyer_fee ?? 0) > 0 && b.status !== "cancelled" && (
                  <Muted>
                    {t("booking.serviceFee", { rate: Math.round((b.buyer_commission_rate ?? 0) * 100) })}: {fmtMoney(b.buyer_fee, b.currency)}
                  </Muted>
                )}
                {/* Buyer fee and/or delivery make the total differ from the price. */}
                {b.total_due != null && price != null && b.total_due !== price && b.status !== "cancelled" && (
                  <Muted>
                    {t("booking.totalDue")}: {fmtMoney(b.total_due, b.currency)}
                  </Muted>
                )}
              </View>
              <Ionicons
                name={b.final_price != null || agreed ? "checkmark-circle" : "cash-outline"}
                size={30}
                color={b.final_price != null || agreed ? colors.green : colors.primary}
              />
            </View>

            {agreed && b.final_price == null && (
              <Muted>
                {t("booking.priceAgreedOn")}
                {b.price_agreed_at ? ` · ${fmtDateTime(b.price_agreed_at)}` : ""}
              </Muted>
            )}

            {/* Provider sees their take-home after commission. */}
            {isProvider && b.provider_net != null && (b.cancellation_fee ?? 0) === 0 && (
              <View style={{ borderTopWidth: 1, borderTopColor: colors.border, paddingTop: spacing.sm, gap: 2 }}>
                <View style={{ flexDirection: "row", justifyContent: "space-between" }}>
                  <Muted>{t("booking.youReceive")}</Muted>
                  <Text style={{ fontSize: font.md, fontWeight: "800", color: colors.green }}>
                    {fmtMoney(b.provider_net, b.currency)}
                  </Text>
                </View>
                <Muted style={{ fontSize: font.xs }}>
                  {t("booking.commissionNote", { rate: Math.round((b.commission_rate ?? 0.2) * 100) })}
                </Muted>
              </View>
            )}

            {/* Escrow / done-state chips: held in escrow, released, review left */}
            {(inEscrow || b.is_paid || (b.has_my_review && b.status === "completed")) && (
              <View style={{ flexDirection: "row", gap: spacing.sm, flexWrap: "wrap" }}>
                {inEscrow && (
                  <View style={{ flexDirection: "row", alignItems: "center", gap: 4, backgroundColor: colors.accentSoft, borderRadius: radius.pill, paddingVertical: 4, paddingHorizontal: 10 }}>
                    <Ionicons name="lock-closed" size={13} color={colors.amber} />
                    <Text style={{ fontSize: font.xs, fontWeight: "700", color: colors.amber }}>{t("booking.inEscrow")}</Text>
                  </View>
                )}
                {b.is_paid && (
                  <View style={{ flexDirection: "row", alignItems: "center", gap: 4, backgroundColor: colors.greenSoft, borderRadius: radius.pill, paddingVertical: 4, paddingHorizontal: 10 }}>
                    <Ionicons name="checkmark-circle" size={14} color={colors.green} />
                    <Text style={{ fontSize: font.xs, fontWeight: "700", color: colors.green }}>{t("booking.released")}</Text>
                  </View>
                )}
                {b.has_my_review && b.status === "completed" && (
                  <View style={{ flexDirection: "row", alignItems: "center", gap: 4, backgroundColor: colors.accentSoft, borderRadius: radius.pill, paddingVertical: 4, paddingHorizontal: 10 }}>
                    <Ionicons name="star" size={13} color={colors.amber} />
                    <Text style={{ fontSize: font.xs, fontWeight: "700", color: colors.amber }}>{t("booking.reviewed")}</Text>
                  </View>
                )}
              </View>
            )}

            {/* A pending schedule-change proposal – applied when the other side agrees. */}
            {b.proposed_scheduled_for != null && b.final_price == null && negotiable && (
              <View style={{ flexDirection: "row", alignItems: "center", gap: 6 }}>
                <Ionicons name="calendar-outline" size={15} color={colors.amber} />
                <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.amber }}>
                  {t("booking.proposedNewTime")}: {fmtDateTime(b.proposed_scheduled_for)}
                </Text>
              </View>
            )}

            {/* Negotiation controls: agree / counter-offer until both sides lock the price. */}
            {!agreed && b.final_price == null && negotiable && (isCustomer || isProvider) && (
              <>
                {proposedByMe && <Muted>{t("booking.waitingForTheirAgreement")}</Muted>}
                <View style={{ flexDirection: "row", gap: spacing.sm }}>
                  {!proposedByMe && b.quoted_price != null && b.price_proposed_by != null && (
                    <View style={{ flex: 1 }}>
                      <Button title={t("booking.agreeToPrice")} icon="checkmark" loading={agreeMutation.isPending} onPress={doAgree} />
                    </View>
                  )}
                  <View style={{ flex: 1 }}>
                    <Button
                      title={b.quoted_price != null ? t("booking.counterOffer") : t("booking.proposePrice")}
                      icon="swap-horizontal"
                      variant="outline"
                      onPress={() => setPanel("propose")}
                    />
                  </View>
                </View>
                <Muted style={{ fontSize: font.xs }}>{t("booking.negotiationExplainer")}</Muted>
              </>
            )}
          </Card>
        )}

        {/* Details */}
        <Card style={{ gap: 2 }}>
          <SectionHeader>{isOrder ? t("booking.orderDetails") : t("booking.jobDetails")}</SectionHeader>
          {b.category && <InfoRow icon="apps-outline" label={t("booking.category")} value={categoryName(b.category.name, b.category.slug)} />}
          {b.quantity != null && <InfoRow icon="cube-outline" label={t("booking.quantity")} value={String(b.quantity)} />}
          {b.unit_price != null && <InfoRow icon="pricetag-outline" label={t("booking.unitPrice")} value={fmtMoney(b.unit_price, b.currency)} />}
          {b.farm && <InfoRow icon="map-outline" label={t("booking.farm")} value={b.farm.name} />}
          {b.farm?.size_hectares != null && <InfoRow icon="expand-outline" label={t("booking.farmSize")} value={`${b.farm.size_hectares} ${t("common.ha")}`} />}
          {isOrder && b.delivery_method && (
            <InfoRow
              icon={b.delivery_method === "pickup" ? "walk-outline" : "car-outline"}
              label={t("booking.delivery")}
              value={b.delivery_method === "pickup" ? t("booking.deliveryPickup") : t("booking.deliverySeller")}
            />
          )}
          {isOrder && b.delivery_method === "seller_delivery" && b.delivery_fee != null && (
            <InfoRow icon="cash-outline" label={t("booking.deliveryFee")} value={fmtMoney(b.delivery_fee, b.currency)} />
          )}
          {(b.cancellation_fee ?? 0) > 0 && (
            <InfoRow icon="alert-circle-outline" label={t("booking.cancellationFee")} value={fmtMoney(b.cancellation_fee, b.currency)} />
          )}
          {b.location?.address && <InfoRow icon="location-outline" label={t("booking.address")} value={b.location.address} />}
          {!isOrder && <InfoRow icon="calendar-outline" label={t("booking.scheduled")} value={fmtDateTime(b.scheduled_for)} />}
          {isCustomer && !terminal && b.status !== "pending" && b.status !== "in_progress" && b.cancellable_until != null && (
            <InfoRow icon="alarm-outline" label={t("booking.freeCancelUntil")} value={fmtDateTime(b.cancellable_until)} />
          )}
          {b.estimated_hectares != null && <InfoRow icon="resize-outline" label={t("booking.estSize")} value={`${b.estimated_hectares} ${t("common.ha")}`} />}
          {b.actual_hectares != null && <InfoRow icon="checkmark-outline" label={t("booking.actualSize")} value={`${b.actual_hectares} ${t("common.ha")}`} />}
          {b.notes && (
            <View style={{ marginTop: spacing.sm }}>
              <Muted>{t("booking.notes")}</Muted>
              <Body style={{ marginTop: 2 }}>{b.notes}</Body>
            </View>
          )}
          {b.completion_notes && (
            <View style={{ marginTop: spacing.sm }}>
              <Muted>{t("booking.completionNotes")}</Muted>
              <Body style={{ marginTop: 2 }}>{b.completion_notes}</Body>
            </View>
          )}
          {b.cancellation_reason && (
            <View style={{ marginTop: spacing.sm }}>
              <Muted>{t("booking.reason")}</Muted>
              <Body style={{ marginTop: 2, color: colors.danger }}>{b.cancellation_reason}</Body>
            </View>
          )}
        </Card>

        {/* Listing */}
        {b.listing && (
          <Pressable onPress={() => router.push(`/listing/${b.listing!.id}`)}>
            <Card style={{ gap: spacing.sm }}>
              <SectionHeader>{t("booking.listing")}</SectionHeader>
              <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.md }}>
                <View style={{ width: 42, height: 42, borderRadius: 21, backgroundColor: colors.primarySoft, alignItems: "center", justifyContent: "center" }}>
                  <Ionicons name="pricetag" size={20} color={colors.primary} />
                </View>
                <View style={{ flex: 1 }}>
                  <Text style={{ fontSize: font.base, fontWeight: "700", color: colors.foreground }}>{b.listing.title}</Text>
                  <Muted>{categoryName(b.listing.category?.name, b.listing.category?.slug) || t(TYPE_LABEL_KEY[b.listing.type])}</Muted>
                </View>
                <Ionicons name="chevron-forward" size={18} color={colors.muted} />
              </View>
            </Card>
          </Pressable>
        )}

        {/* Counterparty */}
        {counterparty && (
          <Card style={{ gap: spacing.md }}>
            <SectionHeader>{isCustomer ? t("booking.provider") : t("booking.customer")}</SectionHeader>
            <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.md }}>
              <Avatar name={counterparty.name} size={44} />
              <View style={{ flex: 1 }}>
                <Text style={{ fontSize: font.base, fontWeight: "700", color: colors.foreground }}>{counterparty.name}</Text>
                <Stars value={counterparty.rating_avg} count={counterparty.rating_count} size={12} />
              </View>
            </View>
            {convoId != null && <Button title={t("booking.message")} icon="chatbubble-outline" variant="outline" onPress={() => router.push(`/conversation/${convoId}`)} />}
          </Card>
        )}

        {/* The job's done on one side — waiting on the other to confirm + release. */}
        {providerMarkedDone && !customerConfirmedDone && !terminal && (
          <Card style={{ flexDirection: "row", gap: spacing.md, alignItems: "center" }}>
            <Ionicons name="hourglass-outline" size={22} color={colors.amber} />
            <Body style={{ flex: 1, fontSize: font.sm }}>
              {isCustomer ? t("booking.confirmDonePrompt") : t("booking.awaitingCustomerConfirm")}
            </Body>
          </Card>
        )}

        {/* Timeline */}
        <Card style={{ gap: 2 }}>
          <SectionHeader>{t("booking.timeline")}</SectionHeader>
          <InfoRow icon="time-outline" label={t("booking.requested")} value={fmtDateTime(b.requested_at)} />
          {b.started_at && <InfoRow icon="play-outline" label={t("booking.started")} value={fmtDateTime(b.started_at)} />}
          {b.completed_at && <InfoRow icon="flag-outline" label={t("booking.completed")} value={fmtDateTime(b.completed_at)} />}
          {b.cancelled_at && <InfoRow icon="close-outline" label={t("booking.cancelledAt")} value={fmtDateTime(b.cancelled_at)} />}
        </Card>
      </ScrollView>

      {/* Action bar */}
      {actions.length > 0 && (
        <View
          style={{
            position: "absolute",
            left: 0,
            right: 0,
            bottom: 0,
            padding: spacing.lg,
            paddingBottom: insets.bottom + spacing.md,
            backgroundColor: colors.card,
            borderTopWidth: 1,
            borderTopColor: colors.border,
            gap: spacing.sm,
          }}
        >
          {showStartWindowHint && (
            <Muted style={{ textAlign: "center", fontSize: font.xs }}>{t("booking.startWindowHint")}</Muted>
          )}
          {actions.map((a) => (
            <Button key={a.id} title={a.label} icon={a.icon} variant={a.variant ?? "primary"} full loading={a.id === "start" && startMutation.isPending} onPress={a.onPress} />
          ))}
        </View>
      )}

      <ActionPanels
        panel={panel}
        booking={b}
        onClose={() => setPanel(null)}
        onDone={() => {
          // Proceed immediately; delights live in the ambient layer, not here.
          refresh();
        }}
      />
    </View>
  );
}

// ---------------------------------------------------------------- Action panels (slide-up modals)
function ActionPanels({ panel, booking, onClose, onDone }: { panel: Panel; booking: Booking; onClose: () => void; onDone: () => void }) {
  // The sheet is bottom-anchored, so most of its inputs sit exactly where the
  // keyboard appears. Growing the bottom padding by the keyboard height pushes
  // the whole panel above it (edge-to-edge Android does not resize the window).
  const keyboard = useKeyboardHeight();
  return (
    <Modal visible={panel !== null} transparent animationType="slide" onRequestClose={onClose}>
      <Pressable style={{ flex: 1, backgroundColor: "rgba(0,0,0,0.35)" }} onPress={onClose} />
      <View style={{ backgroundColor: colors.background, borderTopLeftRadius: 20, borderTopRightRadius: 20, padding: spacing.lg, paddingBottom: keyboard > 0 ? keyboard + spacing.md : spacing.xxl, gap: spacing.md }}>
        <View style={{ alignSelf: "center", width: 40, height: 4, borderRadius: 2, backgroundColor: colors.border, marginBottom: spacing.sm }} />
        {panel === "accept" && <AcceptPanel booking={booking} onClose={onClose} onDone={onDone} />}
        {panel === "propose" && <ProposePanel booking={booking} onClose={onClose} onDone={onDone} />}
        {panel === "withdraw" && <WithdrawPanel booking={booking} onClose={onClose} onDone={onDone} />}
        {panel === "complete" && <CompletePanel booking={booking} onClose={onClose} onDone={onDone} />}
        {panel === "review" && <ReviewPanel booking={booking} onClose={onClose} onDone={onDone} />}
        {panel === "pay" && <PayPanel booking={booking} onClose={onClose} onDone={onDone} />}
        {panel === "cancel" && <CancelPanel booking={booking} onClose={onClose} onDone={onDone} />}
      </View>
    </Modal>
  );
}

function PanelTitle({ children }: { children: React.ReactNode }) {
  return <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground }}>{children}</Text>;
}

function AcceptPanel({ booking, onClose, onDone }: { booking: Booking; onClose: () => void; onDone: () => void }) {
  const t = useT();
  const [quote, setQuote] = useState(booking.quoted_price != null ? String(booking.quoted_price) : "");
  // Seller-delivery orders: the seller proposes the delivery fee here.
  const sellerDelivers = booking.kind === "order" && booking.delivery_method === "seller_delivery";
  const [deliveryFee, setDeliveryFee] = useState(
    booking.delivery_fee != null ? String(booking.delivery_fee) : "",
  );
  const [err, setErr] = useState<string | null>(null);

  const mutation = useMutation({
    mutationFn: () =>
      BookingApi.accept(booking.id, {
        quoted_price: quote ? parseFloat(quote) : null,
        delivery_fee: sellerDelivers && deliveryFee ? parseFloat(deliveryFee) : null,
      }),
    onSuccess: () => {
      onDone();
      onClose();
    },
    onError: (e) => setErr(e instanceof ApiError ? e.message : t("booking.couldNotAccept")),
  });

  return (
    <>
      <PanelTitle>{booking.kind === "order" ? t("booking.acceptOrder") : t("booking.acceptRequest")}</PanelTitle>
      <Muted>{t("booking.setQuoteHint")}</Muted>
      <Field label={t("booking.quotedPriceAzn")} placeholder={t("common.optional")} keyboardType="decimal-pad" value={quote} onChangeText={setQuote} />
      {sellerDelivers && (
        <Field
          label={t("booking.deliveryFeeAzn")}
          placeholder={t("common.optional")}
          keyboardType="decimal-pad"
          value={deliveryFee}
          onChangeText={setDeliveryFee}
        />
      )}
      {err && <Text style={{ color: colors.danger, fontSize: font.sm }}>{err}</Text>}
      <Button title={t("booking.accept")} icon="checkmark" full loading={mutation.isPending} onPress={() => mutation.mutate()} />
    </>
  );
}

function ProposePanel({ booking, onClose, onDone }: { booking: Booking; onClose: () => void; onDone: () => void }) {
  const t = useT();
  const [price, setPrice] = useState(booking.quoted_price != null ? String(booking.quoted_price) : "");
  // Optionally bundle a new time into the same proposal (rescheduling needs
  // the other side's consent – same as the price).
  const [changeTime, setChangeTime] = useState(false);
  const [when, setWhen] = useState<Date>(() =>
    booking.scheduled_for ? new Date(booking.scheduled_for) : new Date(Date.now() + 86_400_000),
  );
  const [err, setErr] = useState<string | null>(null);

  const isOrder = booking.kind === "order";
  const canSubmit = (!!price && parseFloat(price) > 0) || changeTime;

  const mutation = useMutation({
    mutationFn: () =>
      BookingApi.proposePrice(booking.id, {
        price: price ? parseFloat(price) : undefined,
        scheduled_for: changeTime ? when.toISOString() : undefined,
      }),
    onSuccess: () => {
      onDone();
      onClose();
    },
    onError: (e) => setErr(e instanceof ApiError ? e.message : t("booking.couldNotPropose")),
  });

  return (
    <>
      <PanelTitle>{t("booking.proposePriceTitle")}</PanelTitle>
      <Muted>{t("booking.proposePriceHint")}</Muted>
      <Field label={t("booking.priceAzn")} placeholder={t("booking.finalPricePlaceholder")} keyboardType="decimal-pad" value={price} onChangeText={setPrice} />
      {!isOrder && (
        <>
          <Pressable
            onPress={() => setChangeTime((v) => !v)}
            style={{ flexDirection: "row", alignItems: "center", gap: spacing.sm }}
          >
            <Ionicons name={changeTime ? "checkbox" : "square-outline"} size={22} color={colors.primary} />
            <Text style={{ fontSize: font.base, fontWeight: "600", color: colors.foreground }}>
              {t("booking.changeTimeToo")}
            </Text>
          </Pressable>
          {changeTime && <WhenPicker value={when} onChange={setWhen} />}
        </>
      )}
      {err && <Text style={{ color: colors.danger, fontSize: font.sm }}>{err}</Text>}
      <Button title={t("booking.proposePrice")} icon="swap-horizontal" full disabled={!canSubmit} loading={mutation.isPending} onPress={() => mutation.mutate()} />
    </>
  );
}

function WithdrawPanel({ booking, onClose, onDone }: { booking: Booking; onClose: () => void; onDone: () => void }) {
  const t = useT();
  const [reason, setReason] = useState("");
  const [err, setErr] = useState<string | null>(null);

  const mutation = useMutation({
    mutationFn: () => BookingApi.withdraw(booking.id, reason || undefined),
    onSuccess: () => {
      onDone();
      onClose();
    },
    onError: (e) => setErr(e instanceof ApiError ? e.message : t("booking.couldNotWithdraw")),
  });

  return (
    <>
      <PanelTitle>{t("booking.withdraw")}</PanelTitle>
      <Muted>{t("booking.withdrawHint")}</Muted>
      <Field label={t("booking.reasonOptional")} placeholder={t("booking.reasonPlaceholder")} value={reason} onChangeText={setReason} multiline style={{ minHeight: 70, textAlignVertical: "top" }} />
      {err && <Text style={{ color: colors.danger, fontSize: font.sm }}>{err}</Text>}
      <Button title={t("booking.withdraw")} icon="exit-outline" variant="danger" full loading={mutation.isPending} onPress={() => mutation.mutate()} />
    </>
  );
}

function CompletePanel({ booking, onClose, onDone }: { booking: Booking; onClose: () => void; onDone: () => void }) {
  const t = useT();
  const isOrder = booking.kind === "order";
  const [hectares, setHectares] = useState(booking.estimated_hectares != null ? String(booking.estimated_hectares) : "");
  const [qty, setQty] = useState(booking.quantity != null ? String(booking.quantity) : "");
  const [notes, setNotes] = useState("");
  const [err, setErr] = useState<string | null>(null);
  const lockedPrice = booking.agreed_price ?? booking.quoted_price;

  const mutation = useMutation({
    mutationFn: () =>
      BookingApi.complete(booking.id, {
        actual_hectares: !isOrder && hectares ? parseFloat(hectares) : null,
        quantity: isOrder && qty ? parseFloat(qty) : null,
        completion_notes: notes || null,
      }),
    onSuccess: () => {
      onDone();
      onClose();
    },
    onError: (e) => setErr(e instanceof ApiError ? e.message : t("booking.couldNotComplete")),
  });

  return (
    <>
      <PanelTitle>{isOrder ? t("booking.fulfillOrder") : t("booking.completeAndInvoice")}</PanelTitle>
      {lockedPrice != null && (
        <View style={{ backgroundColor: colors.greenSoft, borderRadius: radius.md, padding: spacing.md, gap: 2 }}>
          <Muted>{t("booking.agreedPrice")}</Muted>
          <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.green }}>{fmtMoney(lockedPrice, booking.currency)}</Text>
          <Muted style={{ fontSize: font.xs }}>{t("booking.priceLockedHint")}</Muted>
        </View>
      )}
      {isOrder ? (
        <Field label={t("booking.quantitySupplied")} placeholder={t("common.optional")} keyboardType="decimal-pad" value={qty} onChangeText={setQty} />
      ) : (
        <Field label={t("booking.actualHectares")} placeholder={t("common.optional")} keyboardType="decimal-pad" value={hectares} onChangeText={setHectares} />
      )}
      <Field label={t("booking.completionNotes")} placeholder={t("common.optional")} value={notes} onChangeText={setNotes} multiline style={{ minHeight: 70, textAlignVertical: "top" }} />
      {err && <Text style={{ color: colors.danger, fontSize: font.sm }}>{err}</Text>}
      <Button title={isOrder ? t("booking.markFulfilled") : t("booking.markCompleted")} icon="checkmark-done" full loading={mutation.isPending} onPress={() => mutation.mutate()} />
    </>
  );
}

function ReviewPanel({ booking, onClose, onDone }: { booking: Booking; onClose: () => void; onDone: () => void }) {
  const t = useT();
  const [rating, setRating] = useState(5);
  const [comment, setComment] = useState("");
  const [err, setErr] = useState<string | null>(null);

  const mutation = useMutation({
    mutationFn: () => BookingApi.review(booking.id, { rating, comment: comment || null }),
    onSuccess: () => {
      onDone();
      onClose();
    },
    onError: (e) => setErr(e instanceof ApiError ? e.message : t("booking.couldNotSubmitReview")),
  });

  return (
    <>
      <PanelTitle>{t("booking.leaveReviewTitle")}</PanelTitle>
      <View style={{ flexDirection: "row", justifyContent: "center", gap: spacing.sm, paddingVertical: spacing.sm }}>
        {[1, 2, 3, 4, 5].map((i) => (
          <Pressable key={i} onPress={() => setRating(i)} hitSlop={6}>
            <Ionicons name={i <= rating ? "star" : "star-outline"} size={38} color={colors.star} />
          </Pressable>
        ))}
      </View>
      <Field label={t("booking.comment")} placeholder={t("booking.commentPlaceholder")} value={comment} onChangeText={setComment} multiline style={{ minHeight: 80, textAlignVertical: "top" }} />
      {err && <Text style={{ color: colors.danger, fontSize: font.sm }}>{err}</Text>}
      <Button title={t("booking.submitReview")} icon="send" full loading={mutation.isPending} onPress={() => mutation.mutate()} />
    </>
  );
}

const METHODS: { value: PaymentMethod; labelKey: string; icon: keyof typeof Ionicons.glyphMap }[] = [
  { value: "cash", labelKey: "booking.methodCash", icon: "cash-outline" },
  { value: "card", labelKey: "booking.methodCard", icon: "card-outline" },
  { value: "mobile_money", labelKey: "booking.methodMobile", icon: "phone-portrait-outline" },
  { value: "bank_transfer", labelKey: "booking.methodBank", icon: "business-outline" },
];

function PayPanel({ booking, onClose, onDone }: { booking: Booking; onClose: () => void; onDone: () => void }) {
  const t = useT();
  // The server validates the exact amount: price + delivery fee, or the
  // late-cancellation fee for a cancelled booking.
  const amount = booking.total_due ?? booking.final_price ?? booking.agreed_price ?? booking.quoted_price ?? 0;
  // A cancelled booking pays a late fee immediately; everything else funds escrow.
  const isFee = booking.status === "cancelled";
  const [method, setMethod] = useState<PaymentMethod>("card");
  const [err, setErr] = useState<string | null>(null);
  // Redirect rail (United Payment): after pay we hold the payment id + open the
  // hosted page, then confirm the escrow when the buyer returns to the app.
  const [pendingId, setPendingId] = useState<number | null>(null);
  const [confirming, setConfirming] = useState(false);
  const polling = useRef(false);

  const done = useCallback(() => {
    onDone();
    onClose();
    Alert.alert(
      t(isFee ? "booking.paymentComplete" : "booking.escrowHeldTitle"),
      t(isFee ? "booking.paymentRecorded" : "booking.escrowHeldBody"),
    );
  }, [isFee, onClose, onDone, t]);

  const mutation = useMutation({
    mutationFn: () => BookingApi.pay(booking.id, { amount, method, currency: booking.currency ?? "AZN" }),
    onSuccess: (payment) => {
      if (payment.checkout_url) {
        // Redirect rail: open the hosted bank page; settle on return.
        setPendingId(payment.id);
        Linking.openURL(payment.checkout_url).catch(() => setErr(t("booking.paymentFailed")));
      } else {
        done(); // instant rail (stub): already funded
      }
    },
    onError: (e) => setErr(e instanceof ApiError ? e.message : t("booking.paymentFailed")),
  });

  const poll = useCallback(async () => {
    if (pendingId == null || polling.current) return;
    polling.current = true;
    setConfirming(true);
    setErr(null);
    try {
      let payment = await BookingApi.confirmPayment(pendingId);
      // The webhook may still be settling; give it a few tries.
      for (let i = 0; i < 4 && payment.status === "processing"; i++) {
        await new Promise((r) => setTimeout(r, 1500));
        payment = await BookingApi.confirmPayment(pendingId);
      }
      if (payment.status === "held" || payment.status === "completed") done();
      else if (payment.status === "failed") setErr(t("booking.paymentDeclined"));
      else setErr(t("booking.paymentStillProcessing"));
    } catch (e) {
      setErr(e instanceof ApiError ? e.message : t("booking.paymentFailed"));
    } finally {
      polling.current = false;
      setConfirming(false);
    }
  }, [pendingId, done, t]);

  // Auto-check when the buyer comes back to the app from the browser.
  useEffect(() => {
    if (pendingId == null) return;
    const sub = AppState.addEventListener("change", (s) => {
      if (s === "active") poll();
    });
    return () => sub.remove();
  }, [pendingId, poll]);

  // Once the hosted page is open, wait for the buyer to finish + return.
  if (pendingId != null) {
    return (
      <>
        <PanelTitle>{t("booking.completingPayment")}</PanelTitle>
        <Muted>{t("booking.completePaymentInBrowser")}</Muted>
        {err && <Text style={{ color: colors.danger, fontSize: font.sm }}>{err}</Text>}
        <Button title={t("booking.iPaidCheckStatus")} icon="refresh" full loading={confirming} onPress={poll} />
      </>
    );
  }

  return (
    <>
      <PanelTitle>{t("booking.pay")} {fmtMoney(amount, booking.currency)}</PanelTitle>
      {!isFee && <Muted>{t("booking.escrowNote")}</Muted>}
      <Muted>{t("booking.choosePaymentMethod")}</Muted>
      <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
        {METHODS.map((m) => {
          const active = method === m.value;
          return (
            <Pressable
              key={m.value}
              onPress={() => setMethod(m.value)}
              style={{ flexDirection: "row", alignItems: "center", gap: 8, borderWidth: 1.5, borderColor: active ? colors.primary : colors.border, borderRadius: radius.md, paddingVertical: 10, paddingHorizontal: 14, backgroundColor: active ? colors.primarySoft : colors.card }}
            >
              <Ionicons name={m.icon} size={18} color={active ? colors.primary : colors.muted} />
              <Text style={{ fontWeight: "600", color: active ? colors.primary : colors.foreground }}>{t(m.labelKey)}</Text>
            </Pressable>
          );
        })}
      </View>
      {err && <Text style={{ color: colors.danger, fontSize: font.sm }}>{err}</Text>}
      <Button title={`${t("booking.pay")} ${fmtMoney(amount, booking.currency)}`} icon="lock-closed" full loading={mutation.isPending} onPress={() => mutation.mutate()} />
    </>
  );
}

function CancelPanel({ booking, onClose, onDone }: { booking: Booking; onClose: () => void; onDone: () => void }) {
  const t = useT();
  const { user } = useAuth();
  const isProvider = user?.id === booking.provider?.id;
  const declining = isProvider && booking.status === "pending";
  const [reason, setReason] = useState("");
  const [err, setErr] = useState<string | null>(null);

  const mutation = useMutation({
    mutationFn: () => (declining ? BookingApi.decline(booking.id, reason || undefined) : BookingApi.cancel(booking.id, reason || undefined)),
    onSuccess: () => {
      onDone();
      onClose();
    },
    onError: (e) => setErr(e instanceof ApiError ? e.message : t("booking.actionFailed")),
  });

  return (
    <>
      <PanelTitle>{declining ? t("booking.declineRequest") : t("booking.cancel")}</PanelTitle>
      <Muted>{declining ? t("booking.declineReasonHint") : t("booking.cancelHint")}</Muted>
      {!declining && booking.status !== "pending" && booking.cancellable_until != null && (
        new Date(booking.cancellable_until).getTime() < Date.now() && booking.agreed_price != null ? (
          // Past the free window with a committed price – warn about the fee.
          <View style={{ flexDirection: "row", gap: spacing.sm, backgroundColor: colors.dangerSoft, borderRadius: radius.md, padding: spacing.md }}>
            <Ionicons name="alert-circle" size={18} color={colors.danger} />
            <Text style={{ flex: 1, fontSize: font.sm, color: colors.danger }}>{t("booking.lateCancelWarning")}</Text>
          </View>
        ) : (
          <Muted style={{ fontSize: font.xs }}>
            {t("booking.freeCancelUntil")}: {fmtDateTime(booking.cancellable_until)}
          </Muted>
        )
      )}
      <Field label={t("booking.reasonOptional")} placeholder={t("booking.reasonPlaceholder")} value={reason} onChangeText={setReason} multiline style={{ minHeight: 70, textAlignVertical: "top" }} />
      {err && <Text style={{ color: colors.danger, fontSize: font.sm }}>{err}</Text>}
      <Button title={declining ? t("booking.decline") : t("booking.cancel")} icon="close-circle" variant="danger" full loading={mutation.isPending} onPress={() => mutation.mutate()} />
    </>
  );
}

// ---------------------------------------------------------------- helpers
function statusIcon(status: string): keyof typeof Ionicons.glyphMap {
  switch (status) {
    case "pending": return "hourglass-outline";
    case "accepted":
    case "scheduled": return "checkmark-circle-outline";
    case "in_progress": return "sync-outline";
    case "completed": return "checkmark-done-circle-outline";
    case "cancelled":
    case "declined": return "close-circle-outline";
    default: return "ellipse-outline";
  }
}

function statusHeadline(b: Booking, t: Translator): string {
  switch (b.status) {
    case "pending": return t("booking.waitingForProvider");
    case "accepted": return t("booking.accepted");
    case "scheduled": return t("booking.scheduledStatus");
    case "in_progress": return t("booking.inProgress");
    case "completed": return b.kind === "order" ? t("booking.fulfilled") : t("booking.completedStatus");
    case "cancelled": return t("booking.cancelledStatus");
    case "declined": return t("booking.declined");
    default: return b.status;
  }
}
