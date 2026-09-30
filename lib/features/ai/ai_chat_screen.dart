// FermachiAI chat. Sending is a 202; the reply
// streams over the user's private channel as ai.reply.delta chunks and ends
// with ai.reply.done. A timer refetches the thread if the stream never finishes
// (Reverb down or a very slow model).

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ionicons/ionicons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/ai_links.dart';
import '../../core/api/api_error.dart';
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
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';
import '../../app/routes.dart';

const _replyFallback = Duration(seconds: 40);

class AiChatScreen extends ConsumerWidget {
  const AiChatScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return QueryBuilder<AiConversation>(
      queryKey: Qk.aiConversation(id),
      fetch: () => AiApi.get(id),
      builder: (context, q) {
        final title = (q.data?.title ?? '').isEmpty ? t.ai.title : q.data!.title!;
        return Scaffold(
          appBar: AppBar(
            title: Text(title, overflow: TextOverflow.ellipsis),
            actions: [
              // Reach the list of all AI chats.
              IconButton(
                onPressed: () => context.push(Routes.aiList),
                icon: const Icon(Ionicons.chatbubblesOutline, size: 22, color: AppColors.primary),
              ),
            ],
          ),
          body: q.loading && q.data == null
              ? const LoadingView()
              : _AiChat(id: id, messages: q.data?.messages ?? const [], userId: ref.watch(authProvider).user?.id),
        );
      },
    );
  }
}

class _AiChat extends ConsumerStatefulWidget {
  const _AiChat({required this.id, required this.messages, required this.userId});
  final int id;
  final List<AiMessage> messages;
  final int? userId;
  @override
  ConsumerState<_AiChat> createState() => _AiChatState();
}

class _AiChatState extends ConsumerState<_AiChat> {
  final _draft = TextEditingController();
  final _scroll = ScrollController();
  String? _attachment;
  bool _uploading = false;
  ({String content, String? attachment})? _pending;
  String? _streaming;
  bool _active = false, _sending = false;
  String? _failed, _inflight;
  Timer? _fallback;
  final _unlisten = <void Function()>[];

  @override
  void initState() {
    super.initState();
    _subscribe();
    _toEnd();
  }

  void _subscribe() {
    final uid = widget.userId;
    if (uid == null) return;
    final ch = 'private-App.Models.User.$uid';
    _unlisten
      ..add(
        Realtime.instance.listen(ch, 'ai.reply.delta', (e) {
          if (e['conversation_id'] != widget.id || !mounted) return;
          _armFallback();
          setState(() => _streaming = (_streaming ?? '') + (e['content']?.toString() ?? ''));
          _toEnd();
        }),
      )
      ..add(
        Realtime.instance.listen(ch, 'ai.reply.done', (e) {
          if (e['conversation_id'] != widget.id || !mounted) return;
          _fallback?.cancel();
          final error = e['error'];
          setState(() {
            _active = false;
            _streaming = null;
            _pending = null;
            if (error != null) _failed = _inflight;
          });
          if (error == null) _refresh();
        }),
      );
  }

  void _refresh() {
    queryClient.invalidate(Qk.aiConversation(widget.id));
    queryClient.invalidate(Qk.aiConversations);
  }

  void _armFallback() {
    _fallback?.cancel();
    _fallback = Timer(_replyFallback, () {
      _refresh();
      if (mounted) {
        setState(() {
          _active = false;
          _streaming = null;
          _pending = null;
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant _AiChat old) {
    super.didUpdateWidget(old);
    if (old.messages.length != widget.messages.length) _toEnd();
  }

  @override
  void dispose() {
    for (final u in _unlisten) {
      u();
    }
    _fallback?.cancel();
    _draft.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
  });

  Future<void> _submit([String? text]) async {
    final content = (text ?? _draft.text).trim();
    if (content.isEmpty || _sending || _active || _uploading) return;
    final image = _attachment;
    _draft.clear();
    setState(() {
      _attachment = null;
      _failed = null;
      _pending = (content: content, attachment: image);
      _streaming = '';
      _active = true;
      _sending = true;
    });
    _inflight = content;
    _armFallback();
    _toEnd();
    try {
      await AiApi.send(widget.id, content, image);
    } catch (e) {
      // The send itself failed: drop the pending state, keep the text to retry.
      _fallback?.cancel();
      if (!mounted) return;
      setState(() {
        _active = false;
        _streaming = null;
        _pending = null;
        _failed = content;
      });
      // 402 = free monthly quota spent → the subscribe sheet.
      if (e is ApiError && e.status == 402) unawaited(_paywall());
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _paywall() async {
    final subscribed = await showDialog<bool>(context: context, builder: (_) => const _PaywallDialog());
    if (subscribed == true && _failed != null) unawaited(_submit(_failed));
  }

  Future<void> _pickImage() async {
    final t = context.t;
    XFile? f;
    try {
      f = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
    } catch (_) {
      if (mounted) unawaited(showAlert(context, t.imagePicker.permissionNeeded, t.imagePicker.libraryPermission));
      return;
    }
    if (f == null) return;
    setState(() => _uploading = true);
    try {
      final up = await UploadApi.image(f.path);
      if (mounted) setState(() => _attachment = up.url);
    } catch (e) {
      if (mounted) unawaited(showAlert(context, t.imagePicker.uploadFailed, e is ApiError ? e.message : t.common.failed));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  List<Widget> _rows(BuildContext context) {
    final out = <Widget>[];
    String? lastDay;
    for (final m in widget.messages) {
      if (m.createdAt.isNotEmpty) {
        final k = dayKey(m.createdAt);
        if (k != lastDay) {
          out.add(DaySeparator(chatDayLabel(context, m.createdAt)));
          lastDay = k;
        }
      }
      out.add(
        m.role == 'user'
            ? _UserBubble(content: m.content, attachment: m.attachmentUrl, createdAt: m.createdAt)
            : _AssistantBubble(content: m.content, createdAt: m.createdAt),
      );
    }
    if (_pending != null) out.add(_UserBubble(content: _pending!.content, attachment: _pending!.attachment));
    if (_active) out.add((_streaming ?? '').isNotEmpty ? _AssistantBubble(content: _streaming!) : const _ThinkingBubble());
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final rows = _rows(context);
    return Column(
      children: [
        Expanded(
          child: rows.isEmpty
              ? _EmptyIntro(onPick: _submit)
              : ListView.separated(
                  controller: _scroll,
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: rows.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, i) => rows[i],
                ),
        ),
        if (_failed != null)
          Container(
            margin: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.md),
            decoration: BoxDecoration(color: AppColors.dangerSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
            child: Row(
              children: [
                const Icon(Ionicons.alertCircleOutline, size: 18, color: AppColors.danger),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    t.ai.sendFailed,
                    style: const TextStyle(fontSize: AppFont.sm, color: AppColors.danger),
                  ),
                ),
                Pressable(
                  onPressed: () => _submit(_failed),
                  child: Text(
                    t.ai.retry,
                    style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: AppColors.danger),
                  ),
                ),
              ],
            ),
          ),
        // AI answers can be wrong: a quiet reminder above the composer.
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, 4),
          child: Text(
            t.ai.disclaimer,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: AppFont.xs, color: AppColors.mutedSoft),
          ),
        ),
        _composer(context),
      ],
    );
  }

  Widget _composer(BuildContext context) {
    final t = context.t;
    final busy = _sending || _active;
    return ValueListenableBuilder(
      valueListenable: _draft,
      builder: (context, v, _) {
        final canSend = v.text.trim().isNotEmpty && !busy && !_uploading;
        return Container(
          padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, MediaQuery.paddingOf(context).bottom + AppSpacing.sm),
          decoration: const BoxDecoration(
            color: AppColors.card,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_attachment != null || _uploading)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Container(color: AppColors.borderSoft),
                          if (_attachment != null) CachedNetworkImage(imageUrl: _attachment!, fit: BoxFit.cover, memCacheWidth: cacheW(context, 72)),
                          if (_uploading)
                            Container(
                              color: Colors.black26,
                              child: const Center(
                                child: SizedBox(width: 18, height: 18, child: AppSpinner(strokeWidth: 2, color: Colors.white)),
                              ),
                            ),
                          if (_attachment != null && !_uploading)
                            Positioned(
                              top: 2,
                              right: 2,
                              child: Pressable(
                                onPressed: () => setState(() => _attachment = null),
                                semanticLabel: context.t.common.remove,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: const BoxDecoration(color: Color(0x8C000000), shape: BoxShape.circle),
                                  child: const Icon(Ionicons.close, size: 13, color: Colors.white),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Semantics(
                    button: true,
                    label: t.ai.attachImage,
                    child: Pressable(
                      onPressed: busy || _uploading ? null : _pickImage,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(Ionicons.imageOutline, size: 21, color: AppColors.muted),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextField(
                      controller: _draft,
                      enabled: !busy,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(fontSize: AppFont.base, color: AppColors.foreground),
                      decoration: fieldDecoration(hint: t.ai.placeholder),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Semantics(
                    button: true,
                    label: t.ai.send,
                    child: Pressable(
                      onPressed: canSend ? _submit : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(color: canSend ? AppColors.primary : AppColors.border, shape: BoxShape.circle),
                        child: busy
                            ? const Center(
                                child: SizedBox(width: 18, height: 18, child: AppSpinner(strokeWidth: 2, color: Colors.white)),
                              )
                            : const Icon(Ionicons.send, size: 20, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- Bubbles

Widget _botAvatar() => Container(
  width: 28,
  height: 28,
  margin: const EdgeInsets.only(top: 2),
  decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
  child: const Icon(Ionicons.sparkles, size: 15, color: AppColors.primary),
);

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.content, this.attachment, this.createdAt});
  final String content;
  final String? attachment, createdAt;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 13),
        decoration: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppRadius.lg),
            topRight: Radius.circular(AppRadius.lg),
            bottomLeft: Radius.circular(AppRadius.lg),
            bottomRight: Radius.circular(4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (attachment != null)
              Padding(
                padding: EdgeInsets.only(bottom: content.isNotEmpty ? 8 : 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: CachedNetworkImage(imageUrl: attachment!, width: 200, height: 150, memCacheWidth: cacheW(context, 200), fit: BoxFit.cover),
                ),
              ),
            if (content.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                widthFactor: 1,
                child: Text(
                  content,
                  style: const TextStyle(fontSize: AppFont.base, color: Colors.white, height: 1.45),
                ),
              ),
            if (createdAt != null) ...[const SizedBox(height: 3), Text(fmtTime(createdAt), style: const TextStyle(fontSize: 10, color: Color(0xB3FFFFFF)))],
          ],
        ),
      ),
    ),
  );
}

/// Marks FermachiAI in-app links so they render as a tappable chip with a
/// trailing chevron.
String _decorateAiLinks(String md) => md.replaceAllMapped(RegExp(r'\[([^\]]+)\]\((fermachi:[^)\s]+)\)', caseSensitive: false), (m) => '[${m[1]}  ›](${m[2]})');

class _AssistantBubble extends StatelessWidget {
  const _AssistantBubble({required this.content, this.createdAt});
  final String content;
  final String? createdAt;

  MarkdownStyleSheet _sheet() {
    const body = TextStyle(color: AppColors.foreground, fontSize: AppFont.base, height: 1.45);
    final codeBox = BoxDecoration(
      color: AppColors.borderSoft,
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(AppRadius.sm),
    );
    return MarkdownStyleSheet(
      p: body,
      pPadding: const EdgeInsets.symmetric(vertical: 2),
      h1: body.copyWith(fontSize: AppFont.lg, fontWeight: FontWeight.w700),
      h2: body.copyWith(fontSize: AppFont.md, fontWeight: FontWeight.w700),
      h3: body.copyWith(fontWeight: FontWeight.w700),
      strong: const TextStyle(fontWeight: FontWeight.w700),
      listBullet: body,
      a: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, decoration: TextDecoration.underline, decorationColor: AppColors.primary),
      code: const TextStyle(backgroundColor: AppColors.borderSoft, color: AppColors.foreground, fontFamily: 'monospace', fontSize: AppFont.sm),
      codeblockDecoration: codeBox,
      codeblockPadding: const EdgeInsets.all(AppSpacing.sm),
      blockquoteDecoration: const BoxDecoration(
        color: AppColors.borderSoft,
        border: Border(left: BorderSide(color: AppColors.primary, width: 3)),
      ),
      blockquotePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
    );
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _botAvatar(),
      const SizedBox(width: AppSpacing.sm),
      Flexible(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 13),
            decoration: BoxDecoration(
              color: AppColors.card,
              border: Border.all(color: AppColors.border),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.lg),
                topRight: Radius.circular(AppRadius.lg),
                bottomRight: Radius.circular(AppRadius.lg),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                MarkdownBody(
                  data: _decorateAiLinks(content),
                  styleSheet: _sheet(),
                  onTapLink: (text, href, title) {
                    final target = resolveAiLink(href);
                    if (target != null) {
                      context.push(target);
                    } else if (href != null) {
                      launchUrl(Uri.parse(href), mode: LaunchMode.externalApplication).catchError((_) => false);
                    }
                  },
                ),
                if (createdAt != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 1, bottom: 4),
                    child: Text(fmtTime(createdAt), style: const TextStyle(fontSize: 10, color: AppColors.mutedSoft)),
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

class _ThinkingBubble extends StatelessWidget {
  const _ThinkingBubble();
  @override
  Widget build(BuildContext context) => Row(
    children: [
      _botAvatar(),
      const SizedBox(width: AppSpacing.sm),
      Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 13),
        decoration: BoxDecoration(
          color: AppColors.card,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 16, height: 16, child: AppSpinner(strokeWidth: 2, color: AppColors.primary)),
            const SizedBox(width: AppSpacing.sm),
            Text(
              context.t.ai.thinking,
              style: const TextStyle(fontSize: AppFont.sm, color: AppColors.muted),
            ),
          ],
        ),
      ),
    ],
  );
}

class _EmptyIntro extends StatelessWidget {
  const _EmptyIntro({required this.onPick});
  final void Function(String) onPick;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final examples = [t.ai.example1, t.ai.example2];
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight - AppSpacing.xl * 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                child: const Icon(Ionicons.sparkles, size: 34, color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                t.ai.emptyTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: AppColors.foreground),
              ),
              const SizedBox(height: AppSpacing.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  t.ai.emptyIntro,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: AppFont.base, color: AppColors.muted, height: 1.45),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                t.ai.examplesTitle,
                style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: AppColors.muted),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final ex in examples) ...[
                Pressable(
                  onPressed: () => onPick(ex),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        const Icon(Ionicons.bulbOutline, size: 18, color: AppColors.accent),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            ex,
                            style: const TextStyle(fontSize: AppFont.sm, color: AppColors.foreground),
                          ),
                        ),
                        const Icon(Ionicons.chevronForward, size: 16, color: AppColors.mutedSoft),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Blocks FermachiAI once the free monthly quota is spent. Subscribing is
/// stubbed (payments aren't wired): it activates premium and the caller retries.
class _PaywallDialog extends ConsumerStatefulWidget {
  const _PaywallDialog();
  @override
  ConsumerState<_PaywallDialog> createState() => _PaywallDialogState();
}

class _PaywallDialogState extends ConsumerState<_PaywallDialog> {
  bool _busy = false;

  Future<void> _subscribe() async {
    setState(() => _busy = true);
    try {
      await AiApi.subscribe();
      await ref.read(authProvider.notifier).refresh();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) unawaited(showAlert(context, context.t.common.error, e is ApiError ? e.message : '$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Dialog(
      backgroundColor: AppColors.background,
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                child: const Icon(Ionicons.sparkles, size: 28, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              t.ai.paywallTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: AppColors.foreground),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              t.ai.paywallBody,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: AppFont.sm, color: AppColors.muted, height: 1.4),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(t.ai.subscribeCta, icon: Ionicons.sparkles, full: true, loading: _busy, onPressed: _subscribe),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                t.common.cancel,
                style: const TextStyle(color: AppColors.muted, fontSize: AppFont.sm),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
