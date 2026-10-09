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
import 'operator_hire.dart';
import 'tractor_job_actions.dart';
import 'tractor_order_screen.dart';

void _refreshJob(int id) {
  queryClient.invalidate(Qk.booking(id));
  queryClient.invalidate(['tractor-offers', id]);
  queryClient.invalidate(const ['bookings']);
  queryClient.invalidate(const ['tractor-nearby']);
}

String _err(BuildContext context, Object e) => e is ApiError ? (e.errors?.values.first.first ?? e.message) : context.t.common.error;

StatusTone _stageTone(String? s) => switch (s) {
      'open' || 'needs_operator' || 'awaiting_funding' => StatusTone.amber,
      'ready' || 'in_progress' || 'awaiting_confirmation' => StatusTone.blue,
      'completed' => StatusTone.green,
      _ => StatusTone.gray,
    };

// ---------------------------------------------------------------- One job

class TractorJobScreen extends ConsumerWidget {
  const TractorJobScreen({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final j = t.tractorJob;
    final b = booking;
    final me = ref.watch(authProvider).user?.id;
    final stage = b.stage;
    final isCustomer = b.myRole == 'customer';

    return Scaffold(
      appBar: AppBar(title: Text(b.reference)),
      body: RefreshIndicator(
        onRefresh: () async => _refreshJob(b.id),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
          children: [
            Row(children: [
              Expanded(
                child: Text(categoryName(b.category?.name, b.category?.slug),
                    style: context.tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              ),
              AppBadge(j.stage[stage ?? ''] ?? (stage ?? ''), tone: _stageTone(stage)),
            ]),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(children: [
                InfoRow(icon: Ionicons.resize, label: j.area, value: '${trimNum(b.estimatedHectares ?? 0)} ${context.t.common.ha}'),
                InfoRow(icon: Ionicons.calendarOutline, label: j.window, value: dateRange(b.windowStart, b.windowEnd)),
                if (b.priceMinPerHa != null || b.priceMaxPerHa != null)
                  InfoRow(
                    icon: Ionicons.cashOutline,
                    label: j.priceRange,
                    value: '${trimNum(b.priceMinPerHa ?? 0)}–${trimNum(b.priceMaxPerHa ?? 0)} ₼/${context.t.common.ha}',
                  ),
                if (b.farm != null) InfoRow(icon: Ionicons.mapOutline, label: j.farm, value: b.farm!.name),
                if (!isCustomer && b.customer != null) InfoRow(icon: Ionicons.personOutline, label: j.farmer, value: b.customer!.name),
              ]),
            ),
            if ((b.notes ?? '').isNotEmpty) ...[const SizedBox(height: AppSpacing.sm), MutedText(b.notes!)],
            const SizedBox(height: AppSpacing.lg),
            if (stage == 'open' && isCustomer) _Offers(job: b)
            else if (stage == 'open') _MyOfferOnJob(job: b)
            else ...[
              _Agreed(job: b),
              const SizedBox(height: AppSpacing.md),
              OperatorSection(job: b),
              const SizedBox(height: AppSpacing.md),
              _Dates(job: b, me: me),
            ],
            const SizedBox(height: AppSpacing.md),
            TractorJobActions(job: b, me: me),
            // The job's own chat: the farmer, the owner and the operator.
            if (b.conversationId != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton(t.booking.message, icon: Ionicons.chatbubbleOutline, variant: ButtonVariant.outline, full: true,
                  onPressed: () => context.push(Routes.conversation(b.conversationId!))),
            ],
          ],
        ),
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
    return AppCard(
      child: Column(children: [
        if (b.provider != null) InfoRow(icon: Ionicons.businessOutline, label: j.owner, value: b.provider!.name),
        if (tr != null)
          InfoRow(
            icon: Ionicons.construct,
            label: j.tractor,
            value: tractorLabel(tr.name, tr.make, tr.model, tr.horsepower),
          ),
        InfoRow(icon: Ionicons.calendar, label: j.workDays, value: dateRange(b.startDate, b.endDate)),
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

/// The farmer's view of an open job: every offer, sortable, one to accept.
class _Offers extends StatefulWidget {
  const _Offers({required this.job});
  final Booking job;
  @override
  State<_Offers> createState() => _OffersState();
}

class _OffersState extends State<_Offers> {
  String _sort = 'price';
  int? _accepting;

  Future<void> _accept(JobOffer o) async {
    final j = context.t.tractorJob;
    final ok = await showConfirm(context, title: j.acceptTitle, message: j.acceptBody, confirmLabel: j.accept);
    if (!ok || !mounted) return;
    setState(() => _accepting = o.id);
    try {
      await TractorApi.acceptOffer(o.id);
      _refreshJob(widget.job.id);
    } catch (e) {
      if (mounted) showToast(context, _err(context, e));
    } finally {
      if (mounted) setState(() => _accepting = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final j = context.t.tractorJob;
    return QueryBuilder<List<JobOffer>>(
      queryKey: ['tractor-offers', widget.job.id],
      fetch: () => TractorApi.offers(widget.job.id),
      refetchInterval: const Duration(seconds: 30),
      builder: (context, q) {
        final all = (q.data ?? const <JobOffer>[]).where((o) => o.status == 'pending').toList();
        all.sort((a, b) => switch (_sort) {
              'date' => a.startDate.compareTo(b.startDate),
              'rating' => (b.provider?.ratingAvg ?? 0).compareTo(a.provider?.ratingAvg ?? 0),
              _ => a.pricePerHa.compareTo(b.pricePerHa),
            });
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionHeader(j.offers),
          if (all.isEmpty)
            q.loading ? const SizedBox(height: 120, child: LoadingView()) : AppCard(child: MutedText(j.noOffers))
          else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final (k, label) in [('price', j.sortPrice), ('date', j.sortDate), ('rating', j.sortRating)])
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: Pill(label, small: true, active: _sort == k, onPressed: () => setState(() => _sort = k)),
                  ),
              ]),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final o in all)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      Avatar(name: o.provider?.name, uri: o.provider?.avatarUrl, size: 36),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(o.provider?.name ?? '–', style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
                          if ((o.provider?.ratingCount ?? 0) > 0) Stars(value: o.provider!.ratingAvg, count: o.provider!.ratingCount, size: 12),
                        ]),
                      ),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(j.perHa(price: trimNum(o.pricePerHa)),
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: AppFont.md, color: context.c.primary)),
                        if (o.totalPrice != null) MutedText('${j.total}: ${fmtMoney(o.totalPrice)}'),
                      ]),
                    ]),
                    const SizedBox(height: AppSpacing.sm),
                    MutedText([
                      if (o.equipment != null) tractorLabel(o.equipment!.name, o.equipment!.make, o.equipment!.model, o.equipment!.horsepower),
                      dateRange(o.startDate, o.endDate),
                    ].where((s) => s.trim().isNotEmpty).join(' · ')),
                    if ((o.note ?? '').isNotEmpty) MutedText(o.note!),
                    const SizedBox(height: AppSpacing.sm),
                    Row(children: [
                      if (o.outsideRange) AppBadge(j.outsideRange, tone: StatusTone.amber),
                      const Spacer(),
                      AppButton(j.accept, small: true, icon: Ionicons.checkmark, loading: _accepting == o.id,
                          onPressed: _accepting != null ? null : () => _accept(o)),
                    ]),
                  ]),
                ),
              ),
          ],
        ]);
      },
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
    final user = ref.watch(authProvider).user;
    final approved = user?.isTractorOwner == true && user?.ownerStatus == 'approved';
    return Scaffold(
      appBar: AppBar(title: Text(j.nearbyTitle)),
      body: !approved
          ? EmptyState(icon: Ionicons.timeOutline, title: j.notApprovedOwner,
              action: AppButton(t.accountTypes.complete, variant: ButtonVariant.outline, onPressed: () => context.push(Routes.ownerSetup)))
          : QueryBuilder<TractorCatalog>(
              queryKey: const ['tractor-catalog'],
              fetch: TractorApi.catalog,
              builder: (context, cat) => Column(children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                  child: Row(children: [
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: Pill(j.allServices, active: _work == null, onPressed: () => setState(() => _work = null)),
                    ),
                    for (final s in cat.data?.services ?? const <TractorService>[])
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: Pill(categoryName(s.name, s.slug), active: _work == s.categoryId, onPressed: () => setState(() => _work = s.categoryId)),
                      ),
                  ]),
                ),
                Expanded(
                  child: QueryBuilder<List<Booking>>(
                    queryKey: ['tractor-nearby', _work],
                    fetch: () => TractorApi.nearby(categoryId: _work),
                    refetchInterval: const Duration(seconds: 60),
                    builder: (context, q) {
                      if (q.loading && q.data == null) return const LoadingView();
                      final jobs = q.data ?? const <Booking>[];
                      return RefreshIndicator(
                        onRefresh: q.refetch,
                        child: jobs.isEmpty
                            ? ListView(children: [SizedBox(height: 320, child: EmptyState(icon: Ionicons.leafOutline, title: j.nearbyEmpty))])
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
                                itemCount: jobs.length,
                                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                                itemBuilder: (_, i) => _NearbyCard(job: jobs[i], catalog: cat.data),
                              ),
                      );
                    },
                  ),
                ),
              ]),
            ),
    );
  }
}

class _NearbyCard extends StatelessWidget {
  const _NearbyCard({required this.job, required this.catalog});
  final Booking job;
  final TractorCatalog? catalog;
  @override
  Widget build(BuildContext context) {
    final j = context.t.tractorJob;
    final b = job;
    final tractors = b.matchingEquipment ?? const <MatchingTractor>[];
    final rate = tractors.map((e) => e.rate).whereType<double>().firstOrNull;
    final mine = b.myOffer?.status == 'pending' ? b.myOffer : null;
    return AppCard(
      onPressed: () => context.push(Routes.booking(b.id)),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Text(categoryName(b.category?.name, b.category?.slug),
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: AppFont.md, color: context.c.foreground)),
          ),
          MutedText(j.distance(km: trimNum(b.distanceKm ?? 0))),
        ]),
        const SizedBox(height: 2),
        MutedText('${trimNum(b.estimatedHectares ?? 0)} ${context.t.common.ha} · ${dateRange(b.windowStart, b.windowEnd)}'),
        if (b.priceMinPerHa != null || b.priceMaxPerHa != null)
          MutedText(j.farmerRange(min: trimNum(b.priceMinPerHa ?? 0), max: trimNum(b.priceMaxPerHa ?? 0))),
        if (rate != null) MutedText(j.myRate(price: trimNum(rate))),
        const SizedBox(height: AppSpacing.sm),
        Row(children: [
          if ((b.offersCount ?? 0) > 0) MutedText(j.offersSoFar(n: b.offersCount!)),
          const Spacer(),
          if (mine != null)
            AppBadge(j.myOffer(price: trimNum(mine.pricePerHa)), tone: StatusTone.green)
          else
            AppButton(j.sendOffer, small: true, icon: Ionicons.paperPlaneOutline, onPressed: () => showOfferSheet(context, b, catalog)),
        ]),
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
  late DateTimeRange? _days = widget.existing == null
      ? null
      : DateTimeRange(start: DateTime.parse(widget.existing!.startDate), end: DateTime.parse(widget.existing!.endDate));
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
    final rate = _tractors.map((e) => e.rate).whereType<double>().firstOrNull;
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
            Pill(e.free ? e.name : '${e.name} · ${j.tractorBusy}', active: _tractor == e.id, onPressed: e.free ? () => setState(() => _tractor = e.id) : null),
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
