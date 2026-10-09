// Texnika sahibi → "Planlama" (FLOWS.md "Traktor işi" → Planning): the year's
// demand near my tractors by work and month, what a hectare earns at my fuel
// price, a "win X% of open demand" forecast, and how full each tractor is.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/routes.dart';
import '../../core/auth.dart';
import '../../core/format.dart';
import '../../core/format_tables.g.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/storage.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/chips.dart';
import '../../widgets/ui.dart';
import 'tractor_order_screen.dart';

const _fuelKey = 'planning.fuel';
const _shareKey = 'planning.share';

/// What a hectare nets at this fuel price.
({double fuel, double net}) _netAt(PlanningService s, double fuelPrice) {
  final fuel = (s.fuelLPerHa * fuelPrice * 100).roundToDouble() / 100;
  return (fuel: fuel, net: ((s.pricePerHa - fuel - s.operatorPerHa - s.commissionPerHa) * 100).roundToDouble() / 100);
}

class PlanningScreen extends ConsumerStatefulWidget {
  const PlanningScreen({super.key});
  @override
  ConsumerState<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends ConsumerState<PlanningScreen> {
  final _now = DateTime.now().year;
  late int _year = _now;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final p = t.planning;
    final user = ref.watch(authProvider).user;
    final approved = user?.isTractorOwner == true && user?.ownerStatus == 'approved';
    return Scaffold(
      appBar: AppBar(title: Text(p.title)),
      body: !approved
          ? EmptyState(icon: Ionicons.timeOutline, title: p.notApproved,
              action: AppButton(t.accountTypes.complete, variant: ButtonVariant.outline, onPressed: () => context.push(Routes.ownerSetup)))
          : QueryBuilder<OwnerPlanning>(
              queryKey: ['tractor-planning', _year],
              fetch: () => TractorApi.planning(_year),
              builder: (context, q) {
                final plan = q.data;
                if (plan == null) return q.loading ? const LoadingView() : ErrorView(message: q.errorMessage, onRetry: q.refetch);
                if (plan.tractors.isEmpty) {
                  return EmptyState(icon: Icons.agriculture, title: p.noTractors,
                      action: AppButton(t.equipment.myEquipment, variant: ButtonVariant.outline, onPressed: () => context.push(Routes.equipment)));
                }
                return RefreshIndicator(
                  onRefresh: q.refetch,
                  child: _PlanningBody(
                    plan: plan,
                    years: [_now, _now + 1],
                    onYear: (y) => setState(() => _year = y),
                  ),
                );
              },
            ),
    );
  }
}

class _PlanningBody extends StatefulWidget {
  const _PlanningBody({required this.plan, required this.years, required this.onYear});
  final OwnerPlanning plan;
  final List<int> years;
  final ValueChanged<int> onYear;
  @override
  State<_PlanningBody> createState() => _PlanningBodyState();
}

class _PlanningBodyState extends State<_PlanningBody> {
  late final _fuel = TextEditingController(text: Prefs.get(_fuelKey) ?? trimNum(widget.plan.fuelPricePerL));
  late double _share = (double.tryParse(Prefs.get(_shareKey) ?? '') ?? 20).clamp(0, 100);
  late int? _work = widget.plan.services.firstOrNull?.categoryId;

  @override
  void dispose() {
    _fuel.dispose();
    super.dispose();
  }

  double get _fuelPrice => double.tryParse(_fuel.text.trim().replaceAll(',', '.')) ?? 0;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final p = t.planning;
    final plan = widget.plan;
    final months = kMonthsShort[Fmt.locale]!;
    final service = plan.services.where((s) => s.categoryId == _work).firstOrNull ?? plan.services.firstOrNull;

    // My committed ha plus my share of open demand, per month, over every work.
    final ha = List<double>.filled(12, 0);
    final net = List<double>.filled(12, 0);
    for (final s in plan.services) {
      final n = _netAt(s, _fuelPrice).net;
      for (var m = 0; m < 12; m++) {
        final h = s.demand.mine[m] + s.demand.open[m] * _share / 100;
        ha[m] += h;
        net[m] += h * n;
      }
    }
    final totalHa = ha.fold<double>(0, (a, b) => a + b);
    final totalNet = net.fold<double>(0, (a, b) => a + b);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
      children: [
        SegmentedPills<int>(
          options: [for (final y in widget.years) (value: y, label: '$y', icon: null)],
          value: plan.year,
          onChanged: widget.onYear,
        ),
        const SizedBox(height: AppSpacing.md),

        // What a hectare earns, per work.
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: Text(p.perHa, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground))),
              SizedBox(
                width: 140,
                child: AppField(
                  label: p.fuelPrice,
                  controller: _fuel,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (v) {
                    setState(() {});
                    if (double.tryParse(v.trim().replaceAll(',', '.')) != null) unawaited(Prefs.set(_fuelKey, v.trim()));
                  },
                ),
              ),
            ]),
            const SizedBox(height: AppSpacing.sm),
            for (final s in plan.services) _EconomicsRow(service: s, fuelPrice: _fuelPrice),
          ]),
        ),
        const SizedBox(height: AppSpacing.md),

        // Demand near my tractors, by month.
        if (service != null)
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(p.demand, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
              const SizedBox(height: AppSpacing.sm),
              if (plan.services.length > 1) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final s in plan.services)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: Pill(categoryName(s.name, s.slug), small: true, active: s.categoryId == service.categoryId,
                            onPressed: () => setState(() => _work = s.categoryId)),
                      ),
                  ]),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              _DemandChart(demand: service.demand, months: months),
              const SizedBox(height: AppSpacing.sm),
              Wrap(spacing: AppSpacing.md, runSpacing: 4, children: [
                _Legend(color: context.c.primary, label: p.mine),
                _Legend(color: context.c.mutedSoft, label: p.others),
                _Legend(color: context.c.amber, label: p.open),
                _Legend(color: context.c.foreground, label: p.lastYear, line: true),
              ]),
            ]),
          ),
        const SizedBox(height: AppSpacing.md),

        // If I win X% of what's open.
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(p.forecast, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
            const SizedBox(height: AppSpacing.xs),
            MutedText(p.share(pct: '${_share.round()}')),
            Slider.adaptive(
              value: _share,
              max: 100,
              divisions: 20,
              label: '${_share.round()}%',
              onChanged: (v) {
                setState(() => _share = v);
                unawaited(Prefs.set(_shareKey, '${v.round()}'));
              },
            ),
            Row(children: [
              Expanded(child: _Figure(label: p.forecastHa, value: '${trimNum(totalHa.roundToDouble())} ${t.common.ha}')),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _Figure(label: p.forecastNet, value: fmtMoney(totalNet.roundToDouble()), primary: true)),
            ]),
            const SizedBox(height: AppSpacing.md),
            _Bars(values: net, months: months, color: context.c.primary),
          ]),
        ),
        const SizedBox(height: AppSpacing.md),

        // How full each tractor is.
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(p.capacity, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
            for (final tr in plan.tractors) ...[
              const SizedBox(height: AppSpacing.md),
              Row(children: [
                Expanded(child: Text(tractorLabel(tr.name, tr.make, tr.model, tr.horsepower), style: TextStyle(fontWeight: FontWeight.w600, color: context.c.foreground))),
                MutedText('${p.perMonth(ha: trimNum(tr.capacityPerMonth))}${tr.haPerDayEstimated ? ' (${p.estimated})' : ''}'),
              ]),
              const SizedBox(height: AppSpacing.xs),
              Row(children: [
                for (var m = 0; m < 12; m++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1.5),
                      child: Column(children: [
                        Container(
                          height: 36,
                          decoration: BoxDecoration(color: context.c.borderSoft, borderRadius: BorderRadius.circular(5)),
                          alignment: Alignment.bottomCenter,
                          clipBehavior: Clip.antiAlias,
                          child: FractionallySizedBox(
                            heightFactor: tr.capacityPerMonth > 0 ? (tr.booked[m] / tr.capacityPerMonth).clamp(0, 1).toDouble() : 0,
                            widthFactor: 1,
                            child: ColoredBox(color: context.c.primary),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(months[m], style: TextStyle(fontSize: 9, color: context.c.muted), maxLines: 1, overflow: TextOverflow.clip),
                      ]),
                    ),
                  ),
              ]),
            ],
          ]),
        ),
      ],
    );
  }
}

class _EconomicsRow extends StatelessWidget {
  const _EconomicsRow({required this.service, required this.fuelPrice});
  final PlanningService service;
  final double fuelPrice;
  @override
  Widget build(BuildContext context) {
    final p = context.t.planning;
    final s = service;
    final e = _netAt(s, fuelPrice);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text(categoryName(s.name, s.slug), style: TextStyle(fontWeight: FontWeight.w600, color: context.c.foreground))),
          Text('${trimNum(e.net)} ₼', style: TextStyle(fontWeight: FontWeight.w800, color: e.net < 0 ? context.c.danger : context.c.primary)),
        ]),
        MutedText(
          '${p.price} ${trimNum(s.pricePerHa)} · ${p.fuel} −${trimNum(e.fuel)} · ${p.operator} −${trimNum(s.operatorPerHa)} · ${p.commission} −${trimNum(s.commissionPerHa)}',
        ),
        if (s.myPricePerHa == null) MutedText(p.usingReference, style: const TextStyle(fontSize: AppFont.xs)),
      ]),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.primary = false});
  final String label, value;
  final bool primary;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(color: primary ? context.c.primarySoft : context.c.borderSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          MutedText(label, maxLines: 1),
          Text(value, style: TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: primary ? context.c.primary : context.c.foreground)),
        ]),
      );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label, this.line = false});
  final Color color;
  final String label;
  final bool line;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: line ? 12 : 10, height: line ? 2 : 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: AppFont.xs, color: context.c.muted)),
      ]);
}

/// Stacked monthly bars (mine, won by others, open) with last year as a tick.
class _DemandChart extends StatelessWidget {
  const _DemandChart({required this.demand, required this.months});
  final PlanningDemand demand;
  final List<String> months;
  @override
  Widget build(BuildContext context) {
    final d = demand;
    final total = [for (var m = 0; m < 12; m++) d.mine[m] + d.wonByOthers[m] + d.open[m]];
    final max = [...total, ...d.lastYear, 1.0].reduce((a, b) => a > b ? a : b);
    if (total.every((v) => v == 0) && d.lastYear.every((v) => v == 0)) {
      return Padding(padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg), child: Center(child: MutedText(context.t.planning.noDemand)));
    }
    const h = 140.0;
    return SizedBox(
      height: h + 30,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (var m = 0; m < 12; m++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1.5),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                if (total[m] > 0) Text(trimNum(total[m].roundToDouble()), style: TextStyle(fontSize: 9, color: context.c.muted)),
                SizedBox(
                  height: h,
                  child: Stack(children: [
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        height: h * total[m] / max,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          child: Column(verticalDirection: VerticalDirection.up, children: [
                            for (final (v, c) in [(d.mine[m], context.c.primary), (d.wonByOthers[m], context.c.mutedSoft), (d.open[m], context.c.amber)])
                              if (v > 0) Expanded(flex: (v * 100).round().clamp(1, 1 << 30), child: ColoredBox(color: c, child: const SizedBox.expand())),
                          ]),
                        ),
                      ),
                    ),
                    if (d.lastYear[m] > 0)
                      Positioned(left: 0, right: 0, bottom: h * d.lastYear[m] / max, child: Container(height: 2, color: context.c.foreground)),
                  ]),
                ),
                const SizedBox(height: 2),
                Text(months[m], style: TextStyle(fontSize: 9, color: context.c.muted), maxLines: 1, overflow: TextOverflow.clip),
              ]),
            ),
          ),
      ]),
    );
  }
}

/// A plain bar per month (the forecast's income).
class _Bars extends StatelessWidget {
  const _Bars({required this.values, required this.months, required this.color});
  final List<double> values;
  final List<String> months;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final max = [...values, 1.0].reduce((a, b) => a > b ? a : b);
    const h = 90.0;
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      for (var m = 0; m < 12; m++)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1.5),
            child: Column(children: [
              SizedBox(
                height: h,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: h * (values[m] < 0 ? 0 : values[m]) / max,
                    decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(months[m], style: TextStyle(fontSize: 9, color: context.c.muted), maxLines: 1, overflow: TextOverflow.clip),
            ]),
          ),
        ),
    ]);
  }
}
