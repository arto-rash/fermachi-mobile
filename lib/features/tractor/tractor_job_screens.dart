// A tractor job as each side sees it (FLOWS.md "Traktor işi"), first come,
// first served since 21 Oct 2026: the farmer orders at a fixed price and
// waits; every tractor owner sees every open job, and the first one in reach
// to press "Qəbul et" gets it and drives it. Offers, date proposals and the
// driver invite are switched off (OFFERS (disabled)).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/routes.dart';
import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/header_actions.dart';
import '../../widgets/map_picker.dart';
import '../../widgets/ui.dart';
import '../../core/photos.dart';
import '../../widgets/photo_header.dart';
import '../home/home_extras.dart' show RoundedPhoto, workPhoto;
import 'job_card.dart' show isMyTurn, jobHint;
import 'payment_methods.dart';
import 'tractor_job_actions.dart';
import 'tractor_order_screen.dart';

void _refreshJob(int id) {
  queryClient.invalidate(Qk.booking(id));
  queryClient.invalidate(const ['bookings']);
  queryClient.invalidate(const ['tractor-nearby']);
}

// Skips `code` (e.g. tractor_busy, operator_busy): a machine key, not a message.
String _err(BuildContext context, Object e) =>
    e is ApiError ? (e.errors?.entries.where((x) => x.key != 'code').firstOrNull?.value.firstOrNull ?? e.message) : context.t.common.error;

// ---------------------------------------------------------------- One job

/// Where the job is on its way from taken to review (E · Tarla timeline):
/// the index of the current step in [_Timeline]. Null when there's no way
/// left (open or cancelled).
int? _timelineAt(String? stage) => switch (stage) {
  'needs_operator' || 'awaiting_funding' || 'awaiting_bank' => 1,
  'ready' => 2,
  'in_progress' => 3,
  'awaiting_confirmation' => 4,
  'completed' => 5,
  _ => null,
};

class TractorJobScreen extends ConsumerWidget {
  const TractorJobScreen({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = booking;
    final me = ref.watch(authProvider).user?.id;
    return QueryBuilder<TractorCatalog>(
      queryKey: const ['tractor-catalog'],
      fetch: TractorApi.catalog,
      builder: (context, cat) => _JobScaffold(job: b, me: me, catalog: cat.data),
    );
  }
}

/// The photo top every job screen shares: the work's photo (the operator in
/// his cab once one drives), the headline, a status tag in the corner.
class _JobHeader extends StatelessWidget {
  const _JobHeader({required this.job, required this.catalog, required this.sheet, required this.title, this.subtitle});
  final Booking job;
  final TractorCatalog? catalog;
  final Widget sheet;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final b = job;
    final photo = b.operator != null ? (url: null, asset: Photos.cab) : workPhoto(catalog, b.category?.id);
    final turn = isMyTurn(b, t);
    final stage = turn ? t.kiss.yourTurn : t.tractorJob.stage[b.stage ?? ''];
    return PhotoHeader(
      imageUrl: photo.url,
      asset: photo.asset,
      height: 250,
      leading: AppIconButton(
        Ionicons.chevronBack,
        label: t.common.back,
        tone: IconTone.glass,
        onPressed: () => context.canPop() ? context.pop() : context.go(Routes.bookings),
      ),
      trailing: stage == null ? null : Tag(stage, tone: turn ? TagTone.warn : TagTone.accent),
      title: title,
      subtitle: subtitle,
      sheet: sheet,
    );
  }
}

/// A job: the farmer waiting on an open one, a tractor owner deciding to take
/// it, and everyone once it's taken.
class _JobScaffold extends StatelessWidget {
  const _JobScaffold({required this.job, required this.me, required this.catalog});
  final Booking job;
  final int? me;
  final TractorCatalog? catalog;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final j = t.tractorJob;
    final b = job;
    final stage = b.stage;
    final isCustomer = b.myRole == 'customer';
    final work = categoryName(b.category?.name, b.category?.slug);
    final ha = '${trimNum(b.estimatedHectares ?? 0)} ${t.common.ha}';
    final open = stage == 'open';
    final title = open
        ? '$work, $ha'
        : b.startDate != null && const ['needs_operator', 'awaiting_funding', 'awaiting_bank', 'ready'].contains(stage)
        ? j.startsOn(date: fmtDayMonth(b.startDate))
        : work;
    final subtitle = open
        ? [
            fmtShortRange(b.windowStart, b.windowEnd),
            if (b.distanceKm != null) j.distance(km: trimNum(b.distanceKm!)),
          ].join(' · ')
        // The other side: the owner sees the farmer, everyone else the owner.
        : [
            if (title != work) '$work, $ha' else ha,
            ?(b.myRole == 'provider' ? b.customer?.name : b.provider?.name),
          ].join(' · ');
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => _refreshJob(b.id),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: _JobHeader(
            job: b,
            catalog: catalog,
            title: title,
            subtitle: subtitle,
            sheet: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg + 2, 0, AppSpacing.lg + 2, AppSpacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (open) ...[
                    // The farmer waits for the first taker; an owner takes it (or learns why not).
                    if (isCustomer) _WaitingForOwner(job: b) else AppCard(child: JobTakeBlock(job: b)),
                    const SizedBox(height: AppSpacing.md),
                    _JobMap(job: b),
                    AppCard(
                      child: Column(
                        children: [
                          // The same rows as the web: work, place, when, price.
                          InfoRow(icon: Ionicons.leafOutline, label: j.workLabel, value: '$work, $ha'),
                          if (b.farm != null)
                            InfoRow(
                              icon: Ionicons.mapOutline,
                              label: j.farm,
                              value: [b.farm!.name, ?b.farm!.regionLabel].join(' · '),
                            ),
                          if (b.farm == null && b.location != null) _PlaceRow(job: b),
                          InfoRow(
                            icon: Ionicons.calendarOutline,
                            label: j.whenLabel,
                            value: dateRange(b.windowStart, b.windowEnd),
                          ),
                          if (!isCustomer && b.customer != null)
                            InfoRow(icon: Ionicons.personOutline, label: t.kiss.farmer, value: b.customer!.name),
                          if (b.offeredTotal != null)
                            InfoRow(
                              icon: Ionicons.cash,
                              label: t.kiss.price,
                              value:
                                  '${fmtMoney(b.offeredTotal)} · ${j.perHa(price: trimNum(b.offeredPricePerHa ?? 0))}',
                            ),
                        ],
                      ),
                    ),
                    if ((b.notes ?? '').isNotEmpty) ...[const SizedBox(height: AppSpacing.sm), MutedText(b.notes!)],
                  ] else ...[
                    // The next step first: what happens now, and the one thing to press, in one card.
                    _NextStep(job: b, me: me),
                    const SizedBox(height: AppSpacing.md),
                    // How it's paid: our bank details while a transfer is checked, cash terms.
                    if (_PaymentInfo.shows(b)) ...[
                      _PaymentInfo(job: b),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    // Cash is paid after the work: nothing is held.
                    if (b.isFunded == true && stage != 'cancelled' && b.paymentMethod != 'cash') ...[
                      _Escrow(job: b),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    TractorJobActions(job: b, me: me),
                    _Agreed(job: b),
                    _JobMap(job: b, top: AppSpacing.md),
                    if (_timelineAt(stage) != null) ...[const SizedBox(height: AppSpacing.md), _Timeline(job: b)],
                  ],
                  // The job's own chat: the farmer, the owner and the operator.
                  if (b.conversationId != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      t.kiss.chat,
                      icon: Ionicons.chatbubbleOutline,
                      variant: ButtonVariant.outline,
                      full: true,
                      onPressed: () => context.push(Routes.conversation(b.conversationId!)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What happens now on the job, for me: "Sənin növbən: ödə." in wheat when
/// it waits on me, else what we wait for. The action sits right under it.
class _NextStep extends StatelessWidget {
  const _NextStep({required this.job, required this.me});
  final Booking job;
  final int? me;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final k = context.c;
    final b = job;
    final hint = jobHint(b, t);
    final (text, icon, act) = switch (b.stage) {
      'cancelled' => (t.kiss.cancelled, Ionicons.closeCircleOutline, false),
      'completed' when hint == null => (t.kiss.allDone, Ionicons.checkmarkCircleOutline, false),
      'ready' when b.myRole == 'customer' && b.paymentMethod == 'cash' => (
        t.tractorJob.startsOn(date: fmtDayMonth(b.startDate)),
        Ionicons.calendarOutline,
        false,
      ),
      'ready' when b.myRole == 'customer' => (
        t.kiss.driverComes(date: fmtDayMonth(b.startDate)),
        Ionicons.shieldCheckmarkOutline,
        false,
      ),
      _ when hint != null => (hint.label, hint.icon, hint.act),
      _ => (t.tractorJob.stage[b.stage ?? ''] ?? '', Ionicons.timeOutline, false),
    };
    if (text.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: act ? k.amberSoft : k.surface2,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: act ? k.accent : k.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 24, color: act ? k.amber : k.subtle),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (act ? t.kiss.yourTurn : t.kiss.nextStep).toUpperCase(),
                      style: eyebrowStyle(color: act ? k.amber : k.muted, size: 11),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      text,
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: k.foreground),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // The one button; nothing when the step is someone else's.
          TractorJobActions(job: b, me: me, part: JobActionsPart.main),
        ],
      ),
    );
  }
}

/// How the job is paid: while a bank transfer is checked, our account and the
/// amount (the farmer); once paid, the method, and for cash who pays whom.
class _PaymentInfo extends StatelessWidget {
  const _PaymentInfo({required this.job});
  final Booking job;

  static bool shows(Booking b) =>
      (b.stage == 'awaiting_bank' && b.myRole == 'customer') ||
      (b.paymentMethod != null && b.myRole != 'operator' && const ['ready', 'in_progress', 'awaiting_confirmation'].contains(b.stage));

  @override
  Widget build(BuildContext context) {
    final p = context.t.payMethod;
    final b = job;
    final cash = b.paymentMethod == 'cash';
    final rate = ((b.commissionRate ?? 0.10) * 100).round();
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        InfoRow(
          icon: cash ? Ionicons.cashOutline : Ionicons.businessOutline,
          label: p.method,
          value: p.name[b.paymentMethod ?? ''] ?? b.paymentMethod ?? '–',
        ),
        if (b.stage == 'awaiting_bank') ...[
          const SizedBox(height: AppSpacing.xs),
          BankDetailsCard(amount: b.totalDue ?? b.agreedPrice, currency: b.currency),
        ],
        if (cash) MutedText(b.myRole == 'customer' ? p.farmerCash : p.ownerCash(rate: rate)),
      ]),
    );
  }
}

/// "945 ₼ qorunur": the farmer's money is held until the work is confirmed.
class _Escrow extends StatelessWidget {
  const _Escrow({required this.job});
  final Booking job;
  @override
  Widget build(BuildContext context) {
    final j = context.t.tractorJob;
    final k = context.c;
    final total = job.totalDue ?? job.agreedPrice;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: k.greenSoft, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Icon(Ionicons.shieldCheckmarkOutline, size: 24, color: k.green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  j.moneyHeld(total: fmtMoney(total)),
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: k.foreground),
                ),
                Text(j.moneyHeldHint, style: TextStyle(fontSize: 12, color: k.subtle)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Taken → paid → start → working → confirmed → review, the current step in
/// wheat.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.job});
  final Booking job;
  @override
  Widget build(BuildContext context) {
    final j = context.t.tractorJob;
    final k = context.c;
    final b = job;
    final at = _timelineAt(b.stage)!;
    final steps = <(String, String?)>[
      (j.tlOffer, null),
      (j.tlPaid, null),
      (j.tlStart, b.startDate == null ? null : fmtDayMonth(b.startDate)),
      (j.tlWorking, b.startedAt == null ? null : fmtDayMonth(b.startedAt)),
      (j.tlConfirm, null),
      (j.tlDone, b.completedAt == null ? null : fmtDayMonth(b.completedAt)),
    ];
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Column(
        children: [
          for (final (i, (label, date)) in steps.indexed)
            SizedBox(
              height: 34,
              child: Stack(
                children: [
                  if (i < steps.length - 1)
                    Positioned(
                      left: 10,
                      top: 24,
                      bottom: -2,
                      child: Container(width: 2, color: i < at ? k.primary : k.border),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (i < at ||
                          (i == at && at == steps.length - 1 && b.stage == 'completed' && b.hasMyReview == true))
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(color: k.primary, shape: BoxShape.circle),
                          child: Icon(Ionicons.checkmark, size: 13, color: k.primaryForeground),
                        )
                      else if (i == at)
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: k.accent,
                            shape: BoxShape.circle,
                            border: Border.all(color: k.amberSoft, width: 5),
                          ),
                        )
                      else
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: k.card,
                            shape: BoxShape.circle,
                            border: Border.all(color: k.border, width: 2),
                          ),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: i == at ? FontWeight.w800 : FontWeight.w600,
                              color: i <= at ? k.foreground : k.muted,
                            ),
                          ),
                        ),
                      ),
                      if (date != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            date,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: k.muted),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Agreed extends StatelessWidget {
  const _Agreed({required this.job});
  final Booking job;
  @override
  Widget build(BuildContext context) {
    final j = context.t.tractorJob;
    final b = job;
    final tr = b.tractor;
    final t = context.t;
    return AppCard(
      child: Column(
        children: [
          InfoRow(
            icon: Ionicons.leafOutline,
            label: j.stepWork,
            value:
                '${categoryName(b.category?.name, b.category?.slug)}, ${trimNum(b.estimatedHectares ?? 0)} ${t.common.ha}',
          ),
          if (b.farm != null)
            InfoRow(icon: Ionicons.mapOutline, label: j.farm, value: [b.farm!.name, ?b.farm!.regionLabel].join(', ')),
          if (b.farm == null && b.location != null) _PlaceRow(job: b),
          if (b.myRole != 'customer' && b.customer != null)
            InfoRow(icon: Ionicons.personOutline, label: t.kiss.farmer, value: b.customer!.name),
          if (b.provider != null && b.myRole != 'provider')
            InfoRow(icon: Ionicons.businessOutline, label: j.owner, value: b.provider!.name),
          if (tr != null)
            InfoRow(
              icon: Ionicons.construct,
              label: j.tractor,
              value: tractorLabel(tr.name, tr.make, tr.model, tr.horsepower),
            ),
          InfoRow(icon: Ionicons.calendar, label: j.workDays, value: dateRange(b.startDate, b.endDate)),
          if (b.myRole != 'operator')
            InfoRow(
              icon: Ionicons.cash,
              label: j.agreed,
              value: '${fmtMoney(b.agreedPrice)} · ${j.perHa(price: trimNum(b.pricePerHa ?? 0))}',
            ),
          if (b.fundingDueAt != null && const ['needs_operator', 'awaiting_funding'].contains(b.stage))
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Align(
                alignment: Alignment.centerLeft,
                child: MutedText(j.fundingDue(date: fmtDateTime(b.fundingDueAt))),
              ),
            ),
        ],
      ),
    );
  }
}

/// The farmer's open job: nobody took it yet, the first owner to take it
/// comes, at the price shown.
class _WaitingForOwner extends StatelessWidget {
  const _WaitingForOwner({required this.job});
  final Booking job;
  @override
  Widget build(BuildContext context) {
    final k = context.t.kiss;
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface2,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Ionicons.timeOutline, size: 24, color: c.subtle),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  k.waitingOwner,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: c.foreground),
                ),
                const SizedBox(height: 2),
                Text(k.waitingOwnerBody, style: TextStyle(fontSize: 13, color: c.subtle)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Whether I can take this open job. The feed says so (`can_take`); the job's
/// own screen only lists my fitting tractors.
bool canTakeJob(Booking b) => b.canTake ?? (b.matchingEquipment ?? const <MatchingTractor>[]).isNotEmpty;

/// The one step on an open job for a tractor owner: "Qəbul et" when a tractor
/// of mine fits (first come, first served), else why not, and for a job I
/// could do with help, WhatsApp to the team.
class JobTakeBlock extends StatefulWidget {
  const JobTakeBlock({
    super.key,
    required this.job,
    this.openAfter = false,
    this.small = false,
    this.compact = false,
  });
  final Booking job;

  /// In a list: the WhatsApp ask as one small muted link, no number.
  final bool compact;

  /// Open the job once taken (from a list); on the job itself it refreshes.
  final bool openAfter;
  final bool small;
  @override
  State<JobTakeBlock> createState() => _JobTakeBlockState();
}

class _JobTakeBlockState extends State<JobTakeBlock> {
  bool _busy = false;

  Future<void> _take() async {
    final k = context.t.kiss;
    final b = widget.job;
    setState(() => _busy = true);
    try {
      await TractorApi.take(b.id);
      _refreshJob(b.id);
      if (!mounted) return;
      showToast(context, k.takenYours);
      if (widget.openAfter) unawaited(context.push(Routes.booking(b.id)));
    } catch (e) {
      if (!mounted) return;
      // Someone was quicker: say so and drop it from the list.
      if (e is ApiError && e.status == 409) {
        showToast(context, k.takenByOther);
        _refreshJob(b.id);
      } else {
        showToast(context, _err(context, e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = context.t.kiss;
    final c = context.c;
    final b = widget.job;
    if (canTakeJob(b)) {
      return AppButton(
        k.take,
        small: widget.small,
        full: !widget.small,
        loading: _busy,
        onPressed: _busy ? null : _take,
      );
    }
    final reason = b.cannotTakeReason;
    final text = switch (reason) {
      'too_far' => k.reasonTooFar(distance: trimNum(b.distanceKm ?? 0), reach: trimNum(b.reachKm ?? 0)),
      'work_not_done' => k.reasonWork,
      'no_tractor' => k.reasonNoTractor,
      'not_approved' => k.reasonNotApproved,
      'tractor_pending' => k.reasonTractorPending,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (text != null)
          reason == 'no_tractor' || reason == 'tractor_pending'
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: TextLink(text, onPressed: () => context.push(Routes.equipment)),
                )
              : Text(
                  text,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.subtle),
                ),
        // Waiting for approval is not something the team can speed up per job.
        if (reason != 'not_approved' && reason != 'tractor_pending') ...[if (text != null) const SizedBox(height: 6), _WhatsAppAsk(compact: widget.compact)],
      ],
    );
  }
}

/// "Bu işi götürmək istəyirsənsə, bizə WhatsApp-da yaz" and the number; hidden
/// when no number is configured.
class _WhatsAppAsk extends StatelessWidget {
  const _WhatsAppAsk({this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) => QueryBuilder<ContactSettings>(
    queryKey: Qk.contact,
    fetch: SettingsApi.contact,
    staleTime: const Duration(minutes: 30),
    builder: (context, q) {
      final n = (q.data?.whatsapp?.isNotEmpty ?? false) ? q.data!.whatsapp! : (q.data?.phone ?? '');
      final digits = n.replaceAll(RegExp(r'[^\d]'), '');
      if (digits.isEmpty) return const SizedBox.shrink();
      final c = context.c;
      Future<bool> open() => launchUrl(Uri.parse('https://wa.me/$digits'), mode: LaunchMode.externalApplication);
      if (compact) {
        return Pressable(
          pressedOpacity: 0.6,
          semanticLabel: 'WhatsApp $n',
          onPressed: open,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Ionicons.logoWhatsapp, size: 14, color: c.muted),
                const SizedBox(width: 4),
                Text(
                  context.t.kiss.whatsappShort,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.muted),
                ),
              ],
            ),
          ),
        );
      }
      return Pressable(
        pressedOpacity: 0.6,
        semanticLabel: 'WhatsApp $n',
        onPressed: open,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(color: context.palette.whatsapp, shape: BoxShape.circle),
                child: const Icon(Ionicons.logoWhatsapp, size: 17, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t.kiss.whatsappAsk,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.foreground),
                    ),
                    Text(n, style: TextStyle(fontSize: 12, color: c.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

// ---------------------------------------------------------------- Open jobs (tractor side)

class NearbyJobsScreen extends ConsumerStatefulWidget {
  const NearbyJobsScreen({super.key});
  @override
  ConsumerState<NearbyJobsScreen> createState() => _NearbyJobsScreenState();
}

class _NearbyJobsScreenState extends ConsumerState<NearbyJobsScreen> {
  int? _work;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final j = t.tractorJob;
    final k = context.c;
    // Every open job, near or far, for the whole tractor side; each says
    // whether I can take it (an unapproved account sees why not).
    return Scaffold(
      appBar: AppBar(title: Text(j.nearbyTitle), actions: tabHeaderActions()),
      body: QueryBuilder<TractorCatalog>(
        queryKey: const ['tractor-catalog'],
        fetch: TractorApi.catalog,
        builder: (context, cat) => QueryBuilder<NearbyJobs>(
          queryKey: ['tractor-nearby', _work],
          fetch: () => TractorApi.nearby(categoryId: _work),
          refetchInterval: const Duration(seconds: 60),
          builder: (context, q) {
            final jobs = q.data?.jobs ?? const <Booking>[];
            final missed = q.data?.missedWorks ?? const <MissedWork>[];
            return RefreshIndicator(
              onRefresh: q.refetch,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg + 2, 0, AppSpacing.lg + 2, AppSpacing.xl),
                children: [
                  // One line: how many, and a work filter (a dropdown, not chips).
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.md),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            q.data == null ? '' : j.nearbySub(n: jobs.length),
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: k.foreground),
                          ),
                        ),
                        _WorkFilter(
                          works: cat.data?.services ?? const <TractorService>[],
                          value: _work,
                          onChanged: (v) => setState(() => _work = v),
                        ),
                      ],
                    ),
                  ),
                  if (q.loading && q.data == null)
                    const SizedBox(height: 240, child: LoadingView())
                  else if (jobs.isEmpty)
                    SizedBox(
                      height: 320,
                      child: EmptyState(icon: Ionicons.leafOutline, title: j.nearbyEmpty),
                    )
                  else
                    for (final job in jobs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _NearbyCard(job: job, catalog: cat.data),
                      ),
                  if (_work == null && missed.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: MissedWorksCard(works: missed),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The work filter on İşlər: a field-like button opening a sheet of works.
class _WorkFilter extends StatelessWidget {
  const _WorkFilter({required this.works, required this.value, required this.onChanged});
  final List<TractorService> works;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final k = context.c;
    final current = works.where((s) => s.categoryId == value).firstOrNull;
    final label = current == null ? t.tractorJob.allServices : categoryName(current.name, current.slug);
    return Pressable(
      semanticLabel: label,
      onPressed: () async {
        final picked = await showModalBottomSheet<int>(
          context: context,
          isScrollControlled: true,
          builder: (context) => SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final (id, name) in [
                    (-1, t.tractorJob.allServices),
                    for (final s in works) (s.categoryId, categoryName(s.name, s.slug)),
                  ])
                    ListTile(
                      title: Text(name),
                      trailing: (id == -1 ? value == null : id == value)
                          ? Icon(Ionicons.checkmark, color: context.c.primary)
                          : null,
                      onTap: () => Navigator.pop(context, id),
                    ),
                ],
              ),
            ),
          ),
        );
        if (picked != null) onChanged(picked == -1 ? null : picked);
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 44, maxWidth: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: k.card,
          border: Border.all(color: k.border),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600, color: k.foreground),
              ),
            ),
            const SizedBox(width: 6),
            Icon(Ionicons.chevronDown, size: 16, color: k.muted),
          ],
        ),
      ),
    );
  }
}

/// Posted in the last two days.
bool _isNew(Booking b) {
  final at = parseIso(b.requestedAt);
  return at != null && DateTime.now().difference(at).inHours < 48;
}

/// The nearest job I can take, large: the work's photo, the farmer's price,
/// and "Qəbul et".
class _NearbyCard extends StatelessWidget {
  const _NearbyCard({required this.job, required this.catalog});
  final Booking job;
  final TractorCatalog? catalog;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final j = t.tractorJob;
    final k = context.c;
    final b = job;
    final photo = workPhoto(catalog, b.category?.id);
    final ha = b.estimatedHectares ?? 0;
    final total = b.offeredTotal ?? (b.referencePricePerHa == null ? null : b.referencePricePerHa! * ha);
    return AppCard(
      padding: EdgeInsets.zero,
      onPressed: () => context.push(Routes.booking(b.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
            child: SizedBox(
              height: 120,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PhotoFill(url: photo.url, asset: photo.asset, topFade: 0, bottomFade: 0),
                  if (b.distanceKm != null)
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Tag(
                        j.distance(km: trimNum(b.distanceKm!)),
                        tone: TagTone.glass,
                        icon: Ionicons.location,
                      ),
                    ),
                  if (_isNew(b)) Positioned(right: 10, top: 10, child: Tag(j.newTag, tone: TagTone.accent)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${categoryName(b.category?.name, b.category?.slug)}, ${trimNum(ha)} ${t.common.ha}',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: k.foreground),
                      ),
                    ),
                    if (total != null && ha > 0)
                      Text(fmtMoney(total), style: displayStyle(size: 20, color: k.foreground)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    ?(b.farm?.regionLabel ?? b.location?.regionLabel),
                    fmtShortRange(b.windowStart, b.windowEnd),
                  ].join(' · '),
                  style: TextStyle(fontSize: 13, color: k.muted),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: JobTakeBlock(job: b, openAfter: true, compact: true)),
                    const SizedBox(width: 10),
                    AppButton(
                      j.details,
                      variant: ButtonVariant.outline,
                      onPressed: () => context.push(Routes.booking(b.id)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The rest, compact: photo, work, distance, window, the farmer's price,
/// then "Qəbul et" or why I can't take it.
class NearbyJobRow extends StatelessWidget {
  const NearbyJobRow({super.key, required this.job, required this.catalog});
  final Booking job;
  final TractorCatalog? catalog;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final j = t.tractorJob;
    final k = context.c;
    final b = job;
    final photo = workPhoto(catalog, b.category?.id);
    final ha = b.estimatedHectares ?? 0;
    final total = b.offeredTotal ?? (b.referencePricePerHa == null ? null : b.referencePricePerHa! * ha);
    return AppCard(
      padding: const EdgeInsets.all(12),
      onPressed: () => context.push(Routes.booking(b.id)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RoundedPhoto(size: 64, url: photo.url, asset: photo.asset),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${categoryName(b.category?.name, b.category?.slug)}, ${trimNum(b.estimatedHectares ?? 0)} ${t.common.ha}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: k.foreground),
                      ),
                    ),
                    if (total != null) ...[
                      const SizedBox(width: 8),
                      Text(fmtMoney(total), style: displayStyle(size: 20, color: k.foreground)),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  [
                    ?(b.farm?.regionLabel ?? b.location?.regionLabel),
                    fmtShortRange(b.windowStart, b.windowEnd),
                    if (b.distanceKm != null) j.distance(km: trimNum(b.distanceKm!)),
                  ].join(' · '),
                  style: TextStyle(fontSize: 12, color: k.muted),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: JobTakeBlock(job: b, openAfter: true, small: true, compact: true),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Jobs are in a tractor's reach, but no tractor of mine does their work:
/// say which works, and open my tractors to add them.
class MissedWorksCard extends StatelessWidget {
  const MissedWorksCard({super.key, required this.works});
  final List<MissedWork> works;
  @override
  Widget build(BuildContext context) {
    // Adding a work is the owner's: a driver of company tractors only can't.
    return QueryBuilder<List<Equipment>>(
      queryKey: Qk.equipment,
      fetch: EquipmentApi.list,
      builder: (context, eq) => (eq.data ?? const <Equipment>[]).any((e) => e.typeSlug == 'tractor' && e.isMine != false) ? _card(context) : const SizedBox.shrink(),
    );
  }

  Widget _card(BuildContext context) {
    final k = context.t.kiss;
    final c = context.c;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onPressed: () => context.push(Routes.equipment),
      child: Row(
        children: [
          Icon(Icons.agriculture, color: c.primary, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  k.missedWorks(works: works.map((w) => categoryName(w.name, w.slug)).join(', ')),
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: c.foreground),
                ),
                const SizedBox(height: 2),
                Text(
                  k.addWork,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: c.primary),
                ),
              ],
            ),
          ),
          Icon(Ionicons.chevronForward, size: 18, color: c.muted),
        ],
      ),
    );
  }
}

/// A place that isn't a saved farm: its name, and the nearest town.
class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.job});
  final Booking job;
  @override
  Widget build(BuildContext context) {
    final l = job.location!;
    final region = l.regionLabel;
    final value = [?l.address, if (region != null && !(l.address ?? '').contains(region)) region].join(', ');
    if (value.isEmpty) return const SizedBox.shrink();
    return InfoRow(icon: Ionicons.locationOutline, label: context.t.kiss.place, value: value);
  }
}

/// Where the job is, on a map: the field (drawn with the order, else the
/// farm's) or the pin, and a link to open it in the phone's maps for the way.
class _JobMap extends StatelessWidget {
  const _JobMap({required this.job, this.top = 0});
  final Booking job;
  final double top;
  @override
  Widget build(BuildContext context) {
    final b = job;
    final lat = b.location?.lat ?? b.farm?.latitude;
    final lng = b.location?.lng ?? b.farm?.longitude;
    if (lat == null || lng == null) return const SizedBox.shrink();
    final field = b.location?.boundary ?? b.farm?.boundary?.toJson();
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MapPicker(
            key: ValueKey('job-map-${b.id}-${field != null}'),
            mode: field != null ? MapMode.polygon : MapMode.point,
            readOnly: true,
            showArea: false,
            centerLat: lat,
            centerLng: lng,
            zoom: 15,
            initialPoint: PointResult(lat, lng),
            initialBoundary: field,
            height: 200,
          ),
          // Left, with a pin, as on the web.
          Align(
            alignment: Alignment.centerLeft,
            child: Pressable(
              pressedOpacity: 0.6,
              onPressed: () => unawaited(
                launchUrl(Uri.parse('https://www.google.com/maps?q=$lat,$lng'), mode: LaunchMode.externalApplication),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Ionicons.locationOutline, size: 18, color: context.c.primary),
                    const SizedBox(width: 6),
                    Text(
                      context.t.kiss.openInMaps,
                      style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: context.c.primary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
