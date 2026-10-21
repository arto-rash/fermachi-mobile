// One tractor job in a list (Əsas, İşlərim): the work's photo, what and how
// much, the other person and the days, and the next step in one line.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/routes.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/i18n/strings.g.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/ui.dart';
import '../home/home_extras.dart' show RoundedPhoto, workPhoto;
import 'tractor_order_screen.dart' show trimNum;

/// Whether this job waits on me.
bool isMyTurn(Booking b, Translations t) => bookingHint(b, asCustomer: b.myRole == 'customer', t: t)?.act ?? false;

/// A job's next step for me, as one short line (null when nothing is left).
BookingHint? jobHint(Booking b, Translations t) => bookingHint(b, asCustomer: b.myRole == 'customer', t: t);

class TractorJobCard extends StatelessWidget {
  const TractorJobCard({super.key, required this.job, required this.catalog});
  final Booking job;
  final TractorCatalog? catalog;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final k = context.c;
    final b = job;
    final photo = workPhoto(catalog, b.category?.id);
    final hint = jobHint(b, t);
    // The other side: the farmer sees the owner, the owner and driver the farmer.
    final other = b.myRole == 'customer' ? b.provider?.name : b.customer?.name;
    final days = b.startDate != null ? fmtShortRange(b.startDate, b.endDate) : fmtShortRange(b.windowStart, b.windowEnd);
    // An open job shows the price it was ordered at.
    final price = b.finalPrice ?? b.agreedPrice ?? b.offeredTotal;
    final done = const ['completed', 'cancelled'].contains(b.stage);
    return AppCard(
      padding: const EdgeInsets.all(12),
      onPressed: () => context.push(Routes.booking(b.id)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          RoundedPhoto(size: 56, url: photo.url, asset: photo.asset),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${categoryName(b.category?.name, b.category?.slug)}, ${trimNum(b.estimatedHectares ?? 0)} ${t.common.ha}',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: k.foreground)),
              const SizedBox(height: 2),
              Text([?other, days].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: k.muted)),
              if (done) ...[
                const SizedBox(height: 4),
                Tag(t.tractorJob.stage[b.stage ?? ''] ?? '', tone: b.stage == 'completed' ? TagTone.ok : TagTone.neutral),
              ],
            ]),
          ),
          if (price != null) ...[
            const SizedBox(width: 8),
            Text(fmtMoney(price), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: k.foreground)),
          ],
        ]),
        if (hint != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            decoration: BoxDecoration(color: hint.act ? k.amberSoft : k.surface2, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Icon(hint.icon, size: 15, color: hint.act ? k.amber : k.subtle),
              const SizedBox(width: 8),
              Expanded(
                child: Text(hint.label,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: hint.act ? k.amber : k.subtle)),
              ),
              Icon(Ionicons.chevronForward, size: 15, color: hint.act ? k.amber : k.muted),
            ]),
          ),
        ],
      ]),
    );
  }
}
