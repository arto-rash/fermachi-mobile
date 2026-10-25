// Shared pieces of the admin console: list shell, search field, reason chips,
// the action-log history section. Styled with the app's theme like every
// other screen (light and dark).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/ui.dart';

String adminErr(BuildContext context, Object? e) => e is ApiError ? e.message : context.t.common.error;

/// A paged list with pull-to-refresh and load-more, or [empty] when bare.
Widget adminInfiniteList<T>(InfiniteState<T> q, Widget Function(T) row, Widget empty, {EdgeInsets? padding}) {
  return RefreshIndicator(
    onRefresh: q.refetch,
    child: NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) q.loadMore();
        return false;
      },
      child: q.items.isEmpty
          ? ListView(physics: const AlwaysScrollableScrollPhysics(), children: [empty])
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: padding ?? const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
              itemCount: q.items.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, i) => i == q.items.length ? InfiniteFooter(loading: q.loadingMore) : row(q.items[i]),
            ),
    ),
  );
}

/// Search box for an admin list: reports the text after a short pause.
class AdminSearchField extends StatefulWidget {
  const AdminSearchField({super.key, required this.hint, required this.onChanged});
  final String hint;
  final ValueChanged<String> onChanged;
  @override
  State<AdminSearchField> createState() => _AdminSearchFieldState();
}

class _AdminSearchFieldState extends State<AdminSearchField> {
  final _ctl = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _ctl.dispose();
    super.dispose();
  }

  void _changed(String v) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => widget.onChanged(v.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return TextField(
      controller: _ctl,
      onChanged: _changed,
      textInputAction: TextInputAction.search,
      onSubmitted: (v) {
        _debounce?.cancel();
        widget.onChanged(v.trim());
      },
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: Icon(Ionicons.searchOutline, size: 20, color: c.muted),
        suffixIcon: _ctl.text.isEmpty
            ? null
            : IconButton(
                tooltip: context.t.common.close,
                icon: Icon(Ionicons.closeCircle, size: 20, color: c.muted),
                onPressed: () {
                  _ctl.clear();
                  _changed('');
                },
              ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        filled: true,
        fillColor: c.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.pill), borderSide: BorderSide(color: c.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.pill), borderSide: BorderSide(color: c.border)),
      ),
    );
  }
}

/// Why the work inbox flagged a booking or a lot.
class ReasonChip extends StatelessWidget {
  const ReasonChip(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => AppBadge(label, tone: StatusTone.amber);
}

/// A small screen-wide header row: title and an optional trailing count.
class QueueHeader extends StatelessWidget {
  const QueueHeader({super.key, required this.icon, required this.title, required this.count, this.onPressed});
  final IconData icon;
  final String title;
  final int count;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onPressed: onPressed,
      semanticLabel: '$title, $count',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 18, color: c.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(title, style: context.tt.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
          AppBadge('$count', tone: count > 0 ? StatusTone.red : StatusTone.gray),
          if (onPressed != null) ...[const SizedBox(width: 4), Icon(Ionicons.chevronForward, size: 16, color: c.muted)],
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------- Action log

/// "Elan təsdiqləndi: MTZ 82".
String activityText(BuildContext context, AdminActivity a) {
  final what = context.t.admin.action[a.action.replaceAll('.', '_')] ?? a.action;
  final label = a.subject.label;
  return label == null || label.isEmpty ? what : '$what: $label';
}

/// The reason given, the note, what changed.
String? activityDetail(BuildContext context, AdminActivity a) {
  final h = context.t.admin.history;
  final m = a.meta;
  final parts = <String>[];
  if (m['reason'] is String) parts.add('${h.reason}: ${m['reason']}');
  if (m['note'] is String) parts.add('${h.note}: ${m['note']}');
  if (m['photos_removed'] is num) parts.add(h.photosRemoved(n: m['photos_removed'] as num));
  if (a.action == 'listing.auction_runs_set') {
    String show(Object? v) => v == null ? h.houseLimit : '$v';
    parts.add('${show(m['from'])} → ${show(m['to'])}');
  }
  // A tractor job moved by hand: from one stage to another.
  if (a.action == 'booking.status_changed') {
    final stage = context.t.tractorJob.stage;
    parts.add('${stage['${m['from']}'] ?? m['from'] ?? '–'} → ${context.t.admin.booking.target['${m['to']}'] ?? m['to'] ?? '–'}');
  }
  // An account or tractor corrected: which fields (from → to is in the meta).
  final fields = m['fields'] ?? (m['changes'] is Map ? (m['changes'] as Map).keys.map((k) => '$k'.split('.').last).toList() : null);
  if (fields is List && fields.isNotEmpty) {
    final names = {
      for (final f in fields)
        context.t.admin.field[RegExp(r'^(crop_[xywh]|image_(width|height)|photos_original)$').hasMatch('$f') ? 'image_url' : '$f'] ?? '$f',
    };
    parts.add('${h.fields}: ${names.join(', ')}');
  }
  return parts.isEmpty ? null : parts.join(' · ');
}

/// One action log row.
class ActivityRow extends StatelessWidget {
  const ActivityRow({super.key, required this.a, this.showSubject = true});
  final AdminActivity a;

  /// On a record's own page the record's name is implied.
  final bool showSubject;
  @override
  Widget build(BuildContext context) {
    final detail = activityDetail(context, a);
    final title = showSubject ? activityText(context, a) : (context.t.admin.action[a.action.replaceAll('.', '_')] ?? a.action);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Avatar(name: a.actor?.name, uri: a.actor?.avatarUrl, size: 32),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: context.c.foreground, fontSize: AppFont.sm)),
          if (detail != null) MutedText(detail),
          MutedText('${a.actor?.name ?? '–'} · ${relative(a.createdAt)}'),
        ]),
      ),
    ]);
  }
}

/// What admins did to one record, newest first. Hidden if the log can't load.
class HistorySection extends StatelessWidget {
  const HistorySection({super.key, required this.subjectType, required this.subjectId});
  final String subjectType;
  final int subjectId;
  @override
  Widget build(BuildContext context) => QueryBuilder<ApiPage<AdminActivity>>(
        queryKey: ['admin', 'activity', subjectType, subjectId],
        fetch: () => AdminApi.activityPage(1, subjectType: subjectType, subjectId: subjectId, perPage: 15),
        builder: (context, q) {
          final items = q.data?.data;
          if (items == null) return const SizedBox.shrink();
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SectionHeader(context.t.admin.history.title),
            AppCard(
              child: items.isEmpty
                  ? MutedText(context.t.admin.history.empty)
                  : Column(children: [
                      for (final (i, a) in items.indexed) ...[
                        if (i > 0) const Divider(height: AppSpacing.xl),
                        ActivityRow(a: a, showSubject: false),
                      ],
                    ]),
            ),
          ]);
        },
      );
}
