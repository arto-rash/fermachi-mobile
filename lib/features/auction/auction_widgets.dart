// Auction building blocks — ports of AuctionCard.tsx, Countdown.tsx and
// ConditionReport.tsx.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/theme/tokens.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/ui.dart';

const _statusTone = {
  'draft': StatusTone.gray,
  'scheduled': StatusTone.blue,
  'live': StatusTone.green,
  'sold': StatusTone.green,
  'reserve_not_met': StatusTone.amber,
  'unsold': StatusTone.gray,
  'cancelled': StatusTone.red,
  'unpaid': StatusTone.red,
};

String _statusKey(String s) => switch (s) {
      'draft' => 'auction.statusDraft',
      'scheduled' => 'auction.statusScheduled',
      'live' => 'auction.statusLive',
      'sold' => 'auction.statusSold',
      'reserve_not_met' => 'auction.statusReserveNotMet',
      'unsold' => 'auction.statusUnsold',
      'cancelled' => 'auction.statusCancelled',
      _ => 'auction.statusUnpaid',
    };

class AuctionStatusBadge extends StatelessWidget {
  const AuctionStatusBadge({super.key, required this.status});
  final String status;
  @override
  Widget build(BuildContext context) => AppBadge(context.t.tr(_statusKey(status)), tone: _statusTone[status] ?? StatusTone.gray);
}

class LotGradeBadge extends StatelessWidget {
  const LotGradeBadge({super.key, this.grade});
  final String? grade;
  @override
  Widget build(BuildContext context) {
    final g = grade;
    if (g == null || g.isEmpty) return const SizedBox.shrink();
    final t = context.t;
    final (label, tone) = switch (g) {
      'parts' => (t.auction.gradeParts, StatusTone.amber),
      'scrap' => (t.auction.gradeScrap, StatusTone.gray),
      _ => (t.auction.gradeReparable, StatusTone.green),
    };
    return AppBadge(label, tone: tone);
  }
}

/// Time left until [to], corrected by the API's clock ([serverNow] from the
/// same payload), so a phone with a wrong clock still shows the truth. Under
/// ten minutes it turns red.
class Countdown extends StatefulWidget {
  const Countdown({super.key, required this.to, this.serverNow, this.compact = false, this.style, this.onZero});
  final String? to;
  final String? serverNow;
  final bool compact;
  final TextStyle? style;
  final VoidCallback? onZero;
  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  Timer? _timer;
  Duration _offset = Duration.zero;
  bool _firedZero = false;

  @override
  void initState() {
    super.initState();
    _sync();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant Countdown old) {
    super.didUpdateWidget(old);
    if (old.serverNow != widget.serverNow) _sync();
  }

  void _sync() {
    final s = DateTime.tryParse(widget.serverNow ?? '');
    _offset = s == null ? Duration.zero : s.difference(DateTime.now());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final to = DateTime.tryParse(widget.to ?? '');
    if (to == null) return const SizedBox.shrink();
    final t = context.t;
    final now = DateTime.now().add(_offset);
    final seconds = to.difference(now).inSeconds.clamp(0, 1 << 31);
    final zero = seconds == 0;
    if (zero && !_firedZero) {
      _firedZero = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onZero?.call());
    }
    final d = seconds ~/ 86400, h = (seconds % 86400) ~/ 3600, m = (seconds % 3600) ~/ 60, s = seconds % 60;
    String p(int n) => n.toString().padLeft(2, '0');
    final String text;
    if (zero) {
      text = t.auction.ended;
    } else if (widget.compact) {
      text = d > 0
          ? '$d${t.auction.dayShort} $h${t.auction.hourShort}'
          : h > 0
              ? '$h${t.auction.hourShort} $m${t.auction.minuteShort}'
              : '$m:${p(s)}';
    } else {
      text = d > 0 ? '$d${t.auction.dayShort} ${p(h)}:${p(m)}:${p(s)}' : '${p(h)}:${p(m)}:${p(s)}';
    }
    final urgent = !zero && seconds < 600;
    return Text(text,
        style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()])
            .merge(widget.style)
            .merge(urgent ? const TextStyle(color: AppColors.danger) : null));
  }
}

/// Grid cell height for an [AuctionCard] of [width]: the 4:3 photo plus the
/// fixed text block below it.
double auctionCardExtent(double width, [TextScaler scaler = TextScaler.noScaling]) => width * 3 / 4 + scaler.scale(146);

/// A lot in the auction grid: photo, the price that matters, time left.
class AuctionCard extends StatelessWidget {
  const AuctionCard({super.key, required this.auction, required this.onPressed});
  final Auction auction;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final a = auction;
    final l = a.listing;
    final live = a.status == 'live';
    final price = a.currentPrice ?? a.startingPrice;
    final cat = categoryName(l?.category?.name, l?.category?.slug);
    const metaStyle = TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w700, color: AppColors.muted);
    Widget? right;
    if (a.canBuyNow) {
      right = Text('${t.auction.buyNow} ${fmtMoney(a.buyNowPrice, a.currency)}',
          maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.accent));
    } else if (live) {
      right = Countdown(to: a.endsAt, serverNow: a.serverTime, compact: true, style: metaStyle);
    } else if (a.status == 'scheduled') {
      right = Countdown(to: a.startsAt, serverNow: a.serverTime, compact: true, style: metaStyle);
    }
    return Bouncy(
      onPressed: onPressed,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.card,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadow.card,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Stack(children: [
            ListingPhoto(type: l?.type ?? 'goods', photoUrl: l?.photoUrl, aspectRatio: 4 / 3),
            Positioned(
              top: 8,
              left: 8,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AuctionStatusBadge(status: a.status),
                if (live && a.isExtended) ...[const SizedBox(height: 4), AppBadge(t.auction.extended, tone: StatusTone.amber)],
              ]),
            ),
            if (live && (a.amLeading ?? false)) Positioned(top: 8, right: 8, child: AppBadge(t.auction.youLead, tone: StatusTone.green)),
            // Bottom-left: on a half-width card the grade label collides with the
            // status badge when both sit on top.
            if (l?.lotGrade != null) Positioned(bottom: 8, left: 8, child: LotGradeBadge(grade: l!.lotGrade)),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(14),
                child: Text(azUpper(cat.isNotEmpty ? cat : t.auction.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: AppColors.primary)),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 34,
                child: Text(l?.title ?? '${t.auction.lot} #${a.id}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: AppColors.foreground, height: 1.3)),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(15),
                child: Text(
                  '${a.lotNumber != null ? '${t.auction.lotNumber(n: a.lotNumber!)} · ' : ''}${a.bidCount > 0 ? t.auction.bids(n: a.bidCount) : t.auction.noBidsYet}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: AppFont.xs, color: AppColors.mutedSoft),
                ),
              ),
              const SizedBox(height: 4),
              Text(a.currentPrice != null ? t.auction.currentBid : t.auction.startingPrice,
                  style: const TextStyle(fontSize: 10, color: AppColors.mutedSoft)),
              const SizedBox(height: 2),
              Row(children: [
                Text(fmtMoney(price, a.currency), style: const TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w800, color: AppColors.primary)),
                const SizedBox(width: 6),
                if (right != null) Expanded(child: Align(alignment: Alignment.centerRight, child: right)),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Attribute keys the report presents itself; the rest show as plain specs.
const kReportedKeys = ['make', 'model', 'year', 'hours', 'serial_number', 'maintenance_history', 'condition'];

/// What a buyer who can't come and look is buying: identity, hours, history
/// and how each component rated at inspection.
class ConditionReport extends StatelessWidget {
  const ConditionReport({super.key, required this.attributes});
  final Map<String, dynamic> attributes;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final condition = attributes['condition'] is Map ? Map<String, dynamic>.from(attributes['condition'] as Map) : <String, dynamic>{};
    final maintenance = attributes['maintenance_history'] is String ? attributes['maintenance_history'] as String : null;
    final machine = <(String, String)>[];
    void push(String key, String label) {
      final v = attributes[key];
      if (v != null && '$v'.isNotEmpty) machine.add((label, '$v'));
    }

    push('make', t.auction.make);
    push('model', t.auction.model);
    push('year', t.auction.year);
    push('hours', t.auction.hours);
    push('serial_number', t.auction.serialNumber);
    if (machine.isEmpty && condition.isEmpty && maintenance == null) return const SizedBox.shrink();

    String componentLabel(String k) => switch (k) {
          'engine' => t.auction.componentEngine,
          'transmission' => t.auction.componentTransmission,
          'hydraulics' => t.auction.componentHydraulics,
          'undercarriage' => t.auction.componentUndercarriage,
          'cab_electrics' => t.auction.componentCabElectrics,
          'tyres' => t.auction.componentTyres,
          _ => titleCase(k),
        };
    (String, StatusTone) rating(String r) => switch (r) {
          'works' => (t.auction.ratingWorks, StatusTone.green),
          'repair' => (t.auction.ratingRepair, StatusTone.amber),
          'broken' => (t.auction.ratingBroken, StatusTone.red),
          _ => (t.auction.ratingUnknown, StatusTone.gray),
        };
    const h = TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: AppColors.foreground);

    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SectionHeader(t.auction.machine),
        if (condition.isNotEmpty) MutedText(t.auction.conditionHint),
        for (final m in machine) InfoRow(icon: Ionicons.informationCircleOutline, label: m.$1, value: m.$2),
        if (condition.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(t.auction.condition, style: h),
          for (final e in condition.entries)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Row(children: [
                Expanded(child: Text(componentLabel(e.key), style: const TextStyle(fontSize: AppFont.sm, color: AppColors.foreground))),
                AppBadge(rating('${e.value}').$1, tone: rating('${e.value}').$2),
              ]),
            ),
        ],
        if (maintenance != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(t.auction.maintenance, style: h),
          const SizedBox(height: 4),
          BodyText(maintenance, style: const TextStyle(color: AppColors.muted)),
        ],
      ]),
    );
  }
}
