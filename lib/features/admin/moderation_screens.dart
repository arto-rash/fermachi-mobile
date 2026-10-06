// Listing moderation: the queue (searchable, by status) and the review screen,
// which moves straight on to the next pending listing after a decision.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/routes.dart';
import '../../app/shell.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/ui.dart';
import 'admin_common.dart';

class AdminListingsScreen extends StatefulWidget {
  const AdminListingsScreen({super.key});
  @override
  State<AdminListingsScreen> createState() => _AdminListingsScreenState();
}

class _AdminListingsScreenState extends State<AdminListingsScreen> {
  String _status = 'pending';
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return TabScaffold(
      title: t.admin.tabs.listings,
      readingWidth: true,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
          child: Column(children: [
            AdminSearchField(hint: t.admin.searchListings, onChanged: (v) => setState(() => _q = v)),
            const SizedBox(height: AppSpacing.sm),
            SegmentedPills<String>(
              value: _status,
              onChanged: (v) => setState(() => _status = v),
              options: [
                (value: 'pending', label: t.admin.filterPending, icon: null),
                (value: 'approved', label: t.admin.filterApproved, icon: null),
                (value: 'rejected', label: t.admin.filterRejected, icon: null),
              ],
            ),
          ]),
        ),
        Expanded(
          child: InfiniteQueryBuilder<Listing>(
            queryKey: ['admin', 'listings', _status, _q, 'feed'],
            fetchPage: (page) => AdminApi.listingsPage(_status, page, _q.isEmpty ? null : _q),
            builder: (context, q) {
              if (q.loading && q.items.isEmpty) return const LoadingView();
              if (q.error != null && q.items.isEmpty) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
              return adminInfiniteList<Listing>(
                q,
                (l) => AppCard(
                  onPressed: () => context.push(Routes.adminListing(l.id)),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: ListingPhoto(type: l.type, categoryPath: l.categoryPath, photoUrl: l.photoUrl, width: 56, height: 56),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground)),
                        MutedText('${typeLabel(t, l.type)} · ${priceLabel(l, t)}', maxLines: 1),
                        MutedText(
                          [
                            l.provider?.name,
                            if (_status == 'pending') t.admin.submitted(ago: relative(l.submittedAt ?? l.createdAt)),
                          ].whereType<String>().join(' · '),
                          maxLines: 1,
                        ),
                      ]),
                    ),
                    ModerationBadge(status: l.approvalStatus, showApproved: true),
                  ]),
                ),
                SizedBox(
                  height: 360,
                  child: _q.isNotEmpty
                      ? EmptyState(icon: Ionicons.searchOutline, title: t.admin.lookup.noResults)
                      : EmptyState(icon: Ionicons.checkmarkDoneOutline, title: t.admin.queueEmptyTitle, message: t.admin.queueEmptyBody),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class AdminListingReviewScreen extends StatefulWidget {
  const AdminListingReviewScreen({super.key, required this.id});
  final int id;
  @override
  State<AdminListingReviewScreen> createState() => _AdminListingReviewScreenState();
}

class _AdminListingReviewScreenState extends State<AdminListingReviewScreen> {
  final _message = TextEditingController();
  final _photosReason = TextEditingController();
  final _removed = <String>{};
  String? _error;
  bool _approving = false, _rejecting = false;

  @override
  void dispose() {
    _message.dispose();
    _photosReason.dispose();
    super.dispose();
  }

  /// After a decision: the next listing in the queue, or back to the list.
  Future<void> _act(Future<Object?> Function() f, void Function(bool) busy, int? nextId) async {
    setState(() {
      _error = null;
      busy(true);
    });
    try {
      await f();
      queryClient.invalidate(const ['admin']);
      queryClient.invalidate(const ['listings']);
      if (!mounted) return;
      if (nextId != null) {
        context.pushReplacement(Routes.adminListing(nextId));
      } else {
        context.pop();
      }
    } catch (e) {
      if (mounted) setState(() => _error = adminErr(context, e));
    } finally {
      if (mounted) setState(() => busy(false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return QueryBuilder<Listing>(
      queryKey: ['admin', 'listing', widget.id],
      fetch: () => AdminApi.listing(widget.id),
      builder: (context, q) {
        final l = q.data;
        if (l == null) {
          return Scaffold(
            appBar: AppBar(title: Text(t.admin.moderation)),
            body: q.loading ? const LoadingView() : ErrorView(message: adminErr(context, q.error), onRetry: q.refetch),
          );
        }
        final photos = l.photos.isNotEmpty ? l.photos : [if (l.photoUrl != null) l.photoUrl!];
        final removedCount = photos.where(_removed.contains).length;
        final busy = _approving || _rejecting;
        final queue = l.queue;
        final next = queue?.nextId;

        void approve() {
          if (removedCount > 0 && _photosReason.text.trim().isEmpty) return setState(() => _error = t.admin.needPhotosReason);
          _act(
            () => AdminApi.approveListing(l.id, {
              if (_message.text.trim().isNotEmpty) 'note': _message.text.trim(),
              'photos': photos.where((p) => !_removed.contains(p)).toList(),
              if (removedCount > 0) 'photos_reason': _photosReason.text.trim(),
            }),
            (b) => _approving = b,
            next,
          );
        }

        void reject() {
          if (_message.text.trim().isEmpty) return setState(() => _error = t.admin.needRejectMessage);
          _act(() => AdminApi.rejectListing(l.id, _message.text.trim()), (b) => _rejecting = b, next);
        }

        Widget row(String label, String value) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                MutedText(label),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(value,
                      textAlign: TextAlign.right, style: TextStyle(color: context.c.foreground, fontSize: AppFont.sm, fontWeight: FontWeight.w600)),
                ),
              ]),
            );

        return Scaffold(
          appBar: AppBar(
            title: Text(l.title, overflow: TextOverflow.ellipsis),
            actions: [
              // Step through the queue without deciding.
              if (queue != null) ...[
                IconButton(
                  tooltip: t.common.back,
                  icon: const Icon(Ionicons.chevronBack),
                  onPressed: queue.prevId == null ? null : () => context.pushReplacement(Routes.adminListing(queue.prevId!)),
                ),
                Center(child: Text(t.admin.position(n: queue.position, total: queue.total), style: TextStyle(color: context.c.muted))),
                IconButton(
                  tooltip: t.common.kContinue,
                  icon: const Icon(Ionicons.chevronForward),
                  onPressed: next == null ? null : () => context.pushReplacement(Routes.adminListing(next)),
                ),
              ],
            ],
          ),
          body: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl * 2),
            children: [
              Align(alignment: Alignment.centerLeft, child: ModerationBadge(status: l.approvalStatus, showApproved: true)),
              const SizedBox(height: AppSpacing.lg),
              if (photos.isNotEmpty) ...[
                SectionHeader(t.admin.photos),
                MutedText(t.admin.photosHint),
                const SizedBox(height: AppSpacing.sm),
                LayoutBuilder(builder: (context, c) {
                  final w = (c.maxWidth - AppSpacing.sm * 2) / 3;
                  return Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
                    for (final p in photos)
                      Pressable(
                        semanticLabel: t.admin.removed,
                        selected: _removed.contains(p),
                        onPressed: () => setState(() => _removed.contains(p) ? _removed.remove(p) : _removed.add(p)),
                        child: SizedBox(
                          width: w,
                          height: w,
                          child: Stack(fit: StackFit.expand, children: [
                            Opacity(
                              opacity: _removed.contains(p) ? 0.3 : 1,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                child: CachedNetworkImage(imageUrl: p, fit: BoxFit.contain),
                              ),
                            ),
                            if (_removed.contains(p)) Center(child: AppBadge(t.admin.removed, tone: StatusTone.red)),
                          ]),
                        ),
                      ),
                  ]);
                }),
                const SizedBox(height: AppSpacing.lg),
              ],
              SectionHeader(t.admin.details),
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  row(t.admin.seller, l.provider?.name ?? ''),
                  row(t.newListing.category, categoryName(l.category?.name, l.category?.slug)),
                  row(t.newListing.price, priceLabel(l, t)),
                  if ((l.description ?? '').isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(l.description!, style: TextStyle(color: context.c.foreground, fontSize: AppFont.sm)),
                    ),
                ]),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (removedCount > 0) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(color: context.c.amberSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
                  child: AppField(
                    label: '${t.admin.photosReason} *',
                    placeholder: t.admin.photosReasonPlaceholder,
                    controller: _photosReason,
                    minLines: 2,
                    maxLines: 5,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              AppField(label: t.admin.message, placeholder: t.admin.messagePlaceholder, controller: _message, minLines: 3, maxLines: 6),
              const SizedBox(height: AppSpacing.lg),
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(color: context.c.dangerSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
                  child: Text(_error!, style: TextStyle(color: context.c.danger, fontSize: AppFont.sm)),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (l.approvalStatus == 'pending' || l.approvalStatus == null)
                Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  AppButton(next != null ? t.admin.approveNext : t.admin.approve,
                      icon: Ionicons.checkmark, full: true, loading: _approving, onPressed: busy ? null : approve),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(next != null ? t.admin.rejectNext : t.admin.reject,
                      icon: Ionicons.close, variant: ButtonVariant.danger, full: true, loading: _rejecting, onPressed: busy ? null : reject),
                ])
              else
                Row(children: [
                  Expanded(child: AppButton(t.admin.approve, icon: Ionicons.checkmark, full: true, loading: _approving, onPressed: busy ? null : approve)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(t.admin.reject,
                        icon: Ionicons.close, variant: ButtonVariant.danger, full: true, loading: _rejecting, onPressed: busy ? null : reject),
                  ),
                ]),
              const SizedBox(height: AppSpacing.xl),
              HistorySection(subjectType: 'listing', subjectId: l.id),
            ],
          ),
        );
      },
    );
  }
}
