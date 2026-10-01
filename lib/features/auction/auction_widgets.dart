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
            .merge(urgent ? TextStyle(color: context.c.danger) : null));
  }
}

/// Grid cell height for an [AuctionCard] of [width]: the 4:3 photo plus the
/// text block below it (which grows with the system text size).
double auctionCardExtent(double width, [TextScaler scaler = TextScaler.noScaling]) => width * 3 / 4 + scaler.scale(150);

/// A lot in the auction grid, as on the web: the grade on the photo, then the
/// category, the title, the bids, and the price with the time left beside it.
class AuctionCard extends StatelessWidget {
  const AuctionCard({super.key, required this.auction, required this.onPressed});
  final Auction auction;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = context.c;
    final a = auction;
    final l = a.listing;
    final live = a.status == 'live';
    final scheduled = a.status == 'scheduled';
    final price = a.currentPrice ?? a.startingPrice;
    final cat = categoryName(l?.category?.name, l?.category?.slug);
    final small = TextStyle(fontSize: 11, color: c.muted);

    // Right side of the price row: when it ends (or starts), or that it ended.
    final Widget time = live || scheduled
        ? Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              if (live) ...[const _LiveDot(), const SizedBox(width: 4)],
              Text(live ? t.auction.endsIn : t.auction.startsIn, style: small),
            ]),
            Countdown(
              to: live ? a.endsAt : a.startsAt,
              serverNow: a.serverTime,
              compact: true,
              style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w800, color: c.foreground),
            ),
          ])
        : Text(t.auction.ended, style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: c.muted));

    return Bouncy(
      onPressed: onPressed,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.card,
          border: Border.all(color: c.border),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadow.listing,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Stack(children: [
            ListingPhoto(type: l?.type ?? 'goods', categoryPath: l?.categoryPath, photoUrl: l?.photoUrl, aspectRatio: 4 / 3),
            // The grade is what a buyer reads first; the status is in the time.
            if (l?.lotGrade != null) Positioned(top: 8, right: 8, child: LotGradeBadge(grade: l!.lotGrade)),
            Positioned(
              top: 8,
              left: 8,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (live && (a.amLeading ?? false)) AppBadge(t.auction.youLead, tone: StatusTone.green),
                if (live && a.isExtended) ...[const SizedBox(height: 4), AppBadge(t.auction.extended, tone: StatusTone.amber)],
              ]),
            ),
            if (a.canBuyNow)
              Positioned(
                left: 8,
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(AppRadius.pill)),
                  child: Text('${t.auction.buyNow} · ${fmtMoney(a.buyNowPrice, a.currency)}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.onAccent)),
                ),
              ),
          ]),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(azUpper(cat.isNotEmpty ? cat : t.auction.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: c.primary)),
                const SizedBox(height: 3),
                Text(l?.title ?? '${t.auction.lot} #${a.id}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: c.foreground, height: 1.3)),
                const Spacer(),
                Text(a.bidCount > 0 ? t.auction.bids(n: a.bidCount) : t.auction.noBidsYet,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
                const SizedBox(height: 4),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      Text(a.currentPrice != null ? t.auction.currentBid : t.auction.startingPrice,
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
                      Text(fmtMoney(price, a.currency),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w800, color: c.primary)),
                    ]),
                  ),
                  const SizedBox(width: 6),
                  time,
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// A softly pulsing dot: the lot is live right now.
class _LiveDot extends StatefulWidget {
  const _LiveDot();
  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dot = Container(width: 7, height: 7, decoration: BoxDecoration(color: context.c.danger, shape: BoxShape.circle));
    if (MediaQuery.disableAnimationsOf(context)) return dot;
    return FadeTransition(opacity: Tween(begin: 0.35, end: 1.0).animate(_c), child: dot);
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
    final h = TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: context.c.foreground);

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
                Expanded(child: Text(componentLabel(e.key), style: TextStyle(fontSize: AppFont.sm, color: context.c.foreground))),
                AppBadge(rating('${e.value}').$1, tone: rating('${e.value}').$2),
              ]),
            ),
        ],
        if (maintenance != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(t.auction.maintenance, style: h),
          const SizedBox(height: 4),
          BodyText(maintenance, style: TextStyle(color: context.c.muted)),
        ],
      ]),
    );
  }
}
