// Dəstək: answers first (an FAQ accordion), the live chat one tap away.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/support_chat.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';
import '../auth/auth_hero.dart' show FadeInDown;
import '../../app/routes.dart';

const _faqKeys = ['faq1', 'faq2', 'faq3', 'faq4', 'faq5', 'faq6'];
const _threadKey = ['support', 'thread'];

class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});
  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  bool _chat = false;
  bool _sending = false;
  bool _rateShown = false;

  Future<bool> _send(String body, String? attachment) async {
    setState(() => _sending = true);
    try {
      await SupportApi.send(body, attachment);
      queryClient.invalidate(_threadKey);
      return true;
    } catch (e) {
      if (mounted) showToastError(e);
      return false;
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void showToastError(Object e) {
    final t = context.t;
    showToast(context, e is ApiError ? e.message : t.common.error);
  }

  /// Resolved session → prompt a rating once, then route home.
  void _maybeRate(SupportThread thread) {
    if (_rateShown || thread.status != 'resolved' || thread.rating != null) return;
    _rateShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final r = await showSupportRating(context);
      if (r == null || !mounted) return;
      try {
        await SupportApi.rate(r.rating, r.feedback.isEmpty ? null : r.feedback);
        queryClient.invalidate(_threadKey);
        if (mounted) context.go(Routes.home);
      } catch (e) {
        if (mounted) showToastError(e);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final userId = ref.watch(authProvider).user?.id ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text(t.support.title)),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: context.c.borderSoft, borderRadius: BorderRadius.circular(AppRadius.pill)),
            child: Row(children: [
              _segment(t.support.faqTab, Ionicons.helpCircleOutline, !_chat, () => setState(() => _chat = false)),
              _segment(t.support.chatTab, Ionicons.chatbubbleEllipsesOutline, _chat, () => setState(() => _chat = true)),
            ]),
          ),
        ),
        Expanded(
          // The thread polls every 20 s even on the FAQ tab (as the RN app does),
          // so the rating prompt appears as soon as an admin resolves it.
          child: QueryBuilder<SupportThread>(
            queryKey: _threadKey,
            fetch: SupportApi.thread,
            refetchInterval: const Duration(seconds: 20),
            builder: (context, q) {
              if (q.data != null) _maybeRate(q.data!);
              if (!_chat) return _Faq(onAsk: () => setState(() => _chat = true));
              if (q.loading && q.data == null) return const LoadingView();
              if (q.data == null) return ErrorView(message: q.error != null ? q.errorMessage : t.common.error, onRetry: q.refetch);
              final resolved = q.data!.status == 'resolved';
              return SupportChat(
                messages: q.data!.messages ?? const [],
                currentUserId: userId,
                onSend: _send,
                sending: _sending,
                disabled: resolved,
                emptyHint: resolved ? t.support.resolvedBanner : t.support.emptyHint,
              );
            },
          ),
        ),
      ]),
    );
  }

  Widget _segment(String label, IconData icon, bool active, VoidCallback onTap) => Expanded(
        child: Pressable(
          onPressed: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(color: active ? context.c.card : Colors.transparent, borderRadius: BorderRadius.circular(AppRadius.pill)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 16, color: active ? context.c.primary : context.c.muted),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: AppFont.sm, color: active ? context.c.primary : context.c.muted)),
            ]),
          ),
        ),
      );
}

class _Faq extends StatefulWidget {
  const _Faq({required this.onAsk});
  final VoidCallback onAsk;
  @override
  State<_Faq> createState() => _FaqState();
}

class _FaqState extends State<_Faq> {
  String? _open = _faqKeys.first;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl),
      children: [
        for (var i = 0; i < _faqKeys.length; i++) ...[
          FadeInDown(
            delay: Duration(milliseconds: i * 40),
            child: _faqItem(t.tr('support.${_faqKeys[i]}q'), t.tr('support.${_faqKeys[i]}a'), _faqKeys[i]),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        // Not answered? One tap to a human.
        Pressable(
          onPressed: widget.onAsk,
          child: Container(
            margin: const EdgeInsets.only(top: AppSpacing.sm),
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(color: context.c.primary, borderRadius: BorderRadius.circular(AppRadius.xl), boxShadow: AppShadow.primary),
            child: Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: context.c.primaryForeground.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(14)),
                child: Icon(Ionicons.chatbubbles, size: 20, color: context.c.primaryForeground),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.support.askUs, style: TextStyle(color: context.c.primaryForeground, fontWeight: FontWeight.w800, fontSize: AppFont.base)),
                  Text(t.support.askUsHint, style: TextStyle(color: context.c.primaryForeground.withValues(alpha: 0.85), fontSize: AppFont.xs)),
                ]),
              ),
              Icon(Ionicons.chevronForward, size: 18, color: context.c.primaryForeground.withValues(alpha: 0.85)),
            ]),
          ),
        ),
        const _ContactBlock(),
      ],
    );
  }

  Widget _faqItem(String q, String a, String key) {
    final expanded = _open == key;
    return Pressable(
      onPressed: () => setState(() => _open = expanded ? null : key),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: context.c.card,
          border: Border.all(color: expanded ? context.c.primary : context.c.border),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadow.card,
        ),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: expanded ? context.c.primary : context.c.primarySoft, borderRadius: BorderRadius.circular(12)),
                child: Icon(Ionicons.help, size: 18, color: expanded ? context.c.primaryForeground : context.c.primary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(q, style: TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: context.c.foreground))),
              Icon(expanded ? Ionicons.chevronUp : Ionicons.chevronDown, size: 18, color: context.c.mutedSoft),
            ]),
            if (expanded)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: Text(a, style: TextStyle(fontSize: AppFont.sm, height: 1.5, color: context.c.muted)),
              ),
          ]),
        ),
      ),
    );
  }
}

const _socialIcons = <String, IconData>{
  'instagram': Ionicons.logoInstagram,
  'facebook': Ionicons.logoFacebook,
  'whatsapp': Ionicons.logoWhatsapp,
  'telegram': Ionicons.paperPlane,
  'tiktok': Ionicons.logoTiktok,
  'youtube': Ionicons.logoYoutube,
  'linkedin': Ionicons.logoLinkedin,
  'x': Ionicons.logoTwitter,
  'website': Ionicons.globeOutline,
};

/// The admin-managed contact block: tappable phone/email/socials under the FAQ.
class _ContactBlock extends StatelessWidget {
  const _ContactBlock();
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return QueryBuilder<ContactSettings>(
      queryKey: const ['contact'],
      fetch: SettingsApi.contact,
      builder: (context, q) {
        final d = q.data;
        if (d == null) return const SizedBox.shrink();
        String digits(String v) => v.replaceAll(RegExp(r'[^\d]'), '');
        final rows = <({IconData icon, String label, String? url})>[
          if (d.phone != null && d.phone!.isNotEmpty) (icon: Ionicons.call, label: d.phone!, url: 'tel:${digits(d.phone!)}'),
          if (d.whatsapp != null && d.whatsapp!.isNotEmpty) (icon: Ionicons.logoWhatsapp, label: d.whatsapp!, url: 'https://wa.me/${digits(d.whatsapp!)}'),
          if (d.email != null && d.email!.isNotEmpty) (icon: Ionicons.mail, label: d.email!, url: 'mailto:${d.email}'),
          if (d.address != null && d.address!.isNotEmpty) (icon: Ionicons.location, label: d.address!, url: null),
        ];
        final socials = d.socials.where((s) => s.url.isNotEmpty).toList();
        if (rows.isEmpty && socials.isEmpty) return const SizedBox.shrink();
        void open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
        return Container(
          margin: const EdgeInsets.only(top: AppSpacing.md),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: context.c.card,
            border: Border.all(color: context.c.border),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadow.card,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.support.contactTitle, style: TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w800, color: context.c.foreground)),
            const SizedBox(height: AppSpacing.sm),
            for (final r in rows)
              Pressable(
                onPressed: r.url == null ? null : () => open(r.url!),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(color: context.c.primarySoft, borderRadius: BorderRadius.circular(11)),
                      child: Icon(r.icon, size: 17, color: context.c.primary),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: Text(r.label, style: TextStyle(fontSize: AppFont.sm, color: r.url != null ? context.c.foreground : context.c.muted))),
                  ]),
                ),
              ),
            if (socials.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
                for (final s in socials)
                  Pressable(
                    onPressed: () => open(s.url),
                    semanticLabel: s.platform,
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(color: context.c.primarySoft, shape: BoxShape.circle),
                      child: Icon(_socialIcons[s.platform] ?? Ionicons.globeOutline, size: 20, color: context.c.primary),
                    ),
                  ),
              ]),
            ],
          ]),
        );
      },
    );
  }
}
