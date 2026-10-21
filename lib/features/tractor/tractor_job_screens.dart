// A tractor job as each side sees it (FLOWS.md "Traktor işi"): the farmer
// compares offers and accepts one; the owner finds nearby jobs and sends
// offers; either side can move the agreed days, the other agrees.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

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
import '../../widgets/chips.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';
import '../../core/photos.dart';
import '../../widgets/photo_header.dart';
import '../home/home_extras.dart' show RoundedPhoto, workPhoto;
import 'operator_hire.dart';
import 'job_card.dart' show isMyTurn, jobHint;
import 'tractor_job_actions.dart';
import 'tractor_order_screen.dart';

void _refreshJob(int id) {
  queryClient.invalidate(Qk.booking(id));
  queryClient.invalidate(['tractor-offers', id]);
  queryClient.invalidate(const ['bookings']);
  queryClient.invalidate(const ['tractor-nearby']);
}

String _err(BuildContext context, Object e) => e is ApiError ? (e.errors?.values.first.first ?? e.message) : context.t.common.error;

// ---------------------------------------------------------------- One job

/// Whose turn it is on the job's way from offer to review (E · Tarla timeline):
/// the index of the current step in [_timeline]. Null when there's no way left
/// (open or cancelled).
int? _timelineAt(String? stage) => switch (stage) {
      'needs_operator' => 1,
      'awaiting_funding' => 2,
      'ready' => 3,
      'in_progress' => 4,
      'awaiting_confirmation' => 5,
      'completed' => 6,
      _ => null,
    };

class TractorJobScreen extends ConsumerWidget {
  const TractorJobScreen({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = booking;
    final me = ref.watch(authProvider).user?.id;
    // The farmer choosing among offers gets the offers' own screen.
    if (b.stage == 'open' && b.myRole == 'customer') return _OffersScreen(job: b, me: me);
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
  const _JobHeader({required this.job, required this.catalog, required this.sheet, this.eyebrow, required this.title, this.subtitle, this.height = 250, this.myTurn});
  final Booking job;
  final TractorCatalog? catalog;
  final Widget sheet;
  final String? eyebrow;
  final String title;
  final String? subtitle;
  final double height;

  /// Overrides whether the job waits on me (the offers screen knows best).
  final bool? myTurn;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final b = job;
    final photo = b.operator != null ? (url: null, asset: Photos.cab) : workPhoto(catalog, b.category?.id);
    final turn = myTurn ?? isMyTurn(b, t);
    final stage = turn ? t.kiss.yourTurn : t.tractorJob.stage[b.stage ?? ''];
    return PhotoHeader(
      imageUrl: photo.url,
      asset: photo.asset,
      height: height,
      leading: AppIconButton(Ionicons.chevronBack, label: t.common.back, tone: IconTone.glass,
          onPressed: () => context.canPop() ? context.pop() : context.go(Routes.bookings)),
      trailing: stage == null ? null : Tag(stage, tone: turn ? TagTone.warn : TagTone.accent),
      eyebrow: eyebrow,
      title: title,
      subtitle: subtitle,
      sheet: sheet,
    );
  }
}

/// A job once an offer is taken (and an owner's view of an open one).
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
        : b.startDate != null && const ['needs_operator', 'awaiting_funding', 'ready'].contains(stage)
            ? j.startsOn(date: fmtDayMonth(b.startDate))
            : work;
    final subtitle = open
        ? [fmtShortRange(b.windowStart, b.windowEnd), if (b.distanceKm != null) j.distance(km: trimNum(b.distanceKm!))].join(' · ')
        // The other side: the owner sees the farmer, everyone else the owner.
        : [if (title != work) '$work, $ha' else ha, ?(b.myRole == 'provider' ? b.customer?.name : b.provider?.name)].join(' · ');
    // The operator card carries the chat for whoever isn't driving.
    final chatOnCard = b.operator != null && b.myRole != 'operator';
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
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (open) ...[
                  // An owner on an open job: their offer is the next step.
                  _MyOfferOnJob(job: b),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: Column(children: [
                      InfoRow(icon: Ionicons.resize, label: j.area, value: ha),
                      InfoRow(icon: Ionicons.calendarOutline, label: j.window, value: dateRange(b.windowStart, b.windowEnd)),
                      if (b.farm != null) InfoRow(icon: Ionicons.mapOutline, label: j.farm, value: [b.farm!.name, ?b.farm!.region].join(', ')),
                      if (!isCustomer && b.customer != null) InfoRow(icon: Ionicons.personOutline, label: t.kiss.farmer, value: b.customer!.name),
                    ]),
                  ),
                  if ((b.notes ?? '').isNotEmpty) ...[const SizedBox(height: AppSpacing.sm), MutedText(b.notes!)],
                ] else ...[
                  // The next step first: what happens now, and the one thing to press, in one card.
                  _NextStep(job: b, me: me),
                  const SizedBox(height: AppSpacing.md),
                  if (b.isFunded == true && stage != 'cancelled') ...[_Escrow(job: b), const SizedBox(height: AppSpacing.md)],
                  // Who drives (never a card for myself). Hiring sits in the next step.
                  if (b.operator != null) ...[OperatorSection(job: b), const SizedBox(height: AppSpacing.md)],
                  TractorJobActions(job: b, me: me),
                  _Agreed(job: b),
                  const SizedBox(height: AppSpacing.md),
                  _Dates(job: b, me: me),
                  if (_timelineAt(stage) != null) ...[const SizedBox(height: AppSpacing.md), _Timeline(job: b)],
                ],
                // The job's own chat: the farmer, the owner and the operator.
                if (b.conversationId != null && !chatOnCard) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppButton(t.kiss.chat, icon: Ionicons.chatbubbleOutline, variant: ButtonVariant.outline, full: true,
                      onPressed: () => context.push(Routes.conversation(b.conversationId!))),
                ],
              ]),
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
      'ready' when b.myRole == 'customer' => (t.kiss.driverComes(date: fmtDayMonth(b.startDate)), Ionicons.shieldCheckmarkOutline, false),
      _ when hint != null => (hint.label, hint.icon, hint.act),
      _ => (t.tractorJob.stage[b.stage ?? ''] ?? '', Ionicons.timeOutline, false),
    };
    if (text.isEmpty) return const SizedBox.shrink();
    // The owner hiring a driver: the picker's buttons are the action.
    final hiring = b.myRole == 'provider' && b.operator == null && b.stage == 'needs_operator';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: act ? k.amberSoft : k.surface2,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: act ? k.accent : k.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(icon, size: 24, color: act ? k.amber : k.subtle),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text((act ? t.kiss.yourTurn : t.kiss.nextStep).toUpperCase(), style: eyebrowStyle(color: act ? k.amber : k.muted, size: 11)),
              const SizedBox(height: 2),
              Text(text, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: k.foreground)),
            ]),
          ),
        ]),
        if (hiring) ...[const SizedBox(height: AppSpacing.md), OperatorSection(job: b, bare: true)],
        // The one button; nothing when the step is someone else's.
        TractorJobActions(job: b, me: me, part: JobActionsPart.main),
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
      child: Row(children: [
        Icon(Ionicons.shieldCheckmarkOutline, size: 24, color: k.green),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(j.moneyHeld(total: fmtMoney(total)), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: k.foreground)),
            Text(j.moneyHeldHint, style: TextStyle(fontSize: 12, color: k.subtle)),
          ]),
        ),
      ]),
    );
  }
}

/// Offer → operator → paid → start → working → confirmed → review, the
/// current step in wheat.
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
      (j.tlOperator, null),
      (j.tlPaid, null),
      (j.tlStart, b.startDate == null ? null : fmtDayMonth(b.startDate)),
      (j.tlWorking, b.startedAt == null ? null : fmtDayMonth(b.startedAt)),
      (j.tlConfirm, null),
      (j.tlDone, b.completedAt == null ? null : fmtDayMonth(b.completedAt)),
    ];
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Column(children: [
        for (final (i, (label, date)) in steps.indexed)
          SizedBox(
            height: 34,
            child: Stack(children: [
              if (i < steps.length - 1)
                Positioned(left: 10, top: 24, bottom: -2, child: Container(width: 2, color: i < at ? k.primary : k.border)),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (i < at || (i == at && at == steps.length - 1 && b.stage == 'completed' && b.hasMyReview == true))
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
                    decoration: BoxDecoration(color: k.accent, shape: BoxShape.circle, border: Border.all(color: k.amberSoft, width: 5)),
                  )
                else
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(color: k.card, shape: BoxShape.circle, border: Border.all(color: k.border, width: 2)),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(label,
                        style: TextStyle(fontSize: 14, fontWeight: i == at ? FontWeight.w800 : FontWeight.w600, color: i <= at ? k.foreground : k.muted)),
                  ),
                ),
                if (date != null)
                  Padding(padding: const EdgeInsets.only(top: 3), child: Text(date, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: k.muted))),
              ]),
            ]),
          ),
      ]),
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
      child: Column(children: [
        InfoRow(icon: Ionicons.leafOutline, label: j.stepWork,
            value: '${categoryName(b.category?.name, b.category?.slug)}, ${trimNum(b.estimatedHectares ?? 0)} ${t.common.ha}'),
        if (b.farm != null) InfoRow(icon: Ionicons.mapOutline, label: j.farm, value: [b.farm!.name, ?b.farm!.region].join(', ')),
        if (b.myRole != 'customer' && b.customer != null) InfoRow(icon: Ionicons.personOutline, label: t.kiss.farmer, value: b.customer!.name),
        if (b.provider != null && b.myRole != 'provider') InfoRow(icon: Ionicons.businessOutline, label: j.owner, value: b.provider!.name),
        if (tr != null)
          InfoRow(
            icon: Ionicons.construct,
            label: j.tractor,
            value: tractorLabel(tr.name, tr.make, tr.model, tr.horsepower),
          ),
        InfoRow(icon: Ionicons.calendar, label: j.workDays, value: dateRange(b.startDate, b.endDate)),
        if (b.myRole != 'operator')
          InfoRow(icon: Ionicons.cash, label: j.agreed, value: '${fmtMoney(b.agreedPrice)} · ${j.perHa(price: trimNum(b.pricePerHa ?? 0))}'),
        if (b.fundingDueAt != null && const ['needs_operator', 'awaiting_funding'].contains(b.stage))
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Align(alignment: Alignment.centerLeft, child: MutedText(j.fundingDue(date: fmtDateTime(b.fundingDueAt)))),
          ),
      ]),
    );
  }
}

/// Agreed days and how to move them (both sides agree).
class _Dates extends StatefulWidget {
  const _Dates({required this.job, required this.me});
  final Booking job;
  final int? me;
  @override
  State<_Dates> createState() => _DatesState();
}

class _DatesState extends State<_Dates> {
  bool _busy = false;

  Future<void> _run(Future<Object?> Function() f) async {
    setState(() => _busy = true);
    try {
      await f();
      _refreshJob(widget.job.id);
    } catch (e) {
      if (mounted) showToast(context, _err(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _propose() async {
    final b = widget.job;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final ws = DateTime.parse(b.windowStart!);
    final first = ws.isBefore(today) ? today : ws;
    final last = DateTime.parse(b.windowEnd!);
    if (last.isBefore(first)) return;
    final r = await showDateRangePicker(context: context, firstDate: first, lastDate: last, helpText: context.t.tractorJob.workDays);
    if (r == null) return;
    await _run(() => TractorApi.proposeDates(b.id, isoDate(r.start), isoDate(r.end)));
  }

  @override
  Widget build(BuildContext context) {
    final j = context.t.tractorJob;
    final b = widget.job;
    if (!['needs_operator', 'awaiting_funding', 'ready'].contains(b.stage) || b.myRole == 'operator') return const SizedBox.shrink();
    if (b.proposedStartDate != null) {
      final mine = b.datesProposedBy == widget.me;
      return AppCard(
        color: context.c.amberSoft,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(j.proposedDates(dates: dateRange(b.proposedStartDate, b.proposedEndDate)),
              style: TextStyle(fontWeight: FontWeight.w600, color: context.c.foreground)),
          const SizedBox(height: AppSpacing.sm),
          if (mine) MutedText(j.waitingDates)
          else AppButton(j.agreeDates, icon: Ionicons.checkmark, loading: _busy, onPressed: _busy ? null : () => _run(() => TractorApi.agreeDates(b.id))),
        ]),
      );
    }
    return AppButton(j.proposeDates, icon: Ionicons.calendarOutline, variant: ButtonVariant.outline, full: true, loading: _busy,
        onPressed: _busy ? null : _propose);
  }
}

/// The farmer's view of an open job: a photo of the work, every offer with
/// a hint (earliest, cheapest, over the range), one to pick and agree to.
class _OffersScreen extends StatefulWidget {
  const _OffersScreen({required this.job, required this.me});
  final Booking job;
  final int? me;
  @override
  State<_OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<_OffersScreen> {
  String _sort = 'price';
  int? _picked;
  bool _accepting = false;

  Future<void> _accept(JobOffer o) async {
    // The button already says "{name} ilə razılaş": no second question.
    setState(() => _accepting = true);
    try {
      await TractorApi.acceptOffer(o.id);
      _refreshJob(widget.job.id);
    } catch (e) {
      if (mounted) showToast(context, _err(context, e));
    } finally {
      if (mounted) setState(() => _accepting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final j = t.tractorJob;
    final k = context.c;
    final b = widget.job;
    final ha = b.estimatedHectares ?? 0;
    return QueryBuilder<TractorCatalog>(
      queryKey: const ['tractor-catalog'],
      fetch: TractorApi.catalog,
      builder: (context, cat) => QueryBuilder<List<JobOffer>>(
        queryKey: ['tractor-offers', b.id],
        fetch: () => TractorApi.offers(b.id),
        refetchInterval: const Duration(seconds: 30),
        builder: (context, q) {
          final all = (q.data ?? const <JobOffer>[]).where((o) => o.status == 'pending').toList();
          all.sort((x, y) => switch (_sort) {
                'date' => x.startDate.compareTo(y.startDate),
                'rating' => (y.provider?.ratingAvg ?? 0).compareTo(x.provider?.ratingAvg ?? 0),
                _ => x.pricePerHa.compareTo(y.pricePerHa),
              });
          final cheapest = all.isEmpty ? null : all.map((o) => o.pricePerHa).reduce((a, c) => a < c ? a : c);
          final earliest = all.isEmpty ? null : all.map((o) => o.startDate).reduce((a, c) => a.compareTo(c) <= 0 ? a : c);
          final picked = all.where((o) => o.id == _picked).firstOrNull;
          return Scaffold(
            body: RefreshIndicator(
              onRefresh: () async => _refreshJob(b.id),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: _JobHeader(
                  job: b,
                  catalog: cat.data,
                  height: 270,
                  myTurn: all.isNotEmpty,
                  eyebrow: t.home.yourOrder,
                  title: '${categoryName(b.category?.name, b.category?.slug)}, ${trimNum(ha)} ${t.common.ha}',
                  subtitle: [?b.farm?.region, fmtShortRange(b.windowStart, b.windowEnd)].join(' · '),
                  sheet: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg + 2, 0, AppSpacing.lg + 2, AppSpacing.xxl),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      if (all.isEmpty)
                        q.loading ? const SizedBox(height: 120, child: LoadingView()) : AppCard(child: MutedText(t.kiss.waitingOffers))
                      else ...[
                        Row(children: [
                          Expanded(child: Text(j.pickOne(n: all.length), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: k.subtle))),
                          if (all.length >= 3)
                            for (final (key, label) in [('price', j.sortPrice), ('date', j.sortDate), ('rating', '★')])
                            Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: Pill(label, small: true, active: _sort == key, onPressed: () => setState(() => _sort = key)),
                            ),
                        ]),
                        const SizedBox(height: AppSpacing.sm),
                        for (final o in all)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _OfferRow(
                              offer: o,
                              selected: o.id == _picked,
                              tag: b.priceMaxPerHa != null && o.pricePerHa > b.priceMaxPerHa!
                                  ? Tag(j.tagAbove(price: trimNum(o.pricePerHa - b.priceMaxPerHa!)), tone: TagTone.warn)
                                  : all.length > 1 && o.pricePerHa == cheapest
                                      ? Tag(j.tagCheapest, tone: TagTone.ok)
                                      : all.length > 1 && o.startDate == earliest
                                          ? Tag(j.tagEarliest, tone: TagTone.ok)
                                          : null,
                              onPressed: () => setState(() => _picked = o.id),
                            ),
                          ),
                      ],
                      if ((b.notes ?? '').isNotEmpty) ...[const SizedBox(height: AppSpacing.sm), MutedText(b.notes!)],
                      const SizedBox(height: AppSpacing.md),
                      TractorJobActions(job: b, me: widget.me),
                    ]),
                  ),
                ),
              ),
            ),
            bottomNavigationBar: picked == null
                ? null
                : _AgreeBar(
                    hectares: ha,
                    offer: picked,
                    loading: _accepting,
                    onAgree: _accepting ? null : () => _accept(picked),
                  ),
          );
        },
      ),
    );
  }
}

/// One offer: who, which tractor, when, how much; tap to pick it.
class _OfferRow extends StatelessWidget {
  const _OfferRow({required this.offer, required this.selected, required this.onPressed, this.tag});
  final JobOffer offer;
  final bool selected;
  final Widget? tag;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final j = context.t.tractorJob;
    final k = context.c;
    final o = offer;
    final p = o.provider;
    final eq = o.equipment;
    final photo = (p?.avatarUrl ?? '').isNotEmpty ? p!.avatarUrl : eq?.photos.firstOrNull;
    final sub = [
      if (eq != null) tractorLabel(eq.name, eq.make, eq.model, null),
      if ((p?.ratingCount ?? 0) > 0) '★ ${p!.ratingAvg.toStringAsFixed(1)}',
    ].join(' · ');
    return Pressable(
      onPressed: onPressed,
      selected: selected,
      semanticLabel: '${p?.name ?? ''}, ${j.perHa(price: trimNum(o.pricePerHa))}',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        decoration: BoxDecoration(
          color: k.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? k.primary : k.border, width: selected ? 2 : 1),
        ),
        child: Row(children: [
          Avatar(name: p?.name, uri: photo, size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p?.name ?? '–', maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: k.foreground)),
              if (sub.isNotEmpty) Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: k.muted)),
              const SizedBox(height: 4),
              Wrap(spacing: 6, runSpacing: 4, children: [Tag(fmtShortRange(o.startDate, o.endDate)), ?tag]),
              if ((o.note ?? '').isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: MutedText(o.note!)),
            ]),
          ),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text.rich(TextSpan(children: [
              TextSpan(text: '${trimNum(o.pricePerHa)} ₼', style: displayStyle(size: 22, color: k.foreground)),
              TextSpan(text: ' /${context.t.common.ha}', style: TextStyle(fontSize: 11, color: k.muted)),
            ])),
            const SizedBox(height: 6),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? k.primary : null,
                border: selected ? null : Border.all(color: k.border, width: 2),
              ),
              child: selected ? Icon(Ionicons.checkmark, size: 14, color: k.primaryForeground) : null,
            ),
          ]),
        ]),
      ),
    );
  }
}

/// "15 ha × 63 ₼ / 945 ₼" and the one button that takes the picked offer.
class _AgreeBar extends StatelessWidget {
  const _AgreeBar({required this.hectares, required this.offer, required this.loading, required this.onAgree});
  final double hectares;
  final JobOffer offer;
  final bool loading;
  final VoidCallback? onAgree;
  @override
  Widget build(BuildContext context) {
    final j = context.t.tractorJob;
    final k = context.c;
    final total = offer.totalPrice ?? offer.pricePerHa * hectares;
    return Container(
      padding: EdgeInsets.fromLTRB(22, 14, 22, 14 + MediaQuery.paddingOf(context).bottom),
      decoration: BoxDecoration(color: k.card, border: Border(top: BorderSide(color: k.border))),
      child: Row(children: [
        Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(j.haTimes(ha: trimNum(hectares), price: trimNum(offer.pricePerHa)), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: k.muted)),
          Text(fmtMoney(total), style: displayStyle(size: 26, color: k.foreground)),
        ]),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton(j.agreeWith(name: offer.provider?.name ?? ''), large: true, full: true, loading: loading, onPressed: onAgree),
        ),
      ]),
    );
  }
}

/// An owner looking at an open job: their pending offer (change / withdraw)
/// or a way to send one.
class _MyOfferOnJob extends StatefulWidget {
  const _MyOfferOnJob({required this.job});
  final Booking job;
  @override
  State<_MyOfferOnJob> createState() => _MyOfferOnJobState();
}

class _MyOfferOnJobState extends State<_MyOfferOnJob> {
  bool _busy = false;

  Future<void> _withdraw(JobOffer o) async {
    setState(() => _busy = true);
    try {
      await TractorApi.withdrawOffer(o.id);
      _refreshJob(widget.job.id);
    } catch (e) {
      if (mounted) showToast(context, _err(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final j = context.t.tractorJob;
    final job = widget.job;
    final canOffer = (job.matchingEquipment ?? const []).isNotEmpty;
    return QueryBuilder<List<JobOffer>>(
      queryKey: ['tractor-offers', job.id],
      fetch: () => TractorApi.offers(job.id),
      builder: (context, q) {
        final mine = (q.data ?? const <JobOffer>[]).where((o) => o.status == 'pending').firstOrNull;
        return AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (mine != null) ...[
              Text(j.myOffer(price: trimNum(mine.pricePerHa)), style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
              MutedText(dateRange(mine.startDate, mine.endDate)),
              const SizedBox(height: AppSpacing.sm),
              Row(children: [
                if (canOffer) ...[
                  AppButton(j.editOffer, small: true, variant: ButtonVariant.outline, onPressed: () => showOfferSheet(context, job, null, existing: mine)),
                  const SizedBox(width: AppSpacing.sm),
                ],
                AppButton(j.withdrawOffer, small: true, variant: ButtonVariant.outline, loading: _busy, onPressed: _busy ? null : () => _withdraw(mine)),
              ]),
            ] else if (canOffer)
              AppButton(j.sendOffer, icon: Ionicons.paperPlaneOutline, full: true, onPressed: () => showOfferSheet(context, job, null))
            else
              MutedText(j.noFreeTractor),
          ]),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- Nearby jobs (owner)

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
    final user = ref.watch(authProvider).user;
    final approved = user?.isTractorOwner == true && user?.ownerStatus == 'approved';
    return Scaffold(
      appBar: AppBar(),
      body: !approved
          ? EmptyState(icon: Ionicons.timeOutline, title: j.notApprovedOwner,
              action: AppButton(t.accountTypes.complete, variant: ButtonVariant.outline, onPressed: () => context.push(Routes.ownerSetup)))
          : QueryBuilder<TractorCatalog>(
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
                        Text(j.ownerEyebrow.toUpperCase(), style: eyebrowStyle(color: k.green)),
                        const SizedBox(height: 2),
                        Text(j.nearbyTitle, style: displayStyle(size: 32, color: k.foreground)),
                        if (q.data != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(j.nearbySub(n: jobs.length), style: TextStyle(fontSize: 14, color: k.muted)),
                          ),
                        const SizedBox(height: AppSpacing.md),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          child: Row(children: [
                            Padding(
                              padding: const EdgeInsets.only(right: AppSpacing.sm),
                              child: Pill(j.allServices, active: _work == null, onPressed: () => setState(() => _work = null)),
                            ),
                            for (final s in cat.data?.services ?? const <TractorService>[])
                              Padding(
                                padding: const EdgeInsets.only(right: AppSpacing.sm),
                                child: Pill(categoryName(s.name, s.slug), active: _work == s.categoryId,
                                    onPressed: () => setState(() => _work = s.categoryId)),
                              ),
                          ]),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (q.loading && q.data == null)
                          const SizedBox(height: 240, child: LoadingView())
                        else if (jobs.isEmpty)
                          SizedBox(height: 320, child: EmptyState(icon: Ionicons.leafOutline, title: j.nearbyEmpty))
                        else
                          for (final (i, job) in jobs.indexed)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: i == 0 ? _NearbyCard(job: job, catalog: cat.data) : NearbyJobRow(job: job, catalog: cat.data),
                            ),
                        if (_work == null && missed.isNotEmpty)
                          Padding(padding: const EdgeInsets.only(top: 4), child: MissedWorksCard(works: missed)),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}

/// My tractor's rate for the work against the farmer's range, as a tag.
Widget? _rateTag(BuildContext context, Booking b) {
  final j = context.t.tractorJob;
  final rate = (b.matchingEquipment ?? const <MatchingTractor>[]).map((e) => e.rate).whereType<double>().firstOrNull;
  // KISS: no farmer's range to compare with; my price for the work.
  if (rate == null) return null;
  return Tag(j.perHa(price: trimNum(rate)), tone: TagTone.ok);
}

/// Posted in the last two days.
bool _isNew(Booking b) {
  final at = parseIso(b.requestedAt);
  return at != null && DateTime.now().difference(at).inHours < 48;
}

/// The nearest job, large: the work's photo, the rough earnings, the farmer's
/// range against mine, and the offer.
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
    final rate = (b.matchingEquipment ?? const <MatchingTractor>[]).map((e) => e.rate).whereType<double>().firstOrNull;
    final perHa = rate ?? b.priceMaxPerHa ?? b.referencePricePerHa;
    final mine = b.myOffer?.status == 'pending' ? b.myOffer : null;
    final tag = _rateTag(context, b);
    return AppCard(
      padding: EdgeInsets.zero,
      onPressed: () => context.push(Routes.booking(b.id)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
          child: SizedBox(
            height: 120,
            child: Stack(fit: StackFit.expand, children: [
              PhotoFill(url: photo.url, asset: photo.asset, topFade: 0, bottomFade: 0),
              if (b.distanceKm != null)
                Positioned(left: 10, top: 10, child: Tag(j.distance(km: trimNum(b.distanceKm!)), tone: TagTone.glass, icon: Ionicons.location)),
              if (_isNew(b)) Positioned(right: 10, top: 10, child: Tag(j.newTag, tone: TagTone.accent)),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(
                child: Text('${categoryName(b.category?.name, b.category?.slug)}, ${trimNum(ha)} ${t.common.ha}',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: k.foreground)),
              ),
              if (perHa != null && ha > 0) Text('~${fmtMoney(perHa * ha)}', style: displayStyle(size: 20, color: k.foreground)),
            ]),
            const SizedBox(height: 2),
            Text([?b.farm?.region, fmtShortRange(b.windowStart, b.windowEnd)].join(' · '), style: TextStyle(fontSize: 13, color: k.muted)),
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: [
              ?tag,
              if ((b.offersCount ?? 0) > 0) Tag(j.offersSoFar(n: b.offersCount!)),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: mine != null
                    ? AppButton(j.myOffer(price: trimNum(mine.pricePerHa)), variant: ButtonVariant.outline,
                        onPressed: () => context.push(Routes.booking(b.id)))
                    : AppButton(j.sendOffer, onPressed: () => showOfferSheet(context, b, catalog)),
              ),
              const SizedBox(width: 10),
              AppButton(j.details, variant: ButtonVariant.outline, onPressed: () => context.push(Routes.booking(b.id))),
            ]),
          ]),
        ),
      ]),
    );
  }
}

/// The rest, compact: photo, work, distance, window, my rate. With
/// [withOffer] (Əsas) it carries the one-tap "Təklif göndər".
class NearbyJobRow extends StatelessWidget {
  const NearbyJobRow({super.key, required this.job, required this.catalog, this.withOffer = false});
  final Booking job;
  final TractorCatalog? catalog;
  final bool withOffer;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final j = t.tractorJob;
    final k = context.c;
    final b = job;
    final photo = workPhoto(catalog, b.category?.id);
    final mine = b.myOffer?.status == 'pending' ? b.myOffer : null;
    final tag = mine != null ? Tag(j.myOffer(price: trimNum(mine.pricePerHa)), tone: TagTone.ok) : _rateTag(context, b);
    return AppCard(
      padding: const EdgeInsets.all(12),
      onPressed: () => context.push(Routes.booking(b.id)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        RoundedPhoto(size: 64, url: photo.url, asset: photo.asset),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text('${categoryName(b.category?.name, b.category?.slug)}, ${trimNum(b.estimatedHectares ?? 0)} ${t.common.ha}',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: k.foreground)),
              ),
              if (b.distanceKm != null)
                Text(j.distance(km: trimNum(b.distanceKm!)), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: k.muted)),
            ]),
            const SizedBox(height: 3),
            Text(
              [?b.farm?.region, fmtShortRange(b.windowStart, b.windowEnd)].join(' · '),
              style: TextStyle(fontSize: 12, color: k.muted),
            ),
            if (tag != null) Padding(padding: const EdgeInsets.only(top: 6), child: tag),
            if (withOffer && mine == null && (b.matchingEquipment ?? const <MatchingTractor>[]).any((e) => e.free))
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: AppButton(j.sendOffer, small: true, icon: Ionicons.paperPlaneOutline, onPressed: () => showOfferSheet(context, b, catalog)),
              ),
          ]),
        ),
      ]),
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
    final k = context.t.kiss;
    final c = context.c;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onPressed: () => context.push(Routes.equipment),
      child: Row(children: [
        Icon(Icons.agriculture, color: c.primary, size: 26),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(k.missedWorks(works: works.map((w) => categoryName(w.name, w.slug)).join(', ')),
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: c.foreground)),
            const SizedBox(height: 2),
            Text(k.addWork, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: c.primary)),
          ]),
        ),
        Icon(Ionicons.chevronForward, size: 18, color: c.muted),
      ]),
    );
  }
}

/// Send (or change) an offer: a free tractor, a price, days inside the window.
Future<void> showOfferSheet(BuildContext context, Booking job, TractorCatalog? catalog, {JobOffer? existing}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: _OfferSheet(job: job, catalog: catalog, existing: existing),
      ),
    );

class _OfferSheet extends ConsumerStatefulWidget {
  const _OfferSheet({required this.job, required this.catalog, this.existing});
  final Booking job;
  final TractorCatalog? catalog;
  final JobOffer? existing;
  @override
  ConsumerState<_OfferSheet> createState() => _OfferSheetState();
}

class _OfferSheetState extends ConsumerState<_OfferSheet> {
  late final List<MatchingTractor> _tractors = widget.job.matchingEquipment ?? const [];
  late int? _tractor = widget.existing?.equipment?.id ?? _tractors.where((e) => e.free).firstOrNull?.id;
  late final _price = TextEditingController(text: _initialPrice());
  // Prefilled (KISS): the server's first run of free days for the tractor, so
  // most owners just press send.
  late DateTimeRange? _days = widget.existing != null
      ? DateTimeRange(start: DateTime.parse(widget.existing!.startDate), end: DateTime.parse(widget.existing!.endDate))
      : _suggested(_tractor);

  DateTimeRange? _suggested(int? tractorId) {
    final e = _tractors.where((e) => e.id == tractorId).firstOrNull;
    final a = DateTime.tryParse(e?.suggestedStart ?? ''), b = DateTime.tryParse(e?.suggestedEnd ?? '');
    return a == null || b == null ? null : DateTimeRange(start: a, end: b);
  }
  // An owner who drives their own tractor offers that way by default.
  late bool _self = widget.existing?.selfOperated ?? _drivesSelf();

  bool _drivesSelf() {
    final u = ref.read(authProvider).user;
    return u?.isOperator == true && u?.operatorStatus == 'approved' && (u?.ownerProfile?.drivesSelf ?? false);
  }
  final _note = TextEditingController();
  bool _saving = false;
  String? _error;

  String _initialPrice() {
    if (widget.existing != null) return trimNum(widget.existing!.pricePerHa);
    final rate = _tractors.where((e) => e.id == _tractor).firstOrNull?.rate ?? _tractors.map((e) => e.rate).whereType<double>().firstOrNull;
    final ref = widget.catalog?.services.where((s) => s.categoryId == widget.job.category?.id).firstOrNull?.referencePricePerHa ??
        widget.job.referencePricePerHa;
    final v = rate ?? ref;
    return v == null ? '' : trimNum(v);
  }

  @override
  void dispose() {
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDays() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final ws = DateTime.parse(widget.job.windowStart!);
    final first = ws.isBefore(today) ? today : ws;
    final r = await showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: DateTime.parse(widget.job.windowEnd!),
      initialDateRange: _days,
      helpText: context.t.tractorJob.offerDates,
    );
    if (r != null) setState(() => _days = r);
  }

  Future<void> _save() async {
    final j = context.t.tractorJob;
    if (_tractor == null || _days == null || _price.text.trim().isEmpty) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final body = {
      'equipment_id': _tractor,
      'price_per_ha': double.tryParse(_price.text.trim().replaceAll(',', '.')),
      'start_date': isoDate(_days!.start),
      'end_date': isoDate(_days!.end),
      'self_operated': _self,
      'note': _note.text.trim().isEmpty ? null : _note.text.trim(),
    };
    try {
      if (widget.existing != null) {
        await TractorApi.updateOffer(widget.existing!.id, body);
      } else {
        await TractorApi.sendOffer(widget.job.id, body);
      }
      _refreshJob(widget.job.id);
      if (!mounted) return;
      Navigator.of(context).pop();
      showToast(context, j.offerSent);
    } catch (e) {
      if (mounted) setState(() => _error = _err(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final j = context.t.tractorJob;
    final user = ref.watch(authProvider).user;
    final canDrive = user?.isOperator == true && user?.operatorStatus == 'approved';
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(widget.existing == null ? j.sendOffer : j.editOffer, style: context.tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: AppSpacing.sm),
        MutedText('${categoryName(widget.job.category?.name, widget.job.category?.slug)} · ${trimNum(widget.job.estimatedHectares ?? 0)} ${context.t.common.ha}'),
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(j.offerTractor),
        if (_tractors.where((e) => e.free).isEmpty) MutedText(j.noFreeTractor),
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
          for (final e in _tractors)
            Pill(e.free ? e.name : '${e.name} · ${j.tractorBusy}', active: _tractor == e.id, onPressed: e.free ? () => setState(() {
              _tractor = e.id;
              if (widget.existing == null) {
                _days = _suggested(e.id) ?? _days;
                if (e.rate != null) _price.text = trimNum(e.rate!);
              }
            }) : null),
        ]),
        // The days this tractor is already taken, to pick around.
        if ((_tractors.where((e) => e.id == _tractor).firstOrNull?.busy ?? const <BusyRange>[]).isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            j.busyDays(dates: _tractors.firstWhere((e) => e.id == _tractor).busy!.map((r) => dateRange(r.start, r.end)).join(', ')),
            style: TextStyle(color: context.c.amber, fontSize: AppFont.sm),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        AppField(label: j.offerPrice, controller: _price, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          _days == null ? j.offerDates : dateRange(isoDate(_days!.start), isoDate(_days!.end)),
          icon: Ionicons.calendarOutline,
          variant: ButtonVariant.outline,
          full: true,
          onPressed: _pickDays,
        ),
        if (canDrive)
          SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: Text(j.selfOperated), value: _self, onChanged: (v) => setState(() => _self = v)),
        const SizedBox(height: AppSpacing.sm),
        AppField(label: j.offerNote, controller: _note, minLines: 1, maxLines: 4),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(_error!, style: TextStyle(color: context.c.danger, fontSize: AppFont.sm)),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppButton(widget.existing == null ? j.sendOffer : j.editOffer,
            icon: Ionicons.paperPlane, full: true, loading: _saving,
            onPressed: _saving || _tractor == null || _days == null ? null : _save),
      ]),
    );
  }
}
