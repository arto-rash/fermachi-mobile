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

  /// Old deep links say /ai?new=1: open a fresh chat instead (replacing this
  /// screen, so back = the previous screen).
  final bool startNew;
  @override
  State<AiListScreen> createState() => _AiListScreenState();
}

class _AiListScreenState extends State<AiListScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.startNew) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.pushReplacement(Routes.newAiChat);
      });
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
          // No conversation is created here: the chat makes one on its first send.
          TextButton.icon(
            onPressed: () => context.push(Routes.newAiChat),
            icon: Icon(Ionicons.add, size: 20, color: context.c.primary),
            label: Text(
              t.ai.newChat,
              style: TextStyle(color: context.c.primary, fontWeight: FontWeight.w700, fontSize: AppFont.sm),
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
          // A chat with no messages yet (started, never asked) isn't history.
          final chats = q.items.where((c) => (c.lastMessageAt ?? '').isNotEmpty).toList();
          if (chats.isEmpty) return EmptyState(icon: Ionicons.sparklesOutline, title: t.ai.noChats, message: t.ai.noChatsHint);
          final entries = _grouped(context, chats);
          return RefreshIndicator(
            color: context.c.primary,
            onRefresh: q.refetch,
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) q.loadMore();
                return false;
              },
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
                itemCount: entries.length + 1,
                itemBuilder: (context, i) {
                  if (i == entries.length) return InfiniteFooter(loading: q.loadingMore);
                  final e = entries[i];
                  if (e.header != null) return _GroupHeader(e.header!);
                  final c = e.chat!;
                  return _Row(conversation: c, onPressed: () => context.push(Routes.aiChat(c.id)), onDelete: () => _delete(c));
                },
              ),
            ),
          );
        },
      ),
    );
  }

  /// Chats under Today / Yesterday / This week / Earlier, newest first.
  List<({String? header, AiConversation? chat})> _grouped(BuildContext context, List<AiConversation> chats) {
    final t = context.t;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    String bucket(AiConversation c) {
      final at = DateTime.tryParse(c.lastMessageAt ?? '')?.toLocal();
      if (at == null) return t.ai.historyEarlier;
      final day = DateTime(at.year, at.month, at.day);
      final ago = today.difference(day).inDays;
      if (ago <= 0) return t.ai.historyToday;
      if (ago == 1) return t.ai.historyYesterday;
      if (ago < 7) return t.ai.historyWeek;
      return t.ai.historyEarlier;
    }

    final sorted = [...chats]..sort((a, b) => (b.lastMessageAt ?? '').compareTo(a.lastMessageAt ?? ''));
    final out = <({String? header, AiConversation? chat})>[];
    String? last;
    for (final c in sorted) {
      final g = bucket(c);
      if (g != last) {
        out.add((header: g, chat: null));
        last = g;
      }
      out.add((header: null, chat: c));
    }
    return out;
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xs),
        child: Text(
          label,
          style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: context.c.muted),
        ),
      );
}

/// One line per chat: the title (from the first question), when, delete.
class _Row extends StatelessWidget {
  const _Row({required this.conversation, required this.onPressed, required this.onDelete});
  final AiConversation conversation;
  final VoidCallback onPressed, onDelete;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = conversation;
    final title = (c.title ?? '').isEmpty ? t.ai.untitled : c.title!;
    return InkWell(
      onTap: onPressed,
      onLongPress: onDelete,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w600, color: context.c.foreground),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              relative(c.lastMessageAt ?? c.createdAt),
              style: TextStyle(fontSize: AppFont.xs, color: context.c.muted),
            ),
            IconButton(
              onPressed: onDelete,
              tooltip: t.ai.delete,
              icon: Icon(Ionicons.trashOutline, size: 18, color: context.c.mutedSoft),
            ),
          ],
        ),
      ),
    );
  }
}
