// Admin support: threads owed a reply first, filterable and searchable, and
// one thread with quick replies.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/routes.dart';
import '../../app/shell.dart';
import '../../core/auth.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/chips.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/support_chat.dart';
import '../../widgets/ui.dart';
import 'admin_common.dart';

class AdminSupportInboxScreen extends StatefulWidget {
  const AdminSupportInboxScreen({super.key});
  @override
  State<AdminSupportInboxScreen> createState() => _AdminSupportInboxScreenState();
}

class _AdminSupportInboxScreenState extends State<AdminSupportInboxScreen> {
  // Awaiting = open and the member spoke last: the queue that needs a reply.
  String _status = 'awaiting';
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final f = t.admin.supportFilter;
    final filters = {'awaiting': f.awaiting, 'open': f.open, 'resolved': f.resolved, 'all': f.all};
    return TabScaffold(
      title: t.admin.tabs.support,
      readingWidth: true,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
          child: AdminSearchField(hint: t.admin.searchSupport, onChanged: (v) => setState(() => _q = v)),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          child: Row(children: [
            for (final e in filters.entries)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: Pill(e.value, active: _status == e.key, onPressed: () => setState(() => _status = e.key)),
              ),
          ]),
        ),
        Expanded(
          child: InfiniteQueryBuilder<SupportThread>(
            queryKey: ['admin', 'support', _status, _q, 'feed'],
            fetchPage: (page) => AdminApi.supportThreadsPage(_status, page, _q.isEmpty ? null : _q),
            refetchInterval: const Duration(seconds: 20),
            builder: (context, q) {
              if (q.loading && q.items.isEmpty) return const LoadingView();
              if (q.error != null && q.items.isEmpty) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
              return adminInfiniteList<SupportThread>(
                q,
                (th) => AppCard(
                  onPressed: () => context.push(Routes.adminSupportThread(th.id)),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(children: [
                    Avatar(name: th.user?.name ?? '?', uri: th.user?.avatarUrl),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(th.user?.name ?? '',
                            style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground, fontSize: AppFont.sm)),
                        MutedText(th.latestMessage?.body ?? '', maxLines: 1),
                      ]),
                    ),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(th.lastMessageAt != null ? relative(th.lastMessageAt) : '', style: TextStyle(fontSize: 11, color: context.c.muted)),
                      if (th.status == 'resolved')
                        Padding(padding: const EdgeInsets.only(top: 4), child: AppBadge(f.resolved))
                      else if (th.unreadCount > 0) ...[
                        const SizedBox(height: 4),
                        CountBadge(count: th.unreadCount),
                      ],
                    ]),
                  ]),
                ),
                SizedBox(
                  height: 400,
                  child: _status == 'awaiting' && _q.isEmpty
                      ? EmptyState(icon: Ionicons.checkmarkDoneOutline, title: t.admin.inbox.allClear)
                      : EmptyState(icon: Ionicons.chatbubblesOutline, title: t.admin.lookup.noResults),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class AdminSupportThreadScreen extends ConsumerStatefulWidget {
  const AdminSupportThreadScreen({super.key, required this.id});
  final int id;
  @override
  ConsumerState<AdminSupportThreadScreen> createState() => _AdminSupportThreadScreenState();
}

class _AdminSupportThreadScreenState extends ConsumerState<AdminSupportThreadScreen> {
  bool _sending = false;

  void _invalidate() => queryClient.invalidate(const ['admin']);

  Future<bool> _reply(String body, String? attachment) async {
    setState(() => _sending = true);
    try {
      await AdminApi.supportReply(widget.id, body, attachment);
      _invalidate();
      return true;
    } catch (e) {
      if (mounted) showToast(context, adminErr(context, e));
      return false;
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final me = ref.watch(authProvider).user?.id ?? 0;
    return QueryBuilder<SupportThread>(
      queryKey: ['admin', 'support', widget.id],
      fetch: () => AdminApi.supportThread(widget.id),
      refetchInterval: const Duration(seconds: 15),
      builder: (context, q) {
        final th = q.data;
        final resolved = th?.status == 'resolved';
        return Scaffold(
          appBar: AppBar(
            title: Text(th?.user?.name ?? t.admin.supportThreadTitle, overflow: TextOverflow.ellipsis),
            actions: [
              if (th != null && !resolved)
                TextButton(
                  onPressed: () async {
                    try {
                      await AdminApi.supportResolve(widget.id);
                      _invalidate();
                    } catch (e) {
                      if (context.mounted) showToast(context, adminErr(context, e));
                    }
                  },
                  child: Text(t.admin.resolve, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          body: th == null
              ? (q.loading ? const LoadingView() : ErrorView(message: adminErr(context, q.error), onRetry: q.refetch))
              : Column(children: [
                  if (th.rating != null)
                    Container(
                      margin: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      width: double.infinity,
                      decoration: BoxDecoration(color: context.c.primarySoft, borderRadius: BorderRadius.circular(AppRadius.lg)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Text(t.admin.ratingLabel, style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: context.c.primary)),
                          const SizedBox(width: AppSpacing.sm),
                          Stars(value: th.rating!.toDouble(), size: 16),
                        ]),
                        if ((th.feedback ?? '').isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(th.feedback!, style: TextStyle(fontSize: AppFont.sm, color: context.c.foreground)),
                        ],
                      ]),
                    ),
                  Expanded(
                    child: SupportChat(
                      messages: th.messages ?? const [],
                      currentUserId: me,
                      onSend: _reply,
                      sending: _sending,
                      disabled: resolved,
                      emptyHint: resolved ? t.admin.supportResolvedNote : null,
                      quickReplies: t.admin.quickReplies,
                    ),
                  ),
                ]),
        );
      },
    );
  }
}
