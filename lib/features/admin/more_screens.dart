// The rest of the admin console: the "Daha çox" tab, the action log, and the
// read-only conversation oversight.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/routes.dart';
import '../../app/shell.dart';
import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/chips.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';
import 'admin_common.dart';

class AdminMoreScreen extends StatelessWidget {
  const AdminMoreScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget link(IconData icon, String label, VoidCallback onPressed) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: AppCard(
            onPressed: onPressed,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(children: [
              Icon(icon, size: 22, color: context.c.primary),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: context.c.foreground))),
              Icon(Ionicons.chevronForward, size: 16, color: context.c.muted),
            ]),
          ),
        );
    return TabScaffold(
      title: t.admin.more.title,
      readingWidth: true,
      body: ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
        link(Ionicons.timeOutline, t.admin.activity.title, () => context.push(Routes.adminActivity)),
        link(Ionicons.eyeOutline, t.admin.conversations, () => context.push(Routes.adminConversations)),
        link(Ionicons.businessOutline, t.admin.more.contact, () => context.push(Routes.adminContact)),
        const SizedBox(height: AppSpacing.md),
        // MARKET (disabled): link(Ionicons.storefrontOutline, t.admin.more.goMarket, () => context.go(Routes.bazar)),
        link(Ionicons.personCircleOutline, t.admin.more.profile, () => context.go(Routes.profile)),
      ]),
    );
  }
}

/// The action log: everything admins did, newest first, by group.
class AdminActivityScreen extends StatefulWidget {
  const AdminActivityScreen({super.key});
  @override
  State<AdminActivityScreen> createState() => _AdminActivityScreenState();
}

class _AdminActivityScreenState extends State<AdminActivityScreen> {
  String? _group;

  @override
  Widget build(BuildContext context) {
    final a = context.t.admin.activity;
    final groups = <(String?, String)>[
      (null, a.groupAll),
      ('listing.', a.groupListings),
      ('user.,equipment.', a.groupUsers),
      ('booking.,payment.', a.groupBookings),
      ('support.,conversation.', a.groupSupport),
      ('auction.,auction_event.', a.groupAuctions),
      ('banner.,legal.,settings.', a.groupContent),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(a.title)),
      body: Column(children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          child: Row(children: [
            for (final (key, label) in groups)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: Pill(label, active: _group == key, onPressed: () => setState(() => _group = key)),
              ),
          ]),
        ),
        Expanded(
          child: InfiniteQueryBuilder<AdminActivity>(
            queryKey: ['admin', 'activity', 'feed', _group],
            fetchPage: (page) => AdminApi.activityPage(page, action: _group),
            builder: (context, q) {
              if (q.loading && q.items.isEmpty) return const LoadingView();
              if (q.error != null && q.items.isEmpty) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
              return adminInfiniteList<AdminActivity>(
                q,
                (item) => AppCard(
                  onPressed: _hrefOf(item) == null ? null : () => context.push(_hrefOf(item)!),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: ActivityRow(a: item),
                ),
                SizedBox(height: 320, child: EmptyState(icon: Ionicons.timeOutline, title: context.t.admin.inbox.noActivity)),
              );
            },
          ),
        ),
      ]),
    );
  }

  /// Where the record lives in the console, when it has a screen here.
  String? _hrefOf(AdminActivity a) {
    final id = a.subject.id;
    if (id == null) return null;
    return switch (a.subject.type) {
      'listing' => Routes.adminListing(id),
      'user' => Routes.adminUser(id),
      'booking' => Routes.adminBooking(id),
      'support_thread' => Routes.adminSupportThread(id),
      'conversation' => Routes.adminConversation(id),
      // HƏRRAC (disabled): 'auction' => Routes.auction(id),
      _ => null,
    };
  }
}

// ---------------------------------------------------------------- Contact and bank

/// The site contact block and our bank account for tractor-job transfers.
/// The whole block is saved at once, so the socials go back as they came.
class AdminContactScreen extends StatelessWidget {
  const AdminContactScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.t.admin.contact.title)),
        body: QueryBuilder<ContactSettings>(
          queryKey: const ['admin', 'settings', 'contact'],
          fetch: SettingsApi.adminContact,
          builder: (context, q) {
            if (q.data == null) return q.loading ? const LoadingView() : ErrorView(message: q.errorMessage, onRetry: q.refetch);
            return _ContactForm(s: q.data!);
          },
        ),
      );
}

class _ContactForm extends StatefulWidget {
  const _ContactForm({required this.s});
  final ContactSettings s;
  @override
  State<_ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<_ContactForm> {
  late final _phone = TextEditingController(text: widget.s.phone ?? '');
  late final _email = TextEditingController(text: widget.s.email ?? '');
  late final _whatsapp = TextEditingController(text: widget.s.whatsapp ?? '');
  late final _address = TextEditingController(text: widget.s.address ?? '');
  late final _bankName = TextEditingController(text: widget.s.bankName ?? '');
  late final _iban = TextEditingController(text: widget.s.bankIban ?? '');
  late final _recipient = TextEditingController(text: widget.s.bankRecipient ?? '');
  late final _voen = TextEditingController(text: widget.s.bankVoen ?? '');
  Map<String, String> _errors = {};
  bool _saving = false;

  List<TextEditingController> get _all => [_phone, _email, _whatsapp, _address, _bankName, _iban, _recipient, _voen];

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final c = context.t.admin.contact;
    String v(TextEditingController x) => x.text.trim();
    setState(() {
      _saving = true;
      _errors = {};
    });
    try {
      await SettingsApi.updateContact({
        'phone': v(_phone),
        'email': v(_email),
        'whatsapp': v(_whatsapp),
        'address': v(_address),
        'socials': [for (final s in widget.s.socials) {'platform': s.platform, 'url': s.url}],
        'bank_name': v(_bankName),
        'bank_iban': v(_iban),
        'bank_recipient': v(_recipient),
        'bank_voen': v(_voen),
      });
      queryClient.invalidate(const ['admin', 'settings', 'contact']);
      queryClient.invalidate(Qk.contact);
      if (mounted) showToast(context, c.saved);
    } on ApiError catch (e) {
      setState(() => _errors = {for (final en in (e.errors ?? const <String, List<String>>{}).entries) en.key: en.value.first, if (e.errors == null) 'phone': e.message});
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.t.admin.contact;
    Widget gap() => const SizedBox(height: AppSpacing.md);
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl),
      children: [
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AppField(label: c.phone, controller: _phone, error: _errors['phone'], keyboardType: TextInputType.phone),
            gap(),
            AppField(label: c.email, controller: _email, error: _errors['email'], keyboardType: TextInputType.emailAddress),
            gap(),
            AppField(label: c.whatsapp, controller: _whatsapp, error: _errors['whatsapp'], keyboardType: TextInputType.phone),
            gap(),
            AppField(label: c.address, controller: _address, error: _errors['address']),
          ]),
        ),
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(c.bank),
        MutedText(c.bankHint),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AppField(label: c.bankName, controller: _bankName, error: _errors['bank_name']),
            gap(),
            AppField(label: c.iban, placeholder: 'AZ00 XXXX 0000 0000 0000 0000 0000', controller: _iban, error: _errors['bank_iban'], textCapitalization: TextCapitalization.characters),
            gap(),
            AppField(label: c.recipient, controller: _recipient, error: _errors['bank_recipient']),
            gap(),
            AppField(label: c.voen, controller: _voen, error: _errors['bank_voen'], keyboardType: TextInputType.number, maxLength: 10),
          ]),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(context.t.common.save, icon: Ionicons.checkmark, full: true, large: true, loading: _saving, onPressed: _saving ? null : _save),
      ],
    );
  }
}

// ---------------------------------------------------------------- Conversation oversight

String _participants(BuildContext context, Conversation? c) {
  final names = (c?.participants ?? const <User>[]).map((p) => p.name).where((n) => n.isNotEmpty).join('  ↔  ');
  return names.isEmpty ? context.t.messages.conversation : names;
}

/// Read-only oversight of member conversations (safety and disputes).
class AdminConversationsScreen extends StatelessWidget {
  const AdminConversationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.admin.conversations)),
      body: InfiniteQueryBuilder<Conversation>(
        queryKey: const ['admin', 'conversations', 'feed'],
        fetchPage: AdminApi.conversationsPage,
        refetchInterval: const Duration(seconds: 30),
        builder: (context, q) {
          if (q.loading && q.items.isEmpty) return const LoadingView();
          if (q.error != null && q.items.isEmpty) return ErrorView(message: q.errorMessage, onRetry: q.refetch);
          return adminInfiniteList<Conversation>(
            q,
            padding: const EdgeInsets.all(AppSpacing.lg),
            (c) {
              final first = (c.participants ?? const <User>[]).firstOrNull;
              return AppCard(
                onPressed: () => context.push(Routes.adminConversation(c.id)),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(children: [
                  Avatar(name: first?.name ?? '?', uri: first?.avatarUrl),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_participants(context, c),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w700, color: context.c.foreground, fontSize: AppFont.sm)),
                      if ((c.subject ?? '').isNotEmpty) MutedText(c.subject!, maxLines: 1),
                    ]),
                  ),
                  Text(c.lastMessageAt != null ? relative(c.lastMessageAt) : '', style: TextStyle(fontSize: 11, color: context.c.muted)),
                ]),
              );
            },
            SizedBox(height: 400, child: EmptyState(icon: Ionicons.chatbubblesOutline, title: t.admin.conversationsEmpty, message: t.admin.conversationsSub)),
          );
        },
      ),
    );
  }
}

class AdminConversationScreen extends StatelessWidget {
  const AdminConversationScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) {
    return QueryBuilder<Conversation>(
      queryKey: ['admin', 'conversation', id],
      fetch: () => AdminApi.conversation(id),
      builder: (context, meta) => Scaffold(
        appBar: AppBar(title: Text(_participants(context, meta.data), overflow: TextOverflow.ellipsis)),
        body: QueryBuilder<List<Message>>(
          queryKey: ['admin', 'conversation', id, 'messages'],
          fetch: () => AdminApi.conversationMessages(id),
          refetchInterval: const Duration(seconds: 20),
          builder: (context, q) {
            if (q.loading && q.data == null) return const LoadingView();
            if (q.data == null) return ErrorView(message: adminErr(context, q.error), onRetry: q.refetch);
            // The API returns newest-first; a reversed list puts newest at the bottom.
            final data = q.data!;
            return ListView.separated(
              reverse: true,
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: data.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, i) => _Bubble(message: data[i]),
            );
          },
        ),
      ),
    );
  }
}

/// Every message left-aligned with its sender: the admin is a neutral observer.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final Message message;
  @override
  Widget build(BuildContext context) {
    final m = message;
    final hasBody = m.body.isNotEmpty;
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Avatar(name: m.sender?.name, uri: m.sender?.avatarUrl, size: 28),
      const SizedBox(width: AppSpacing.sm),
      Flexible(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 13),
            decoration: BoxDecoration(
              color: context.c.card,
              border: Border.all(color: context.c.border),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.lg),
                topRight: Radius.circular(AppRadius.lg),
                bottomRight: Radius.circular(AppRadius.lg),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              if (m.sender != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(m.sender!.name, style: TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w700, color: context.c.primary)),
                ),
              if (m.attachmentUrl != null)
                Padding(
                  padding: EdgeInsets.only(bottom: hasBody ? 6 : 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: CachedNetworkImage(imageUrl: m.attachmentUrl!, width: 200, height: 200, memCacheWidth: cacheW(context, 200), fit: BoxFit.cover),
                  ),
                ),
              if (hasBody) Text(m.body, style: TextStyle(fontSize: AppFont.base, color: context.c.foreground)),
              const SizedBox(height: 3),
              Align(alignment: Alignment.centerRight, widthFactor: 1, child: Text(fmtTime(m.createdAt), style: TextStyle(fontSize: 10, color: context.c.mutedSoft))),
            ]),
          ),
        ),
      ),
    ]);
  }
}
