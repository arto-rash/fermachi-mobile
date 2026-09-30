import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/shell.dart';
import '../../core/auth.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/ui.dart';
import '../../app/routes.dart';

class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final me = ref.watch(authProvider).user?.id;
    return TabScaffold(
      title: t.tabs.messages,
      body: InfiniteQueryBuilder<Conversation>(
        queryKey: [...Qk.conversations, 'feed'],
        fetchPage: MessagingApi.conversationsPage,
        refetchInterval: const Duration(seconds: 30),
        builder: (context, q) {
          if (q.loading) return const LoadingView();
          if (q.error != null) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
          return RefreshIndicator(
            color: context.c.primary,
            onRefresh: q.refetch,
            child: q.items.isEmpty
                ? ListView(children: [
                    SizedBox(height: 420, child: EmptyState(icon: Ionicons.chatbubblesOutline, title: t.messages.noConversations, message: t.messages.chatsOpenUp)),
                  ])
                : NotificationListener<ScrollNotification>(
                    onNotification: (n) {
                      if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) q.loadMore();
                      return false;
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      itemCount: q.items.length + 1,
                      separatorBuilder: (_, _) => Container(height: 1, color: context.c.border),
                      itemBuilder: (context, i) {
                        if (i == q.items.length) return InfiniteFooter(loading: q.loadingMore);
                        final c = q.items[i];
                        return ConversationRow(conversation: c, meId: me, onPressed: () => context.push(Routes.conversation(c.id)));
                      },
                    ),
                  ),
          );
        },
      ),
    );
  }
}
