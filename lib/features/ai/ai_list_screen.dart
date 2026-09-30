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
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';
import '../../app/routes.dart';

class AiListScreen extends StatefulWidget {
  const AiListScreen({super.key, this.startNew = false});

  /// FermachiAI entry points deep-link with ?new=1: skip the list and open a
  /// fresh chat (replacing this screen, so back = the previous screen).
  final bool startNew;
  @override
  State<AiListScreen> createState() => _AiListScreenState();
}

class _AiListScreenState extends State<AiListScreen> {
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    if (widget.startNew) {
      AiApi.create()
          .then((conv) {
            queryClient.invalidate(Qk.aiConversations);
            if (mounted) context.pushReplacement(Routes.aiChat(conv.id));
          })
          .catchError((_) {}); // fall back to the visible list
    }
  }

  Future<void> _create() async {
    setState(() => _creating = true);
    try {
      final conv = await AiApi.create();
      queryClient.invalidate(Qk.aiConversations);
      if (mounted) unawaited(context.push(Routes.aiChat(conv.id)));
    } catch (e) {
      if (mounted) unawaited(showAlert(context, context.t.common.error, e is ApiError ? e.message : '$e'));
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Future<void> _delete(AiConversation c) async {
    final t = context.t;
    if (!await showConfirm(context, title: t.ai.delete, message: t.ai.deleteConfirm, confirmLabel: t.common.delete, destructive: true)) return;
    try {
      await AiApi.remove(c.id);
      queryClient.invalidate(Qk.aiConversations);
    } catch (e) {
      if (mounted) unawaited(showAlert(context, t.common.error, e is ApiError ? e.message : '$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.ai.title),
        actions: [
          Opacity(
            opacity: _creating ? 0.5 : 1,
            child: TextButton.icon(
              onPressed: _creating ? null : _create,
              icon: const Icon(Ionicons.add, size: 20, color: AppColors.primary),
              label: Text(
                t.ai.newChat,
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: AppFont.sm),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: InfiniteQueryBuilder<AiConversation>(
        queryKey: [...Qk.aiConversations, 'feed'],
        fetchPage: AiApi.page,
        builder: (context, q) {
          if (q.loading) return const LoadingView();
          if (q.error != null) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
          if (q.items.isEmpty) return EmptyState(icon: Ionicons.sparklesOutline, title: t.ai.noChats, message: t.ai.noChatsHint);
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: q.refetch,
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) q.loadMore();
                return false;
              },
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                itemCount: q.items.length + 1,
                separatorBuilder: (_, _) => const AppDivider(),
                itemBuilder: (context, i) {
                  if (i == q.items.length) return InfiniteFooter(loading: q.loadingMore);
                  final c = q.items[i];
                  return _Row(conversation: c, onPressed: () => context.push(Routes.aiChat(c.id)), onDelete: () => _delete(c));
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.conversation, required this.onPressed, required this.onDelete});
  final AiConversation conversation;
  final VoidCallback onPressed, onDelete;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = conversation;
    final title = (c.title ?? '').isEmpty ? t.ai.untitled : c.title!;
    final count = c.messageCount;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      onLongPress: onDelete,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(AppRadius.md)),
              child: const Icon(Ionicons.sparkles, size: 22, color: AppColors.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: AppColors.foreground),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t.ai.messageCount(count: count),
                    maxLines: 1,
                    style: const TextStyle(fontSize: AppFont.sm, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            Text(
              relative(c.lastMessageAt ?? c.createdAt),
              style: const TextStyle(fontSize: AppFont.xs, color: AppColors.muted),
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Ionicons.trashOutline, size: 18, color: AppColors.mutedSoft),
            ),
          ],
        ),
      ),
    );
  }
}
