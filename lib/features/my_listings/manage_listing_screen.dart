import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/media_fields.dart';
import '../../widgets/ui.dart';
import '../auction/auction_widgets.dart';
import '../../app/routes.dart';

const _statuses = ['available', 'busy', 'maintenance', 'inactive', 'out_of_stock'];

String _num(num n) => n == n.roundToDouble() ? n.round().toString() : n.toString();

/// The seller's own listing: photos, availability, premium, edit/delete.
///
class ManageListingScreen extends StatefulWidget {
  const ManageListingScreen({super.key, required this.id});
  final int id;
  @override
  State<ManageListingScreen> createState() => _ManageListingScreenState();
}

class _ManageListingScreenState extends State<ManageListingScreen> {
  bool _statusBusy = false, _deleting = false, _premiumBusy = false;

  void _invalidate() {
    queryClient.invalidate(Qk.providerListing(widget.id));
    queryClient.invalidate(Qk.providerListings);
  }

  Future<void> _run(Future<void> Function() f, {String? failTitle}) async {
    try {
      await f();
    } catch (e) {
      if (mounted) unawaited(showAlert(context, failTitle ?? context.t.common.error, e is ApiError ? e.message : context.t.common.error));
    }
  }

  Future<void> _setStatus(String s) async {
    setState(() => _statusBusy = true);
    await _run(() async {
      await ProviderApi.update(widget.id, {'status': s});
      _invalidate();
    });
    if (mounted) setState(() => _statusBusy = false);
  }

  Future<void> _setPhotos(List<String> urls) => _run(() async {
    await ProviderApi.update(widget.id, {'photo_urls': urls});
    _invalidate();
  }, failTitle: context.t.imagePicker.uploadFailed);

  Future<void> _delete() async {
    final t = context.t;
    final ok = await showConfirm(
      context,
      title: t.myListings.deleteListing,
      message: t.myListings.deleteListingConfirm,
      confirmLabel: t.common.delete,
      destructive: true,
    );
    if (!ok) return;
    setState(() => _deleting = true);
    await _run(() async {
      await ProviderApi.remove(widget.id);
      queryClient.invalidate(Qk.providerListings);
      if (mounted) context.pop();
    }, failTitle: t.myListings.couldNotDelete);
    if (mounted) setState(() => _deleting = false);
  }

  Future<void> _premium() async {
    final t = context.t;
    if (!await showConfirm(context, title: t.premium.confirmTitle, message: t.premium.confirmBody, confirmLabel: t.premium.confirm)) return;
    setState(() => _premiumBusy = true);
    await _run(() async {
      await ProviderApi.makePremium(widget.id);
      _invalidate();
      // The discovery feed re-orders once a listing becomes premium.
      queryClient.invalidate(const ['listings']);
      if (mounted) unawaited(showAlert(context, t.premium.success));
    }, failTitle: t.premium.failed);
    if (mounted) setState(() => _premiumBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return QueryBuilder<Listing>(
      queryKey: Qk.providerListing(widget.id),
      fetch: () => ProviderApi.get(widget.id),
      builder: (context, q) {
        final l = q.data;
        if (q.loading) {
          return Scaffold(
            appBar: AppBar(title: Text(t.nav.listing)),
            body: const LoadingView(),
          );
        }
        if (l == null) {
          return Scaffold(
            appBar: AppBar(title: Text(t.nav.listing)),
            body: ErrorView(message: q.error != null ? q.errorMessage : t.common.notFound, onRetry: q.refetch),
          );
        }
        final attrs = l.attributes.entries.where((e) => e.value != null && '${e.value}'.isNotEmpty).toList();
        final cat = categoryName(l.category?.name, l.category?.slug);
        const gap = SizedBox(height: AppSpacing.md);
        return Scaffold(
          appBar: AppBar(title: Text(l.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionHeader(t.newListing.photos),
                    ImagesField(value: l.photos, onChange: _setPhotos),
                  ],
                ),
              ),
              gap,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.title,
                          style: TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: context.c.foreground),
                        ),
                        MutedText(cat.isNotEmpty ? cat : typeLabel(t, l.type)),
                        const SizedBox(height: 4),
                        Stars(value: l.ratingAvg, count: l.ratingCount),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      StatusBadge(status: l.status),
                      const SizedBox(height: 6),
                      ModerationBadge(status: l.approvalStatus),
                    ],
                  ),
                ],
              ),
              if (l.approvalStatus == 'pending') ...[
                gap,
                AppCard(
                  color: context.c.accentSoft,
                  child: MutedText(t.listing.pendingReviewNote, style: TextStyle(color: context.c.foreground)),
                ),
              ],
              if (l.approvalStatus == 'rejected') ...[
                gap,
                AppCard(
                  color: context.c.dangerSoft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.listing.rejectedTitle,
                        style: TextStyle(fontWeight: FontWeight.w800, color: context.c.danger),
                      ),
                      const SizedBox(height: 4),
                      MutedText(
                        (l.rejectionReason ?? '').isNotEmpty ? l.rejectionReason! : t.listing.rejectedNoReason,
                        style: TextStyle(color: context.c.foreground),
                      ),
                    ],
                  ),
                ),
              ],
              gap,
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionHeader(t.myListings.status),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final s in _statuses)
                          Builder(
                            builder: (_) {
                              final active = l.status == s;
                              final tone = statusTone(s);
                              return Pressable(
                                onPressed: _statusBusy ? null : () => _setStatus(s),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                                  decoration: BoxDecoration(
                                    color: active ? tone.bgOf(context) : context.c.card,
                                    border: Border.all(color: active ? tone.fgOf(context) : context.c.border, width: 1.5),
                                    borderRadius: BorderRadius.circular(AppRadius.pill),
                                  ),
                                  child: Text(
                                    t.tr('listingStatus.$s'),
                                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: AppFont.sm, color: active ? tone.fgOf(context) : context.c.muted),
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              gap,
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionHeader(t.myListings.pricing),
                    InfoRow(icon: Ionicons.pricetagOutline, label: t.listing.price, value: priceLabel(l, t)),
                    if (l.quantityAvailable != null)
                      InfoRow(
                        icon: Ionicons.cubeOutline,
                        label: t.listing.available,
                        value: '${_num(l.quantityAvailable!)}${l.unit != null ? ' ${l.unit}' : ''}',
                      ),
                    if (l.location.serviceRadiusKm != null)
                      InfoRow(icon: Ionicons.navigateOutline, label: t.listing.serviceRadius, value: '${_num(l.location.serviceRadiusKm!)} ${t.common.km}'),
                  ],
                ),
              ),
              if (attrs.isNotEmpty) ...[
                gap,
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(t.listing.specs),
                      for (final e in attrs) InfoRow(icon: Ionicons.ellipseOutline, label: attributeLabel(t, e.key), value: '${e.value}'),
                    ],
                  ),
                ),
              ],
              if ((l.description ?? '').isNotEmpty) ...[
                gap,
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(t.listing.about),
                      BodyText(l.description!, style: TextStyle(color: context.c.muted)),
                    ],
                  ),
                ),
              ],
              gap,
              // A lot's price is decided by bidding, so its auction card takes
              // the premium slot.
              if (l.saleMode == 'auction' && l.auction != null)
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.gavel, size: 18, color: context.c.primary),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              t.auction.title,
                              style: const TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w800),
                            ),
                          ),
                          AuctionStatusBadge(status: l.auction!.status),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      InfoRow(
                        icon: Ionicons.cashOutline,
                        label: l.auction!.currentPrice != null ? t.auction.currentBid : t.auction.startingPrice,
                        value: fmtMoney(l.auction!.currentPrice ?? l.auction!.startingPrice, l.currency),
                      ),
                      InfoRow(
                        icon: Ionicons.peopleOutline,
                        label: t.auction.history,
                        value: t.auction.bids(n: l.auction!.bidCount),
                      ),
                      if (l.auction!.endsAt != null) InfoRow(icon: Ionicons.timeOutline, label: t.auction.endsIn, value: fmtDateTime(l.auction!.endsAt)),
                      // HƏRRAC (disabled): the lot screen is parked.
                      // const SizedBox(height: AppSpacing.sm),
                      // AppButton(
                      //   t.auction.browse,
                      //   icon: Icons.gavel,
                      //   variant: ButtonVariant.outline,
                      //   full: true,
                      //   onPressed: () => context.push(Routes.auction(l.auction!.id)),
                      // ),
                    ],
                  ),
                )
              else
                AppCard(
                  color: context.c.accentSoft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Ionicons.star, size: 18, color: context.c.accent),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              (l.isPremium ?? false) ? t.premium.badge : t.premium.make,
                              style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w800, color: context.c.foreground),
                            ),
                          ),
                          Text(
                            t.premium.priceMonthly,
                            style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: context.c.accent),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      MutedText(
                        (l.isPremium ?? false) && l.premiumUntil != null ? t.premium.activeUntil(date: fmtDate(l.premiumUntil)) : t.premium.subtitle,
                        style: TextStyle(color: context.c.foreground),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppButton(
                        (l.isPremium ?? false) ? t.premium.extend : t.premium.make,
                        icon: Ionicons.star,
                        full: true,
                        loading: _premiumBusy,
                        onPressed: _premium,
                      ),
                    ],
                  ),
                ),
              gap,
              AppButton(
                t.myListings.editListing,
                icon: Ionicons.createOutline,
                variant: ButtonVariant.outline,
                full: true,
                onPressed: () => context.push(Routes.newListing(editId: l.id)),
              ),
              gap,
              AppButton(
                t.myListings.deleteListing,
                icon: Ionicons.trashOutline,
                variant: ButtonVariant.danger,
                full: true,
                loading: _deleting,
                onPressed: _delete,
              ),
            ],
          ),
        );
      },
    );
  }
}
