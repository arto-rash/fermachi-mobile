import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/i18n/strings.g.dart';
import '../../core/query.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/ui.dart';

String _chargeLabel(Payment p, Translations t) {
  if (p.purpose == 'listing_premium') return t.profile.chargePremium;
  if (p.purpose == 'ai_subscription') return t.profile.chargeAi;
  if (p.purpose?.contains('cancel') ?? false) return t.profile.chargeCancel;
  if (p.bookingId != 0) return t.profile.chargeBooking;
  return t.profile.chargeOther;
}

/// Read-only charge history.
class BillingScreen extends StatelessWidget {
  const BillingScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.profile.billing)),
      body: InfiniteQueryBuilder<Payment>(
        queryKey: const ['billing', 'feed'],
        fetchPage: BillingApi.page,
        builder: (context, q) {
          if (q.loading) return const LoadingView();
          if (q.error != null) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: q.refetch,
            child: q.items.isEmpty
                ? ListView(children: [SizedBox(height: 360, child: EmptyState(icon: Ionicons.cardOutline, title: t.profile.billingEmpty))])
                : NotificationListener<ScrollNotification>(
                    onNotification: (n) {
                      if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) q.loadMore();
                      return false;
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      itemCount: q.items.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, i) {
                        if (i == q.items.length) return InfiniteFooter(loading: q.loadingMore);
                        final p = q.items[i];
                        return AppCard(
                          child: Row(children: [
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(_chargeLabel(p, t), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppFont.sm)),
                                const SizedBox(height: 3),
                                Text(fmtDateTime(p.processedAt ?? p.createdAt), style: const TextStyle(fontSize: AppFont.xs, color: AppColors.muted)),
                              ]),
                            ),
                            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Text(fmtMoney(p.amount, p.currency), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: AppFont.base)),
                              const SizedBox(height: 4),
                              StatusBadge(status: p.status),
                            ]),
                          ]),
                        );
                      },
                    ),
                  ),
          );
        },
      ),
    );
  }
}
