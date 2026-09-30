// Profile, including the admin-only panel
// that plays any farm delight on demand.

import 'dart:async';

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/shell.dart';
import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/countries.g.dart';
import '../../core/env.dart';
import '../../core/format.dart';
import '../../core/i18n/i18n_runtime.dart';
import '../../core/i18n/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/tour.dart';
import '../../data/api.dart';
import '../../data/models.g.dart' show SellerProfileCategories;
import '../../widgets/avatar_picker.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';
import '../../widgets/delights/pool.dart';
import '../../app/routes.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  /// The delight the admin demo panel is playing, and a counter to replay it.
  DelightEntry? _demo;
  int _demoRun = 0;

  void _play(DelightEntry d) => setState(() {
    _demo = d;
    _demoRun++;
  });

  bool _avatarBusy = false;
  late final _email = TextEditingController(text: ref.read(authProvider).user?.email ?? '');
  late final _name = TextEditingController(text: ref.read(authProvider).user?.name ?? '');
  late final _region = TextEditingController(text: ref.read(authProvider).user?.region ?? '');
  bool _emailBusy = false, _emailSaved = false;
  String? _emailError, _nameError, _regionError;
  final _sellerName = TextEditingController();
  final _sellerVoen = TextEditingController();
  ({String name, String voen}) _sellerOrig = (name: '', voen: '');
  List<int>? _sellerCategoryIds;
  bool _sellerBusy = false, _sellerSaved = false;
  String? _sellerError;

  @override
  void initState() {
    super.initState();
    // The user from login doesn't carry the seller profile: load it once.
    if (ref.read(authProvider).user?.isSeller ?? false) _loadSeller();
  }

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    _region.dispose();
    _sellerName.dispose();
    _sellerVoen.dispose();
    super.dispose();
  }

  Future<void> _loadSeller() async {
    try {
      final fresh = await SellerApi.get();
      if (!mounted) return;
      final name = fresh.sellerProfile?.businessName ?? '';
      final voen = fresh.sellerProfile?.voen ?? '';
      setState(() {
        _sellerName.text = name;
        _sellerVoen.text = voen;
        _sellerOrig = (name: name, voen: voen);
        _sellerCategoryIds = [for (final c in fresh.sellerProfile?.categories ?? const <SellerProfileCategories>[]) c.id];
      });
    } catch (_) {}
  }

  Future<void> _pickAvatar(String path, AvatarCrop? crop) async {
    setState(() => _avatarBusy = true);
    try {
      final up = await UploadApi.image(path, crop: crop?.rect);
      await ref.read(authProvider.notifier).updateProfile({'avatar_url': up.url});
    } catch (e) {
      if (mounted) unawaited(showAlert(context, context.t.imagePicker.uploadFailed, e is ApiError ? e.message : context.t.common.failed));
    } finally {
      if (mounted) setState(() => _avatarBusy = false);
    }
  }

  /// Saves the account card: name, region and email together.
  Future<void> _saveEmail() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _nameError = context.t.profile.nameRequired);
      return;
    }
    setState(() {
      _emailBusy = true;
      _emailError = _nameError = _regionError = null;
    });
    try {
      // Empty clears the optional ones.
      String? opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
      await ref.read(authProvider.notifier).updateProfile({'name': _name.text.trim(), 'region': opt(_region), 'email': opt(_email)});
      setState(() => _emailSaved = true);
    } on ApiError catch (e) {
      setState(() {
        _nameError = e.fieldError('name');
        _regionError = e.fieldError('region');
        _emailError = e.fieldError('email') ?? (_nameError == null && _regionError == null ? e.message : null);
      });
    } finally {
      if (mounted) setState(() => _emailBusy = false);
    }
  }

  Future<void> _saveSeller() async {
    setState(() {
      _sellerBusy = true;
      _sellerError = null;
    });
    try {
      await SellerApi.upsert({
        'business_name': _sellerName.text.trim(),
        'voen': _sellerVoen.text.trim().isEmpty ? null : _sellerVoen.text.trim(),
        // Product types are edited on web: send them back unchanged (or not at
        // all when unknown), so saving here never clears them.
        'category_ids': ?_sellerCategoryIds,
      });
      setState(() {
        _sellerOrig = (name: _sellerName.text.trim(), voen: _sellerVoen.text.trim());
        _sellerSaved = true;
      });
      // Keep the app-wide user fresh so can_sell_goods flips on at once.
      unawaited(ref.read(authProvider.notifier).refresh());
    } on ApiError catch (e) {
      setState(() => _sellerError = e.fieldError('voen') ?? e.fieldError('business_name') ?? e.message);
    } finally {
      if (mounted) setState(() => _sellerBusy = false);
    }
  }

  Future<void> _signOut() async {
    final t = context.t;
    if (await showConfirm(context, title: t.profile.signOut, message: t.profile.signOutConfirm, confirmLabel: t.profile.signOut, destructive: true)) {
      unawaited(ref.read(authProvider.notifier).signOut());
    }
  }

  Future<void> _deleteAccount() async {
    final t = context.t;
    if (!await showConfirm(
      context,
      title: t.profile.deleteAccount,
      message: t.profile.deleteAccountConfirm,
      confirmLabel: t.profile.deleteAccount,
      destructive: true,
    )) {
      return;
    }
    try {
      await AuthApi.deleteAccount();
      await ref.read(authProvider.notifier).signOut();
    } catch (e) {
      if (mounted) unawaited(showAlert(context, t.profile.deleteAccountFailed, e is ApiError ? e.message : t.common.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final auth = ref.watch(authProvider);
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();
    final isAdmin = auth.hasRole('admin');
    final locale = context.locale;
    final sellerDirty = _sellerName.text.trim() != _sellerOrig.name || _sellerVoen.text.trim() != _sellerOrig.voen;
    const gap = SizedBox(height: AppSpacing.lg);

    Widget linkCard(List<Widget> rows) => AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
      child: Column(children: rows),
    );

    return TabScaffold(
      title: t.tabs.profile,
      body: Stack(
        children: [
          ListView(
            // Built past the fold so the tour can find the language card.
            scrollCacheExtent: const ScrollCacheExtent.pixels(2000),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl),
            children: [
              // Who am I: photo, name, number (not email: the number is the account).
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Column(
                  children: [
                    AvatarPicker(uri: user.avatarUrl, name: user.name, size: 98, uploading: _avatarBusy, onPick: _pickAvatar),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      user.name,
                      style: const TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: AppColors.foreground),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    MutedText(user.phone ?? '–'),
                    if ((user.ratingCount ?? 0) > 0) ...[const SizedBox(height: AppSpacing.sm), Stars(value: user.ratingAvg, count: user.ratingCount)],
                    const SizedBox(height: AppSpacing.sm),
                    // Roles and how long they've been here, as on web.
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (final r in user.roles)
                          AppBadge(switch (r) {
                            'admin' => t.profile.roleAdmin,
                            'operator' => t.profile.roleOperator,
                            _ => t.profile.roleMember,
                          }, tone: r == 'admin' ? StatusTone.gray : StatusTone.green),
                        if (user.createdAt.isNotEmpty)
                          MutedText('${t.profile.memberSince}: ${fmtDate(user.createdAt)}', style: const TextStyle(fontSize: AppFont.xs)),
                      ],
                    ),
                  ],
                ),
              ),
              gap,
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionHeader(t.profile.account),
                    AppField(
                      label: t.profile.name,
                      placeholder: t.profile.namePlaceholder,
                      controller: _name,
                      error: _nameError,
                      required: true,
                      onChanged: (_) => setState(() {
                        _nameError = null;
                        _emailSaved = false;
                      }),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppField(
                      label: t.profile.region,
                      placeholder: t.profile.regionPlaceholder,
                      controller: _region,
                      error: _regionError,
                      onChanged: (_) => setState(() {
                        _regionError = null;
                        _emailSaved = false;
                      }),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Fixed to Azerbaijan for now, as on web.
                    InfoRow(icon: Ionicons.flagOutline, label: t.profile.country, value: _countryName(context, user.country)),
                    const SizedBox(height: AppSpacing.sm),
                    AppField(
                      label: t.auth.emailOptional,
                      hint: t.auth.emailOptionalHint,
                      placeholder: 'you@example.com',
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      controller: _email,
                      error: _emailError,
                      onChanged: (_) => setState(() {
                        _emailError = null;
                        _emailSaved = false;
                      }),
                    ),
                    if (_email.text.trim() != (user.email ?? '') || _name.text.trim() != user.name || _region.text.trim() != (user.region ?? '')) ...[
                      const SizedBox(height: AppSpacing.sm),
                      AppButton(t.common.save, onPressed: _saveEmail, loading: _emailBusy, full: true),
                    ],
                    if (_emailSaved) ...[
                      const SizedBox(height: AppSpacing.sm),
                      MutedText(t.profile.contactSaved, style: const TextStyle(color: AppColors.primary)),
                    ],
                  ],
                ),
              ),
              // Seller details: the VÖEN gates the first Goods sale.
              if (user.isSeller ?? false) ...[
                gap,
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(t.auth.sellerTitle),
                      AppField(
                        label: t.auth.businessName,
                        placeholder: 'AqroTexnika MMC',
                        controller: _sellerName,
                        onChanged: (_) => setState(() {
                          _sellerError = null;
                          _sellerSaved = false;
                        }),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppField(
                        label: t.auth.voen,
                        hint: t.auth.voenHint,
                        placeholder: '1234567890',
                        keyboardType: TextInputType.number,
                        maxLength: 10,
                        controller: _sellerVoen,
                        error: _sellerError,
                        onChanged: (v) {
                          final d = v.replaceAll(RegExp(r'\D'), '');
                          if (d != v) _sellerVoen.text = d;
                          setState(() {
                            _sellerError = null;
                            _sellerSaved = false;
                          });
                        },
                      ),
                      if (_sellerVoen.text.trim().isEmpty && !sellerDirty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        MutedText(t.auth.voenNeededToSell, style: const TextStyle(color: AppColors.amber)),
                      ],
                      if (sellerDirty && _sellerName.text.trim().isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(t.common.save, onPressed: _saveSeller, loading: _sellerBusy, full: true),
                      ],
                      if (_sellerSaved) ...[
                        const SizedBox(height: AppSpacing.sm),
                        MutedText(t.profile.contactSaved, style: const TextStyle(color: AppColors.primary)),
                      ],
                    ],
                  ),
                ),
              ],
              gap,
              // Language: big, obvious, one tap away.
              TourTarget(
                id: 'profile.language',
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(t.profile.language),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(color: AppColors.borderSoft, borderRadius: BorderRadius.circular(AppRadius.pill)),
                        child: Row(
                          children: [
                            for (final l in AppLocale.values)
                              Expanded(
                                child: Pressable(
                                  onPressed: () => ref.read(localeProvider.notifier).set(l),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 9),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: l == locale ? AppColors.card : Colors.transparent,
                                      borderRadius: BorderRadius.circular(AppRadius.pill),
                                    ),
                                    child: Text(
                                      l.label,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: AppFont.sm,
                                        color: l == locale ? AppColors.primary : AppColors.muted,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isAdmin) ...[
                gap,
                linkCard([_LinkRow(icon: Ionicons.shieldCheckmark, label: t.admin.panel, onPressed: () => context.push(Routes.admin))]),
              ],
              gap,
              TourTarget(
                id: 'profile.links',
                child: linkCard([
                  _LinkRow(icon: Ionicons.pricetags, label: t.profile.myListings, onPressed: () => context.go(Routes.myListings)),
                  _LinkRow(icon: Ionicons.map, label: t.profile.myFarms, onPressed: () => context.push(Routes.farms)),
                  _LinkRow(icon: Ionicons.construct, label: t.equipment.myEquipment, onPressed: () => context.push(Routes.equipment)),
                  _LinkRow(icon: Ionicons.card, label: t.profile.billing, onPressed: () => context.push(Routes.billing)),
                  _LinkRow(icon: Ionicons.notifications, label: t.profile.notifications, onPressed: () => context.push(Routes.notifications)),
                ]),
              ),
              gap,
              TourTarget(
                id: 'profile.support',
                child: linkCard([
                  _LinkRow(icon: Ionicons.chatbubbleEllipses, label: t.support.title, onPressed: () => context.push(Routes.support)),
                  _LinkRow(
                    icon: Ionicons.compass,
                    label: t.tour.replay,
                    onPressed: () {
                      context.go(Routes.home);
                      ref.read(tourProvider.notifier).start();
                    },
                  ),
                  _LinkRow(icon: Ionicons.documentText, label: t.legal.terms, onPressed: () => context.push(Routes.legalTerms)),
                  _LinkRow(icon: Ionicons.shieldCheckmark, label: t.legal.privacy, onPressed: () => context.push(Routes.legalPrivacy)),
                ]),
              ),
              if (isAdmin) ...[
                gap,
                linkCard([
                  _LinkRow(
                    icon: Ionicons.globe,
                    label: t.profile.openWebDashboard,
                    onPressed: () => launchUrl(Uri.parse(Env.webBase), mode: LaunchMode.externalApplication),
                  ),
                  _LinkRow(icon: Ionicons.playCircle, label: t.tour.demoReplay, onPressed: () => context.push(Routes.demoWalkthrough)),
                ]),
                gap,
                // Admin-only: play any delight on demand (same as the RN demo block).
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionHeader('Demo animations'),
                      const SizedBox(height: AppSpacing.sm),
                      LayoutBuilder(
                        builder: (context, c) {
                          final w = (c.maxWidth - AppSpacing.sm) / 2;
                          return Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              for (final d in kDelightPool)
                                SizedBox(
                                  width: w,
                                  child: AppButton(d.name, variant: ButtonVariant.outline, small: true, full: true, onPressed: () => _play(d)),
                                ),
                              SizedBox(
                                width: w,
                                child: AppButton(
                                  'Random',
                                  variant: ButtonVariant.outline,
                                  small: true,
                                  full: true,
                                  onPressed: () => _play(kDelightPool[math.Random().nextInt(kDelightPool.length)]),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
              gap,
              // Sign out: unmissable red row.
              Pressable(
                onPressed: _signOut,
                pressedOpacity: 0.7,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(color: AppColors.dangerSoft, borderRadius: BorderRadius.circular(AppRadius.xl), boxShadow: AppShadow.card),
                  child: Row(
                    children: [
                      const Icon(Ionicons.logOutOutline, size: 22, color: AppColors.danger),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          t.profile.signOut,
                          style: const TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w700, color: AppColors.danger),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              gap,
              // Danger zone: account deletion must be discoverable in-app.
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.danger),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      t.profile.dangerZone.toUpperCase(),
                      style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w800, color: AppColors.danger, letterSpacing: 0.5),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    MutedText(t.profile.deleteAccountConfirm),
                    const SizedBox(height: AppSpacing.sm),
                    Pressable(
                      onPressed: _deleteAccount,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                        decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(AppRadius.lg)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Ionicons.trashOutline, size: 18, color: Colors.white),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              t.profile.deleteAccount,
                              style: const TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              gap,
              MutedText(t.profile.version, textAlign: TextAlign.center),
            ],
          ),
          if (_demo case final d?)
            Positioned.fill(
              child: KeyedSubtree(
                key: ValueKey(_demoRun),
                child: d.build(
                  onDone: () {
                    if (mounted) setState(() => _demo = null);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.icon, required this.label, required this.onPressed});
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    pressedOpacity: 0.6,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(AppRadius.lg)),
            child: Icon(icon, size: 19, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: AppFont.md, color: AppColors.foreground, fontWeight: FontWeight.w600),
            ),
          ),
          const Icon(Ionicons.chevronForward, size: 18, color: AppColors.mutedSoft),
        ],
      ),
    ),
  );
}

/// The account's country in the app language (Azerbaijan when unset).
String _countryName(BuildContext context, String? code) {
  final c = (code ?? 'az').toUpperCase();
  final list = kCountriesByLocale[context.locale] ?? kCountriesByLocale[AppLocale.az]!;
  return list.where((e) => e.code == c).firstOrNull?.name ?? c;
}
