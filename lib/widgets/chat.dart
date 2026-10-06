// Chat building blocks shared by conversations, support and admin views.

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ionicons/ionicons.dart';

import '../core/api/api_error.dart';
import '../core/format.dart';
import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import '../data/api.dart';
import 'dialogs.dart';
import 'ui.dart';

/// WhatsApp-style day label: Today / Yesterday / the date.
String chatDayLabel(BuildContext context, String iso) {
  final t = context.t;
  final k = dayKey(iso);
  final now = DateTime.now();
  if (k == dayKey(now.toIso8601String())) return t.messages.today;
  if (k == dayKey(now.subtract(const Duration(days: 1)).toIso8601String())) return t.messages.yesterday;
  return fmtDate(iso);
}

class DaySeparator extends StatelessWidget {
  const DaySeparator(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: context.c.graySoft, borderRadius: BorderRadius.circular(AppRadius.pill)),
        child: Text(
          label,
          style: TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w600, color: context.c.muted),
        ),
      ),
    ),
  );
}

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.mine,
    this.senderName,
    this.senderAvatar,
    this.body,
    this.attachmentUrl,
    required this.createdAt,
    this.showSender = true,
  });
  final bool mine;
  final String? senderName, senderAvatar, body, attachmentUrl;
  final String createdAt;
  final bool showSender;

  @override
  Widget build(BuildContext context) {
    final maxW = MediaQuery.sizeOf(context).width * 0.78;
    return Row(
      mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!mine) ...[Avatar(name: senderName, uri: senderAvatar, size: 28), const SizedBox(width: AppSpacing.sm)],
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 13),
            decoration: BoxDecoration(
              color: mine ? context.c.primary : context.c.card,
              border: mine ? null : Border.all(color: context.c.border),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(AppRadius.lg),
                topRight: const Radius.circular(AppRadius.lg),
                bottomLeft: Radius.circular(mine ? AppRadius.lg : 4),
                bottomRight: Radius.circular(mine ? 4 : AppRadius.lg),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!mine && showSender && senderName != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      senderName!,
                      style: TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w700, color: context.c.primary),
                    ),
                  ),
                if (attachmentUrl != null && attachmentUrl!.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(bottom: (body ?? '').isNotEmpty ? 6 : 0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: CachedNetworkImage(imageUrl: attachmentUrl!, width: 210, height: 210, memCacheWidth: cacheW(context, 210), fit: BoxFit.cover),
                    ),
                  ),
                if ((body ?? '').isNotEmpty)
                  Text(
                    body!,
                    style: TextStyle(fontSize: AppFont.base, color: mine ? context.c.primaryForeground : context.c.foreground),
                  ),
                const SizedBox(height: 3),
                Align(
                  alignment: Alignment.centerRight,
                  widthFactor: 1,
                  child: Text(fmtTime(createdAt), style: TextStyle(fontSize: 10, color: mine ? context.c.primaryForeground.withValues(alpha: 0.7) : context.c.mutedSoft)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Composer: optional photo attachment (uploaded on pick), text, send.
class ChatComposer extends StatefulWidget {
  const ChatComposer({super.key, required this.onSend, this.sending = false, this.allowPhoto = true, this.placeholder, this.quickReplies = const []});
  final Future<bool> Function(String body, String? attachmentUrl) onSend;
  final bool sending, allowPhoto;
  final String? placeholder;

  /// Stock phrases a tap drops into the box, still editable (admin support).
  final List<String> quickReplies;
  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _ctl = TextEditingController();
  String? _attachment;
  bool _uploading = false;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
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
      setState(() => _attachment = up.url);
    } catch (e) {
      if (mounted) unawaited(showAlert(context, t.imagePicker.uploadFailed, e is ApiError ? e.message : t.common.failed));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _submit() async {
    final body = _ctl.text.trim();
    if ((body.isEmpty && _attachment == null) || widget.sending || _uploading) return;
    final ok = await widget.onSend(body, _attachment);
    if (ok && mounted) {
      _ctl.clear();
      setState(() => _attachment = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final canSend = _ctl.text.trim().isNotEmpty || _attachment != null;
    return Container(
      padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, MediaQuery.paddingOf(context).bottom + AppSpacing.sm),
      decoration: BoxDecoration(
        color: context.c.card,
        border: Border(top: BorderSide(color: context.c.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.quickReplies.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (final r in widget.quickReplies)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: ActionChip(
                        label: Text(r),
                        onPressed: () {
                          final cur = _ctl.text.trimRight();
                          _ctl.text = cur.isEmpty ? r : '$cur $r';
                          _ctl.selection = TextSelection.collapsed(offset: _ctl.text.length);
                          setState(() {});
                        },
                      ),
                    ),
                ]),
              ),
            ),
          if (_attachment != null || _uploading)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: _attachment != null
                        ? CachedNetworkImage(imageUrl: _attachment!, width: 72, height: 72, memCacheWidth: cacheW(context, 72), fit: BoxFit.cover)
                        : Container(
                            width: 72,
                            height: 72,
                            color: context.c.background,
                            child: const Center(child: AppSpinner(strokeWidth: 2)),
                          ),
                  ),
                  if (_attachment != null)
                    Positioned(
                      top: -6,
                      right: -6,
                      child: Pressable(
                        onPressed: () => setState(() => _attachment = null),
                        semanticLabel: context.t.common.remove,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(color: context.c.foreground, shape: BoxShape.circle),
                          child: const Icon(Ionicons.close, size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (widget.allowPhoto) ...[
                Pressable(
                  onPressed: _uploading ? null : _pick,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: context.c.background,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.c.border),
                    ),
                    child: Icon(Ionicons.imageOutline, size: 20, color: context.c.muted),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 120),
                  child: TextField(
                    controller: _ctl,
                    onChanged: (_) => setState(() {}),
                    minLines: 1,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(fontSize: AppFont.base),
                    decoration: fieldDecoration(hint: widget.placeholder ?? t.messages.messagePlaceholder).copyWith(
                      fillColor: context.c.background,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        borderSide: BorderSide(color: context.c.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        borderSide: BorderSide(color: context.c.primary),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Pressable(
                onPressed: canSend && !widget.sending ? _submit : null,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: canSend ? context.c.primary : context.c.border, shape: BoxShape.circle),
                  child: widget.sending
                      ? Padding(
                          padding: EdgeInsets.all(12),
                          child: AppSpinner(strokeWidth: 2, color: context.c.primaryForeground),
                        )
                      : Icon(Ionicons.send, size: 20, color: context.c.primaryForeground),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
