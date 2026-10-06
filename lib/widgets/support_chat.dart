// Presentational support chat (member screen + admin thread screen); the caller
// owns data and mutations. Also the rating dialog shown after a resolve.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../core/format.dart';
import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import '../data/models.g.dart';
import 'chat.dart';
import 'ui.dart';

class SupportChat extends StatefulWidget {
  const SupportChat({
    super.key,
    required this.messages,
    required this.currentUserId,
    required this.onSend,
    this.sending = false,
    this.emptyHint,
    this.disabled = false,
    this.quickReplies = const [],
  });
  final List<SupportMessage> messages;
  final int currentUserId;
  final Future<bool> Function(String body, String? attachmentUrl) onSend;
  final bool sending, disabled;
  final String? emptyHint;
  final List<String> quickReplies;
  @override
  State<SupportChat> createState() => _SupportChatState();
}

class _SupportChatState extends State<SupportChat> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _toEnd();
  }

  @override
  void didUpdateWidget(covariant SupportChat old) {
    super.didUpdateWidget(old);
    if (old.messages.length != widget.messages.length) _toEnd();
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      });

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(children: [
      Expanded(
        child: widget.messages.isEmpty
            ? ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
                if (widget.emptyHint != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xl),
                    child: Text(widget.emptyHint!, textAlign: TextAlign.center, style: TextStyle(color: context.c.muted)),
                  ),
              ])
            : ListView.separated(
                controller: _scroll,
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: widget.messages.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, i) => _Bubble(message: widget.messages[i], mine: widget.messages[i].senderId == widget.currentUserId),
              ),
      ),
      if (!widget.disabled) ChatComposer(onSend: widget.onSend, sending: widget.sending, placeholder: t.support.inputPlaceholder, quickReplies: widget.quickReplies),
    ]);
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.mine});
  final SupportMessage message;
  final bool mine;
  @override
  Widget build(BuildContext context) {
    final m = message;
    final hasBody = m.body != null && m.body!.isNotEmpty;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
        child: Column(crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: mine ? context.c.primary : context.c.card,
              border: Border.all(color: mine ? context.c.primary : context.c.border),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              if (m.attachmentUrl != null)
                Padding(
                  padding: EdgeInsets.only(bottom: hasBody ? 6 : 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: CachedNetworkImage(imageUrl: m.attachmentUrl!, width: 200, height: 200, memCacheWidth: cacheW(context, 200), fit: BoxFit.cover),
                  ),
                ),
              if (hasBody) Text(m.body!, style: TextStyle(color: mine ? context.c.primaryForeground : context.c.foreground, fontSize: AppFont.sm)),
            ]),
          ),
          const SizedBox(height: 2),
          Text(fmtTime(m.createdAt), style: TextStyle(color: context.c.muted, fontSize: 11)),
        ]),
      ),
    );
  }
}

/// Star rating + optional feedback after an admin resolves the thread.
/// Resolves to (rating, feedback), or null when dismissed.
Future<({int rating, String feedback})?> showSupportRating(BuildContext context) => showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (_) => const _RateDialog(),
    );

class _RateDialog extends StatefulWidget {
  const _RateDialog();
  @override
  State<_RateDialog> createState() => _RateDialogState();
}

class _RateDialogState extends State<_RateDialog> {
  int _rating = 0;
  final _feedback = TextEditingController();

  @override
  void dispose() {
    _feedback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Dialog(
      backgroundColor: context.c.background,
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(t.support.rateTitle,
              textAlign: TextAlign.center, style: TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: context.c.foreground)),
          const SizedBox(height: AppSpacing.md),
          Text(t.support.rateSubtitle, textAlign: TextAlign.center, style: TextStyle(fontSize: AppFont.sm, color: context.c.muted)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var n = 1; n <= 5; n++)
                Pressable(
                  onPressed: () => setState(() => _rating = n),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(n <= _rating ? Ionicons.star : Ionicons.starOutline, size: 38, color: n <= _rating ? const Color(0xFFF5A623) : context.c.border),
                  ),
                ),
            ]),
          ),
          TextField(
            controller: _feedback,
            minLines: 3,
            maxLines: 5,
            decoration: fieldDecoration(hint: t.support.rateFeedbackPlaceholder),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            t.support.rateSubmit,
            icon: Ionicons.checkmark,
            full: true,
            onPressed: _rating == 0 ? null : () => Navigator.pop(context, (rating: _rating, feedback: _feedback.text.trim())),
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.support.rateLater, style: TextStyle(color: context.c.muted, fontSize: AppFont.sm)),
            ),
          ),
        ]),
      ),
    );
  }
}
