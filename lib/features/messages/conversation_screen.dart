import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/realtime.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/chat.dart';
import '../../widgets/ui.dart';
import '../../app/routes.dart';

/// A user-to-user thread.
class ConversationScreen extends ConsumerStatefulWidget {
  const ConversationScreen({super.key, required this.id});
  final int id;
  @override
  ConsumerState<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends ConsumerState<ConversationScreen> {
  void Function()? _unlisten;
  bool _sending = false;
  int _lastCount = -1;

  @override
  void initState() {
    super.initState();
    // Live stream for this thread; the 20 s poll is the safety net.
    _unlisten = Realtime.instance.listen('private-conversation.${widget.id}', 'message.sent', (_) {
      queryClient.invalidate(Qk.messages(widget.id));
      queryClient.invalidate(Qk.conversations);
    });
  }

  @override
  void dispose() {
    _unlisten?.call();
    super.dispose();
  }

  /// Mark read whenever the thread (re)loads so unread badges clear.
  void _markRead(int count) {
    if (count == _lastCount) return;
    _lastCount = count;
    MessagingApi.markRead(widget.id).then((_) => queryClient.invalidate(Qk.conversations)).catchError((_) {});
  }

  Future<bool> _send(String body, String? attachment) async {
    setState(() => _sending = true);
    try {
      await MessagingApi.send(widget.id, body, attachment);
      queryClient.invalidate(Qk.messages(widget.id));
      queryClient.invalidate(Qk.conversations);
      return true;
    } catch (_) {
      return false;
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final me = ref.watch(authProvider).user?.id;
    return QueryBuilder<Conversation>(
      queryKey: Qk.conversation(widget.id),
      fetch: () => MessagingApi.conversation(widget.id),
      builder: (context, meta) {
        final names = (meta.data?.participants ?? const <User>[]).where((p) => p.id != me).map((p) => p.name).where((n) => n.isNotEmpty).join(', ');
        final title = names.isNotEmpty ? names : (meta.data?.subject ?? t.messages.conversation);
        return Scaffold(
          appBar: AppBar(
            title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            // A chat about an order links back to it.
            actions: [
              if (meta.data?.bookingId case final bookingId?)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: TextLink(t.messages.viewBooking, onPressed: () => context.push(Routes.booking(bookingId))),
                ),
            ],
          ),
          body: Column(children: [
            Expanded(
              child: QueryBuilder<List<Message>>(
                queryKey: Qk.messages(widget.id),
                fetch: () => MessagingApi.messages(widget.id),
                refetchInterval: const Duration(seconds: 20),
                builder: (context, q) {
                  if (q.loading) return const LoadingView();
                  // Newest first; the reversed list shows newest at the bottom.
                  final data = q.data ?? const <Message>[];
                  WidgetsBinding.instance.addPostFrameCallback((_) => _markRead(data.length));
                  return ListView.separated(
                    reverse: true,
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: data.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, i) {
                      final m = data[i];
                      // data[i + 1] is the older message shown just above.
                      final older = i + 1 < data.length ? data[i + 1] : null;
                      final newDay = older == null || dayKey(older.createdAt) != dayKey(m.createdAt);
                      return Column(children: [
                        if (newDay) DaySeparator(chatDayLabel(context, m.createdAt)),
                        ChatBubble(
                          mine: m.senderId == me,
                          senderName: m.sender?.name,
                          senderAvatar: m.sender?.avatarUrl,
                          body: m.body,
                          attachmentUrl: m.attachmentUrl,
                          createdAt: m.createdAt,
                        ),
                      ]);
                    },
                  );
                },
              ),
            ),
            ChatComposer(onSend: _send, sending: _sending),
          ]),
        );
      },
    );
  }

}
