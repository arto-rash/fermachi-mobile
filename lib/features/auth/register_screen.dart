// Sign-up wizard. The steps are dynamic:
// the role step decides whether the farming and/or seller panes appear. The
// account is created only at the end; photo, seller profile and farm follow
// in the background (all non-fatal).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../../widgets/mdi_icons.g.dart';

import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/format.dart';
import '../../core/geo.dart';
import '../../core/i18n/locale.dart';
import '../../core/onboarding.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../core/tour.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/avatar_picker.dart';
import '../../widgets/icons.dart';
import '../../widgets/map_picker.dart';
import '../../widgets/otp_field.dart';
import '../../widgets/phone_field.dart';
import '../../widgets/stepper.dart';
import '../../widgets/ui.dart';
import '../../app/routes.dart';

/// A glyph per top-level Goods category (they carry none of their own).
const _goodsIcon = {
  'seed': 'seed-outline',
  'fertilizer': 'bucket-outline',
  'feed': 'corn',
  'produce': 'food-apple-outline',
  'livestock': 'cow',
  'plant-protection': 'spray',
};

enum _Step { credentials, otp, role, farming, seller, photo, location }

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  int _step = 1;

  // Credentials. The phone is the identity; email can be added later.
  final _name = TextEditingController();
  String _phone = '';
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _accepted = false;
  String? _avatarPath;
  AvatarCrop? _avatarCrop;

  // SMS code; the token proves the number is theirs.
  String _code = '';
  String? _otpToken;
  int _resendIn = 60;
  bool _verifying = false;

  // Role.
  bool _farmer = false, _seller = false, _owner = false, _operator = false;
  final Set<int> _picked = {};

  // Seller.
  final _businessName = TextEditingController();
  final _voen = TextEditingController();
  final Set<int> _productCats = {};

  // Location.
  double _centerLat = kDefaultLat, _centerLng = kDefaultLng;
  PointResult? _point;
  String? _region;
  bool _locating = false, _locatedOnce = false;
  String _lastGeocoded = '';

  bool _submitting = false, _checking = false;
  Map<String, String> _errors = {};
  String? _topError;

  @override
  void dispose() {
    for (final c in [_name, _password, _confirm, _businessName, _voen]) {
      c.dispose();
    }
    super.dispose();
  }

  List<_Step> get _steps => [_Step.credentials, _Step.otp, _Step.role, if (_farmer) _Step.farming, if (_seller) _Step.seller, _Step.photo, _Step.location];

  _Step get _key => _steps[(_step.clamp(1, _steps.length)) - 1];

  void _setStep(int s) {
    setState(() => _step = s);
    if (_key == _Step.location && !_locatedOnce) _autoLocate();
  }

  Future<void> _autoLocate() async {
    _locatedOnce = true;
    setState(() => _locating = true);
    try {
      final loc = await getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _centerLat = loc.lat;
        _centerLng = loc.lng;
        if (loc.fromDevice) _point = PointResult(loc.lat, loc.lng);
      });
      if (loc.fromDevice) unawaited(_geocode());
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  /// Best-effort friendly region for the chosen point.
  Future<void> _geocode() async {
    final p = _point;
    if (p == null) return;
    final key = '${p.lat.toStringAsFixed(4)},${p.lng.toStringAsFixed(4)}';
    if (key == _lastGeocoded) return;
    // The point moved: never keep a stale region while the lookup runs.
    if (_lastGeocoded.isNotEmpty) setState(() => _region = null);
    _lastGeocoded = key;
    final r = await reverseGeocodeRegion(p.lat, p.lng, context.locale.name);
    if (mounted && r != null && key == _lastGeocoded) setState(() => _region = r);
  }

  bool _validateStep1() {
    final t = context.t;
    final next = <String, String>{};
    if (_name.text.trim().isEmpty) next['name'] = t.common.required;
    if (_phone.trim().isEmpty) next['phone'] = t.common.required;
    if (_password.text.length < 8) next['password'] = t.auth.minPassword;
    if (_password.text != _confirm.text) next['password_confirmation'] = t.auth.passwordsDontMatch;
    if (!_accepted) next['accept'] = t.legal.mustAccept;
    setState(() => _errors = next);
    return next.isEmpty;
  }

  Map<String, String> _mapErrors(ApiError e) => {for (final en in (e.errors ?? {}).entries) en.key: en.value.first};

  /// Also the step-1 gate: a taken number is refused here (no SMS sent).
  Future<bool> _sendCode() async {
    setState(() => _checking = true);
    try {
      final r = await AuthApi.requestOtp(_phone, 'register');
      setState(() => _resendIn = r.resendIn);
      return true;
    } on ApiError catch (e) {
      setState(() {
        if (e.errors != null) {
          _errors = {..._errors, ..._mapErrors(e)};
          _topError = e.fieldError('phone');
        } else {
          _topError = e.message;
        }
      });
      return false;
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _verify(String entered) async {
    setState(() {
      _verifying = true;
      _errors.remove('code');
    });
    try {
      _otpToken = await AuthApi.verifyOtp(_phone, entered, 'register');
      _setStep(3); // OTP is always 2, so role is always 3.
    } on ApiError catch (e) {
      setState(() {
        _code = '';
        _errors['code'] = e.fieldError('code') ?? e.message;
      });
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _next() async {
    final t = context.t;
    setState(() => _topError = null);
    switch (_key) {
      case _Step.credentials:
        if (!_validateStep1()) return;
        if (await _sendCode()) _setStep(2);
      case _Step.otp:
        if (_code.length == 6) await _verify(_code);
      case _Step.role:
        if (!_farmer && !_seller && !_owner && !_operator) return setState(() => _errors['role'] = t.auth.rolePickOne);
        setState(() => _errors.remove('role'));
        _setStep(_step + 1);
      case _Step.seller:
        if (_businessName.text.trim().isEmpty) return setState(() => _errors['business_name'] = t.common.required);
        setState(() => _errors.remove('business_name'));
        _setStep(_step + 1);
      default:
        if (_step < _steps.length) {
          _setStep(_step + 1);
        } else {
          unawaited(_finish(true));
        }
    }
  }

  void _back() {
    setState(() => _topError = null);
    if (_step == 1) {
      context.canPop() ? context.pop() : context.go(Routes.login);
    } else if (_key == _Step.otp) {
      // Editing the number voids the code sent to the old one.
      setState(() {
        _code = '';
        _errors.remove('code');
      });
      _setStep(1);
    } else {
      _setStep(_step - 1);
    }
  }

  Future<void> _finish(bool withFarm) async {
    if (_otpToken == null) return _setStep(2);
    final t = context.t;
    final locale = context.locale.name;
    setState(() {
      _submitting = true;
      _topError = null;
    });
    final auth = ref.read(authProvider.notifier);
    try {
      await auth.signUp({
        'name': _name.text.trim(),
        'phone': _phone,
        'otp_token': _otpToken,
        'password': _password.text,
        'password_confirmation': _confirm.text,
        'country': 'az',
        'locale': locale,
        'is_farmer': _farmer,
        'is_seller': _seller,
        // Owner and operator finish their setup (company, licence) from Profile.
        'is_tractor_owner': _owner,
        'is_operator': _operator,
        if (_point != null) 'home_lat': _point!.lat,
        if (_point != null) 'home_lng': _point!.lng,
        'accept_terms': true,
      });
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      if (e.errors != null) {
        final mapped = _mapErrors(e);
        setState(() {
          _errors = mapped;
          _topError = e.message;
          if (mapped.containsKey('otp_token')) {
            _otpToken = null;
            _code = '';
          }
        });
        // An expired/spent token only needs the number proven again.
        _setStep(mapped.containsKey('otp_token') ? 2 : 1);
      } else {
        setState(() => _topError = e.message);
        _setStep(1);
      }
      return;
    }
    // Account created; the router takes over. Arm the first-run experience,
    // except for a tractor owner or operator: the router sends them to their
    // setup, and the tour starts once they leave it.
    if (!_owner && !_operator) ref.read(tourProvider.notifier).beginWelcome(replayIntro: !introSeenThisSession);
    final farmName = t.auth.farmNameAuto(name: _name.text.trim());
    if (_avatarPath != null) {
      try {
        final up = await UploadApi.image(_avatarPath!, crop: _avatarCrop?.rect);
        await auth.updateProfile({'avatar_url': up.url});
      } catch (_) {}
    }
    if (_seller && _businessName.text.trim().isNotEmpty) {
      try {
        await SellerApi.upsert({
          'business_name': _businessName.text.trim(),
          'voen': _voen.text.trim().isEmpty ? null : _voen.text.trim(),
          'category_ids': _productCats.toList(),
        });
      } catch (_) {}
    }
    if (withFarm && _farmer && _point != null) {
      try {
        await FarmApi.create({'name': farmName, 'latitude': _point!.lat, 'longitude': _point!.lng, 'region': ?_region, 'sector_ids': _picked.toList()});
        queryClient.invalidate(Qk.farms);
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final top = MediaQuery.paddingOf(context).top;
    final titles = {
      _Step.credentials: (t.auth.createYourAccount, t.auth.registerIntro),
      _Step.otp: (t.auth.otpTitle, t.auth.otpSentTo(phone: _phone)),
      _Step.role: (t.auth.roleTitle, t.auth.roleHint),
      _Step.farming: (t.auth.sectorsTitle, t.auth.sectorsHint),
      _Step.seller: (t.auth.sellerTitle, t.auth.sellerHint),
      _Step.photo: (t.auth.photoTitle, t.auth.photoHint),
      _Step.location: (t.auth.locationTitle, t.auth.locationHint),
    };
    final (title, subtitle) = titles[_key]!;
    final canSkip = _key == _Step.photo || _key == _Step.location;
    final total = _steps.length;

    return Scaffold(
      backgroundColor: context.c.background,
      body: Column(
        children: [
          // Green header: back + skip + step title (light status-bar icons).
          AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(AppSpacing.xl, top + AppSpacing.md, AppSpacing.xl, AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.primary, // brand green header, both appearances
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Pressable(
                        onPressed: _back,
                        semanticLabel: t.common.back,
                        child: Row(
                          children: [
                            Icon(Ionicons.chevronBack, size: 20, color: Colors.white.withValues(alpha: 0.9)),
                            const SizedBox(width: 4),
                            Text(
                              t.common.back,
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: AppFont.sm),
                            ),
                          ],
                        ),
                      ),
                      if (canSkip)
                        Pressable(
                          onPressed: _submitting ? null : () => _finish(false),
                          child: Text(
                            t.onboarding.skip,
                            style: const TextStyle(color: Colors.white, fontSize: AppFont.sm, fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    title,
                    style: const TextStyle(fontSize: AppFont.xxl, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.4),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: AppFont.sm, color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ],
              ),
            ),
          ),
          StepDots(step: _step, total: total),
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
              child: KeyedSubtree(key: ValueKey(_key), child: _pane(context)),
            ),
          ),
          WizardBar(
            nextLabel: _key == _Step.otp
                ? t.auth.otpConfirm
                : _step < total
                ? t.common.kContinue
                : t.auth.createAccount,
            nextIcon: _step < total ? Ionicons.chevronForward : Ionicons.checkmark,
            nextLoading: _submitting || _checking || _verifying,
            onNext: _next,
          ),
        ],
      ),
    );
  }

  Widget _card(List<Widget> children, {double gap = AppSpacing.md}) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      color: context.c.card,
      border: Border.all(color: context.c.border),
      borderRadius: BorderRadius.circular(AppRadius.xl),
      boxShadow: AppShadow.raised,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(height: gap), children[i]],
      ],
    ),
  );

  Widget _pane(BuildContext context) {
    final t = context.t;
    switch (_key) {
      case _Step.credentials:
        return StepPane(
          children: [
            _card([
              AppField(
                label: t.auth.fullName,
                placeholder: 'Aysel Məmmədova',
                controller: _name,
                error: _errors['name'],
                required: true,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                textInputAction: TextInputAction.next,
              ),
              PhoneField(label: t.auth.phone, value: _phone, onChangeE164: (v) => _phone = v, error: _errors['phone']),
              MutedText(t.auth.phoneHint, style: const TextStyle(fontSize: AppFont.xs)),
              AppField(
                label: t.auth.password,
                placeholder: '••••••••',
                obscure: true,
                controller: _password,
                error: _errors['password'],
                required: true,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.next,
              ),
              AppField(
                label: t.auth.confirmPassword,
                placeholder: '••••••••',
                obscure: true,
                controller: _confirm,
                error: _errors['password_confirmation'],
                required: true,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
              ),
              // Explicit, required consent; the links open the documents.
              // Announced as a checkbox with its state.
              Semantics(
                checked: _accepted,
                child: Pressable(
                  onPressed: () => setState(() => _accepted = !_accepted),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Icon(
                          _accepted ? Ionicons.checkbox : Ionicons.squareOutline,
                          size: 22,
                          color: _accepted ? context.c.primary : (_errors['accept'] != null ? context.c.danger : context.c.muted),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: _consentText(context)),
                    ],
                  ),
                ),
              ),
              if (_errors['accept'] != null)
                Text(
                  _errors['accept']!,
                  style: TextStyle(color: context.c.danger, fontSize: AppFont.xs),
                ),
              if (_topError != null)
                Text(
                  _topError!,
                  style: TextStyle(color: context.c.danger, fontSize: AppFont.sm),
                ),
            ]),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                MutedText(t.auth.alreadyHaveAccount),
                const SizedBox(width: 4),
                TextLink(t.auth.signIn, onPressed: () => context.go(Routes.login)),
              ],
            ),
          ],
        );
      case _Step.otp:
        return StepPane(
          children: [
            const SizedBox(height: 0),
            _card(gap: AppSpacing.lg, [
              OtpField(value: _code, onChange: (v) => setState(() => _code = v), error: _errors['code'], onComplete: _verify),
              ResendTimer(
                seconds: _resendIn,
                onResend: () async {
                  setState(() {
                    _code = '';
                    _errors.remove('code');
                  });
                  await _sendCode();
                },
              ),
              if (_topError != null)
                Text(
                  _topError!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.c.danger, fontSize: AppFont.sm),
                ),
            ]),
            TextLink(t.auth.otpWrongNumber, bold: false, onPressed: _back),
          ],
        );
      case _Step.role:
        return StepPane(
          children: [
            _RoleCard(
              icon: mdi('sprout', MdiIcons.leaf),
              title: t.auth.roleFarmer,
              desc: t.auth.roleFarmerDesc,
              on: _farmer,
              onPressed: () => setState(() => _farmer = !_farmer),
            ),
            _RoleCard(
              icon: MdiIcons.storefrontOutline,
              title: t.auth.roleSupplier,
              desc: t.auth.roleSupplierDesc,
              on: _seller,
              onPressed: () => setState(() => _seller = !_seller),
            ),
            _RoleCard(
              icon: mdi('tractor', MdiIcons.tractorVariant),
              title: t.auth.roleOwner,
              desc: t.auth.roleOwnerDesc,
              on: _owner,
              onPressed: () => setState(() => _owner = !_owner),
            ),
            _RoleCard(
              icon: mdi('steering', MdiIcons.cog),
              title: t.auth.roleOperator,
              desc: t.auth.roleOperatorDesc,
              on: _operator,
              onPressed: () => setState(() => _operator = !_operator),
            ),
            if (_errors['role'] != null)
              Text(
                _errors['role']!,
                style: TextStyle(color: context.c.danger, fontSize: AppFont.sm),
              ),
          ],
        );
      case _Step.farming:
        return StepPane(
          children: [
            QueryBuilder<List<Sector>>(
              queryKey: const ['sectors'],
              fetch: SectorApi.list,
              builder: (context, q) => q.loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                      child: Center(child: AppSpinner()),
                    )
                  : _TileGrid(
                      children: [
                        for (final s in q.data ?? const <Sector>[])
                          _PickTile(
                            on: _picked.contains(s.id),
                            icon: mdi(s.icon, MdiIcons.leaf),
                            label: sectorName(s.name, s.slug),
                            onPressed: () => setState(() => _picked.contains(s.id) ? _picked.remove(s.id) : _picked.add(s.id)),
                          ),
                      ],
                    ),
            ),
          ],
        );
      case _Step.seller:
        return StepPane(
          children: [
            _card([
              AppField(label: t.auth.businessName, placeholder: 'AqroTexnika MMC', controller: _businessName, error: _errors['business_name'], required: true),
              AppField(
                label: t.auth.voen,
                placeholder: '1234567890',
                keyboardType: TextInputType.number,
                controller: _voen,
                maxLength: 10,
                error: _errors['voen'],
                onChanged: (v) {
                  final d = v.replaceAll(RegExp(r'\D'), '');
                  if (d != v) _voen.text = d;
                },
              ),
              MutedText(t.auth.voenHint, style: const TextStyle(fontSize: AppFont.xs)),
            ]),
            Text(
              t.auth.productTypes,
              style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: context.c.foreground),
            ),
            QueryBuilder<List<Category>>(
              queryKey: const ['categories', 'goods'],
              fetch: () => CatalogApi.categories('goods'),
              builder: (context, q) => q.loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                      child: Center(child: AppSpinner()),
                    )
                  : _TileGrid(
                      children: [
                        for (final c in q.data ?? const <Category>[])
                          _PickTile(
                            on: _productCats.contains(c.id),
                            icon: mdi(_goodsIcon[c.slug] ?? 'package-variant-closed'),
                            label: c.name,
                            onPressed: () => setState(() => _productCats.contains(c.id) ? _productCats.remove(c.id) : _productCats.add(c.id)),
                          ),
                      ],
                    ),
            ),
          ],
        );
      case _Step.photo:
        return StepPane(
          children: [
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: AvatarPicker(
                localPath: _avatarPath,
                crop: _avatarCrop,
                name: _name.text,
                size: 132,
                onPick: (p, c) => setState(() {
                  _avatarPath = p;
                  _avatarCrop = c;
                }),
              ),
            ),
            Center(child: MutedText(t.imagePicker.addPhoto)),
          ],
        );
      case _Step.location:
        return StepPane(
          children: [
            if (_locating)
              Row(
                children: [
                  const SizedBox(width: 16, height: 16, child: AppSpinner(strokeWidth: 2)),
                  const SizedBox(width: AppSpacing.sm),
                  MutedText(t.auth.locating),
                ],
              ),
            MapPicker(
              mode: MapMode.point,
              centerLat: _centerLat,
              centerLng: _centerLng,
              initialPoint: _point,
              onPoint: (p) {
                setState(() => _point = p);
                _geocode();
              },
            ),
            if (_point != null) MutedText('${t.map.locationSelected}: ${_point!.lat.toStringAsFixed(4)}, ${_point!.lng.toStringAsFixed(4)}'),
            if (_region != null) MutedText('${t.farms.region}: $_region'),
            if (_topError != null)
              Text(
                _topError!,
                style: TextStyle(color: context.c.danger, fontSize: AppFont.sm),
              ),
          ],
        );
    }
  }

  Widget _consentText(BuildContext context) {
    final t = context.t;
    final link = TextStyle(color: context.c.primary, fontWeight: FontWeight.w600, decoration: TextDecoration.underline);
    return Text.rich(
      TextSpan(
        style: TextStyle(fontSize: AppFont.xs, color: context.c.muted, height: 18 / 12),
        children: [
          if (t.legal.acceptPrefix.isNotEmpty) TextSpan(text: '${t.legal.acceptPrefix} '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Semantics(
              link: true,
              child: GestureDetector(
                onTap: () => context.push(Routes.legalTerms),
                child: Text(t.legal.terms, style: link.copyWith(fontSize: AppFont.xs)),
              ),
            ),
          ),
          TextSpan(text: ' ${t.legal.agreeAnd} '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Semantics(
              link: true,
              child: GestureDetector(
                onTap: () => context.push(Routes.legalPrivacy),
                child: Text(t.legal.privacy, style: link.copyWith(fontSize: AppFont.xs)),
              ),
            ),
          ),
          TextSpan(text: t.legal.acceptSuffix),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.icon, required this.title, required this.desc, required this.on, required this.onPressed});
  final IconData icon;
  final String title, desc;
  final bool on;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    selected: on,
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.c.card,
        border: Border.all(color: on ? context.c.primary : context.c.border, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: on ? AppShadow.card : null,
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: on ? context.c.primary : context.c.primarySoft, shape: BoxShape.circle),
            child: Icon(icon, size: 30, color: on ? context.c.primaryForeground : context.c.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800, color: context.c.foreground),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(fontSize: AppFont.sm, color: context.c.muted),
                ),
              ],
            ),
          ),
          Icon(on ? Ionicons.checkmarkCircle : Ionicons.ellipseOutline, size: 26, color: on ? context.c.primary : context.c.border),
        ],
      ),
    ),
  );
}

/// Two tiles per row (RN flexBasis 46% + flexGrow).
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = (c.maxWidth - AppSpacing.sm) / 2;
      return Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [for (final ch in children) SizedBox(width: w, child: ch)],
      );
    },
  );
}

class _PickTile extends StatelessWidget {
  const _PickTile({required this.on, required this.icon, required this.label, required this.onPressed});
  final bool on;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: context.c.card,
        border: Border.all(color: on ? context.c.primary : context.c.border, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: on ? AppShadow.card : null,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(color: on ? context.c.primary : context.c.primarySoft, shape: BoxShape.circle),
                child: Icon(icon, size: 28, color: on ? context.c.primaryForeground : context.c.primary),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: context.c.foreground),
              ),
            ],
          ),
          if (on)
            Positioned(
              top: -8,
              right: -4,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(color: context.c.primary, shape: BoxShape.circle),
                child: Icon(Ionicons.checkmark, size: 14, color: context.c.primaryForeground),
              ),
            ),
        ],
      ),
    ),
  );
}
