// Create / edit a listing. Four steps:
// 1) what (type + category), 2) photos, video, name, 3) price (or auction
// terms + condition report), 4) city + confirm. Editing: dots are tappable.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/cities.dart';
import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/catalog.dart';
import '../../data/models.g.dart';
import '../../widgets/category_picker.dart';
import '../../widgets/city_picker.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/media_fields.dart';
import '../../widgets/stepper.dart';
import '../../widgets/ui.dart';
import '../../widgets/when_picker.dart';
import '../../widgets/delights/celebrate.dart';

const _priceUnits = ['per_hour', 'per_day', 'per_hectare', 'per_trip', 'per_item', 'per_kg'];
const _presetUnits = ['kq', 'ton', 'litr', 'ədəd', 'kisə'];
const _durations = [3, 5, 7, 10, 14];
const _grades = ['reparable', 'parts', 'scrap'];
const _components = ['engine', 'transmission', 'hydraulics', 'undercarriage', 'cab_electrics', 'tyres'];
const _ratings = ['works', 'repair', 'broken', 'unknown'];

String _digits(String v) => v.replaceAll(RegExp(r'[^0-9]'), '');

/// A selectable pill (active = solid primary).
class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, required this.active, required this.onPressed, this.small = false, this.icon});
  final String label;
  final bool active;
  final VoidCallback? onPressed;
  final bool small;

  /// Optional leading icon (e.g. a filter pill).
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Pressable(
        onPressed: onPressed,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: small ? 6 : 8, horizontal: small ? 12 : 16),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.card,
            border: Border.all(color: active ? AppColors.primary : AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[
              Icon(icon, size: small ? 13 : 15, color: active ? Colors.white : AppColors.muted),
              const SizedBox(width: 5),
            ],
            Text(label,
                style: TextStyle(color: active ? Colors.white : AppColors.foreground, fontWeight: FontWeight.w600, fontSize: small ? AppFont.xs : AppFont.sm)),
          ]),
        ),
      );
}

/// A tappable option card (radio-like), used for type / sale mode / grade.
class OptionCard extends StatelessWidget {
  const OptionCard({super.key, required this.title, this.hint, required this.active, required this.onPressed, this.radio = false, this.enabled = true});
  final String title;
  final String? hint;
  final bool active, radio, enabled;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Pressable(
          onPressed: enabled ? onPressed : null,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: active ? AppColors.primarySoft : AppColors.card,
              border: Border.all(color: active ? AppColors.primary : AppColors.border, width: 1.5),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: AppFont.base, color: active ? AppColors.primary : AppColors.foreground)),
                  if (hint != null) ...[const SizedBox(height: 2), Text(hint!, style: const TextStyle(fontSize: AppFont.xs, color: AppColors.muted))],
                ]),
              ),
              if (radio)
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? AppColors.primary : Colors.transparent,
                    border: Border.all(color: active ? AppColors.primary : AppColors.border, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: active ? Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)) : null,
                ),
            ]),
          ),
        ),
      );
}

class NewListingScreen extends ConsumerStatefulWidget {
  const NewListingScreen({super.key, this.editingId, this.mode});
  final int? editingId;

  /// "auction" lands on the goods shelf with auction preselected.
  final String? mode;

  @override
  ConsumerState<NewListingScreen> createState() => _NewListingScreenState();
}

const _openSales = <String, Object?>{'status': 'open', 'per_page': 20};

/// Default start when the seller opts to schedule: tomorrow at 10:00.
DateTime _defaultAuctionStart() {
  final d = DateTime.now().add(const Duration(days: 1));
  return DateTime(d.year, d.month, d.day, 10);
}

class _NewListingScreenState extends ConsumerState<NewListingScreen> {
  int _step = 1;
  late String _type = widget.mode == 'auction' ? 'goods' : 'rental';
  late String _saleMode = widget.mode == 'auction' ? 'auction' : 'fixed';
  final _startingPrice = TextEditingController();
  final _reservePrice = TextEditingController();
  final _buyNowPrice = TextEditingController();
  int _durationDays = 7;
  String _lotGrade = 'reparable';
  int? _eventId;
  // Null: the auction starts once approved.
  DateTime? _scheduledAt;
  final _serial = TextEditingController();
  final _hours = TextEditingController();
  final _year = TextEditingController();
  final _maintenance = TextEditingController();
  Map<String, String> _condition = {};

  int? _categoryId;
  final _title = TextEditingController();
  final _description = TextEditingController();
  List<String> _photos = [];
  String? _video;
  final _price = TextEditingController();
  String _priceUnit = 'per_day';
  final _unit = TextEditingController();
  bool _unitOther = false;
  final _quantity = TextEditingController();
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _hp = TextEditingController();
  CityChoice? _city;

  Map<String, String> _errors = {};
  bool _saving = false, _prefilled = false, _guessed = false, _auctionLocked = false;

  bool get _isEditing => widget.editingId != null;
  bool get _isGoods => _type == 'goods';
  bool get _isAuction => _isGoods && _saleMode == 'auction';

  @override
  void initState() {
    super.initState();
    if (_isEditing) _prefill();
  }

  @override
  void dispose() {
    for (final c in [_startingPrice, _reservePrice, _buyNowPrice, _serial, _hours, _year, _maintenance, _title, _description, _price, _unit, _quantity, _make, _model, _hp]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _prefill() async {
    try {
      final l = await queryClient.fetch(Qk.providerListing(widget.editingId!), () => ProviderApi.get(widget.editingId!));
      if (!mounted || _prefilled) return;
      _prefilled = true;
      final a = l.attributes;
      setState(() {
        _type = l.type;
        _categoryId = l.categoryId;
        _title.text = l.title;
        _description.text = l.description ?? '';
        _photos = l.photos.isNotEmpty ? [...l.photos] : (l.photoUrl != null ? [l.photoUrl!] : []);
        _video = l.videoUrl;
        _price.text = l.price != null ? _n(l.price!) : '';
        if (l.priceUnit != null) _priceUnit = l.priceUnit!;
        if (l.unit != null) {
          _unit.text = l.unit!;
          _unitOther = !_presetUnits.contains(l.unit);
        }
        _quantity.text = l.quantityAvailable != null ? _n(l.quantityAvailable!) : '';
        if (l.location.city != null) {
          // An existing pin is the seller's, not ours to move.
          _city = CityChoice(
            slug: l.location.city!,
            lat: l.location.lat ?? 0,
            lng: l.location.lng ?? 0,
            exact: l.location.lat != null && l.location.lng != null,
          );
        }
        _saleMode = l.saleMode ?? 'fixed';
        if (l.lotGrade != null) _lotGrade = l.lotGrade!;
        _auctionLocked = const ['scheduled', 'live', 'sold', 'reserve_not_met'].contains(l.auction?.status);
        if (l.auction != null) {
          _startingPrice.text = _n(l.auction!.startingPrice);
          _reservePrice.text = l.auction!.reservePrice != null ? _n(l.auction!.reservePrice!) : '';
          _buyNowPrice.text = l.auction!.buyNowPrice != null ? _n(l.auction!.buyNowPrice!) : '';
          if (l.auction!.durationDays > 0) _durationDays = l.auction!.durationDays;
          if (l.auction!.scheduledStartAt case final at?) _scheduledAt = DateTime.tryParse(at)?.toLocal();
        }
        String? s(String k) => a[k] == null ? null : '${a[k]}';
        _make.text = s('make') ?? '';
        _model.text = s('model') ?? '';
        _hp.text = s('horsepower') ?? '';
        _serial.text = s('serial_number') ?? '';
        _hours.text = s('hours') ?? '';
        _year.text = s('year') ?? '';
        _maintenance.text = s('maintenance_history') ?? '';
        if (a['condition'] is Map) _condition = (a['condition'] as Map).map((k, v) => MapEntry('$k', '$v'));
      });
    } catch (_) {}
  }

  static String _n(num n) => n == n.roundToDouble() ? n.round().toString() : n.toString();

  void _pickType(String next) => setState(() {
        _type = next;
        _categoryId = null;
        _priceUnit = next == 'goods' ? 'per_item' : 'per_day';
        if (next != 'goods') _saleMode = 'fixed';
      });

  Future<void> _submit(List<City> cities, Category? selected) async {
    final t = context.t;
    final attributes = <String, dynamic>{};
    if (_isAuction) {
      if (_make.text.trim().isNotEmpty) attributes['make'] = _make.text.trim();
      if (_model.text.trim().isNotEmpty) attributes['model'] = _model.text.trim();
      if (_year.text.isNotEmpty) attributes['year'] = int.tryParse(_year.text);
      if (_hours.text.isNotEmpty) attributes['hours'] = int.tryParse(_hours.text);
      if (_serial.text.trim().isNotEmpty) attributes['serial_number'] = _serial.text.trim();
      if (_maintenance.text.trim().isNotEmpty) attributes['maintenance_history'] = _maintenance.text.trim();
      final rated = {for (final e in _condition.entries) if (e.value.isNotEmpty) e.key: e.value};
      if (rated.isNotEmpty) attributes['condition'] = rated;
    }
    if (!_isGoods) {
      if (_make.text.trim().isNotEmpty) attributes['make'] = _make.text.trim();
      if (_model.text.trim().isNotEmpty) attributes['model'] = _model.text.trim();
      if (_hp.text.isNotEmpty) attributes['horsepower'] = int.tryParse(_hp.text);
    }
    final cityEntry = cities.where((c) => c.slug == _city?.slug).firstOrNull;
    final c = _city;
    final body = <String, dynamic>{
      'type': _type,
      'sale_mode': _saleMode,
      'lot_grade': _isAuction ? _lotGrade : null,
      'auction': _isAuction
          ? {
              'starting_price': int.tryParse(_startingPrice.text),
              'reserve_price': _reservePrice.text.isEmpty ? null : int.tryParse(_reservePrice.text),
              'buy_now_price': _buyNowPrice.text.isEmpty ? null : int.tryParse(_buyNowPrice.text),
              'event_id': _eventId,
              'duration_days': _eventId != null ? null : _durationDays,
              // A sale sets its own times; otherwise an optional start time.
              'scheduled_start_at': _eventId != null ? null : _scheduledAt?.toUtc().toIso8601String(),
            }
          : null,
      'category_id': _categoryId,
      'title': _title.text.trim(),
      'description': _description.text.trim().isEmpty ? null : _description.text.trim(),
      'status': 'available',
      // A lot has no asking price: the auction row carries the numbers.
      'price': _isAuction ? null : double.tryParse(_price.text.replaceAll(',', '.')),
      'price_unit': _isAuction ? null : (selected?.defaultPriceUnit ?? _priceUnit),
      'currency': 'AZN',
      'unit': _isGoods ? (_unit.text.trim().isEmpty ? null : _unit.text.trim()) : null,
      'quantity_available': _isGoods && _quantity.text.isNotEmpty ? double.tryParse(_quantity.text.replaceAll(',', '.')) : null,
      'city': c?.slug,
      // Goods stay unpinned so a "nearby" search keeps showing them.
      'current_lat': _isGoods || c == null ? null : (c.exact ? c.lat : (cityEntry?.lat ?? c.lat)),
      'current_lng': _isGoods || c == null ? null : (c.exact ? c.lng : (cityEntry?.lng ?? c.lng)),
      'service_radius_km': _isGoods ? null : 100,
      'photo_urls': _photos,
      'video_url': _video,
      'attributes': attributes,
    };
    setState(() => _saving = true);
    try {
      if (_isEditing) {
        await ProviderApi.update(widget.editingId!, body);
      } else {
        await ProviderApi.create(body);
        celebrate(Wins.listingPublished);
      }
      queryClient.invalidate(Qk.providerListings);
      if (_isEditing) queryClient.invalidate(Qk.providerListing(widget.editingId!));
      if (!mounted) return;
      await showAlert(context, _isEditing ? t.newListing.updatedTitle : t.newListing.submittedTitle,
          _isEditing ? t.newListing.updatedBody : t.newListing.submittedBody);
      if (mounted) context.pop();
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() => _errors = e.errors != null ? {for (final en in e.errors!.entries) en.key: en.value.first} : {'title': e.message});
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _next(List<City> cities, Category? selected) {
    final t = context.t;
    setState(() => _errors = {});
    switch (_step) {
      case 1:
        if (_categoryId == null) return setState(() => _errors = {'category_id': t.newListing.pickCategory});
        return setState(() => _step = 2);
      case 2:
        if (_title.text.trim().isEmpty) return setState(() => _errors = {'title': t.common.required_});
        return setState(() => _step = 3);
      case 3:
        final sp = int.tryParse(_startingPrice.text) ?? 0;
        if (_isAuction && sp == 0) return setState(() => _errors = {'starting_price': t.common.required_});
        if (_isAuction && _reservePrice.text.isNotEmpty && (int.tryParse(_reservePrice.text) ?? 0) < sp) {
          return setState(() => _errors = {'reserve_price': t.auction.formReserveHint});
        }
        return setState(() => _step = 4);
    }
    // Final submit: re-check earlier steps in case of jumps.
    if (_categoryId == null) {
      return setState(() {
        _step = 1;
        _errors = {'category_id': t.newListing.pickCategory};
      });
    }
    if (_title.text.trim().isEmpty) {
      return setState(() {
        _step = 2;
        _errors = {'title': t.common.required_};
      });
    }
    if (_city == null) return setState(() => _errors = {'city': t.newListing.cityPick});
    _submit(cities, selected);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cities = ref.watch(citiesProvider).value ?? const <City>[];
    // A new listing starts in the seller's own region when we recognise it.
    if (!_isEditing && !_guessed && _city == null && cities.isNotEmpty) {
      _guessed = true;
      final g = guessCity(cities, ref.read(authProvider).user?.region);
      if (g != null) _city = CityChoice(slug: g.slug, lat: g.lat, lng: g.lng, exact: false);
    }
    return QueryBuilder<List<Category>>(
      queryKey: Qk.categories(_type),
      fetch: () => CatalogApi.categories(_type),
      builder: (context, cq) {
        final cats = cq.data ?? const <Category>[];
        final path = categoryPath(cats, _categoryId);
        final selected = path.isEmpty ? null : path.last;
        return Scaffold(
          appBar: AppBar(title: Text(_isEditing ? t.newListing.editNavTitle : t.nav.newListing)),
          body: Column(children: [
            StepDots(step: _step, total: 4, onJump: _isEditing ? (s) => setState(() => _step = s) : null),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
                child: KeyedSubtree(key: ValueKey(_step), child: _pane(context, cats, path, selected, cities)),
              ),
            ),
            WizardBar(
              onBack: _step > 1 ? () => setState(() {
                    _errors = {};
                    _step = (_step - 1).clamp(1, 4);
                  }) : null,
              nextLabel: _step < 4 ? t.common.continue_ : (_isEditing ? t.newListing.saveChanges : t.newListing.createListing),
              nextIcon: _step < 4 ? Ionicons.chevronForward : Ionicons.checkmark,
              nextDisabled: (_step == 1 && _categoryId == null) || (_step == 4 && _city == null),
              nextLoading: _saving,
              onNext: () => _next(cities, selected),
            ),
          ]),
        );
      },
    );
  }

  Widget _card(List<Widget> children) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: AppSpacing.md), children[i]],
        ]),
      );

  Widget _label(String s) => Text(s, style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600, color: AppColors.foreground));

  Widget _two(Widget a, Widget b) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: a),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: b),
      ]);

  Widget _pane(BuildContext context, List<Category> cats, List<Category> path, Category? selected, List<City> cities) {
    final t = context.t;
    switch (_step) {
      case 1:
        final types = [
          ('rental', t.newListing.rentalLabel, t.newListing.rentalHint),
          ('service', t.newListing.serviceLabel, t.newListing.serviceHint),
          ('goods', t.newListing.goodsLabel, t.newListing.goodsHint),
        ];
        return StepPane(children: [
          StepTitle(t.newListing.whatAreYouListing),
          Column(children: [
            for (final ty in types) ...[
              OptionCard(title: ty.$2, hint: ty.$3, radio: true, active: _type == ty.$1, onPressed: () => _pickType(ty.$1)),
              const SizedBox(height: AppSpacing.sm),
            ],
          ]),
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SectionHeader(t.newListing.category),
            CategoryPicker(
              categories: cats,
              selectedId: _categoryId,
              onPick: (c, _) => setState(() {
                _categoryId = c.id;
                _errors = {};
                _step = 2;
              }),
            ),
            if (_errors['category_id'] != null)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(_errors['category_id']!, style: const TextStyle(color: AppColors.danger, fontSize: AppFont.xs))),
          ]),
        ]);
      case 2:
        return StepPane(children: [
          StepTitle(t.newListing.details),
          _card([
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _label(t.newListing.photos),
              const SizedBox(height: 6),
              ImagesField(value: _photos, onChange: (v) => setState(() => _photos = v)),
            ]),
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _label(t.video.sectionTitle),
              const SizedBox(height: 6),
              VideoField(value: _video, onChange: (v) => setState(() => _video = v)),
            ]),
            AppField(
              label: t.newListing.title,
              placeholder: _isGoods ? t.newListing.titlePlaceholderGoods : t.newListing.titlePlaceholderEquip,
              controller: _title,
              error: _errors['title'],
              required: true,
            ),
            AppField(label: t.newListing.description, placeholder: t.newListing.descriptionPlaceholder, controller: _description, maxLines: 5, minLines: 3),
          ]),
        ]);
      case 3:
        return StepPane(children: [
          StepTitle(_isAuction ? t.auction.saleAuction : t.newListing.priceAzn),
          if (_isGoods)
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _label(t.auction.saleMode),
              const SizedBox(height: AppSpacing.sm),
              Row(children: [
                Expanded(child: OptionCard(title: t.auction.saleFixed, active: _saleMode == 'fixed', enabled: !_auctionLocked, onPressed: () => setState(() => _saleMode = 'fixed'))),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OptionCard(
                      title: t.auction.saleAuction,
                      hint: t.auction.saleAuctionHint,
                      active: _saleMode == 'auction',
                      enabled: !_auctionLocked,
                      onPressed: () => setState(() => _saleMode = 'auction')),
                ),
              ]),
              if (_auctionLocked) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(t.auction.formLocked, style: const TextStyle(color: AppColors.danger, fontSize: AppFont.xs)),
              ],
            ]),
          if (_isAuction)
            _card([
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _label(t.auction.grade),
                for (final g in _grades) ...[
                  const SizedBox(height: AppSpacing.sm),
                  OptionCard(
                    title: t.tr('auction.grade${g[0].toUpperCase()}${g.substring(1)}'),
                    hint: t.tr('auction.grade${g[0].toUpperCase()}${g.substring(1)}Hint'),
                    active: _lotGrade == g,
                    onPressed: () => setState(() => _lotGrade = g),
                  ),
                ],
              ]),
              AppField(label: t.auction.formStartingPrice, placeholder: '300', keyboardType: TextInputType.number, controller: _startingPrice,
                  onChanged: (v) => _clean(_startingPrice, v), error: _errors['starting_price'], required: true),
              AppField(label: t.auction.formReservePrice, placeholder: t.common.optional, keyboardType: TextInputType.number, controller: _reservePrice,
                  onChanged: (v) => _clean(_reservePrice, v), hint: t.auction.formReserveHint, error: _errors['reserve_price']),
              AppField(label: t.auction.buyNowPrice, placeholder: t.common.optional, keyboardType: TextInputType.number, controller: _buyNowPrice,
                  onChanged: (v) => _clean(_buyNowPrice, v), hint: t.auction.buyNowHint),
              // A dated sale, when any are open: its lots share its schedule.
              QueryBuilder<ApiPage<AuctionEvent>>(
                queryKey: Qk.auctionEvents(_openSales),
                fetch: () => AuctionEventApi.list(_openSales),
                staleTime: const Duration(minutes: 1),
                builder: (context, sq) {
                  final sales = sq.data?.data ?? const <AuctionEvent>[];
                  if (sales.isEmpty) return const SizedBox.shrink();
                  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _label(t.auction.saleTitle),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
                      Pill(t.auction.formOwnTiming, active: _eventId == null, onPressed: () => setState(() => _eventId = null)),
                      for (final sale in sales) Pill(sale.title, active: _eventId == sale.id, onPressed: () => setState(() => _eventId = sale.id)),
                    ]),
                    if (_eventId != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      MutedText(t.auction.closesInOrder),
                    ],
                  ]);
                },
              ),
              if (_eventId == null) ...[
                Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _label(t.auction.formDuration),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
                    for (final d in _durations) Pill(t.auction.formDays(n: d), active: _durationDays == d, onPressed: () => setState(() => _durationDays = d)),
                  ]),
                ]),
                Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _label(t.auction.formScheduledStart),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
                    Pill(t.auction.formAfterApproval, active: _scheduledAt == null, onPressed: () => setState(() => _scheduledAt = null)),
                    Pill(t.auction.formPickTime,
                        active: _scheduledAt != null,
                        onPressed: () => setState(() => _scheduledAt ??= _defaultAuctionStart())),
                  ]),
                  if (_scheduledAt != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    // The server allows up to 30 days ahead.
                    WhenPicker(
                      value: _scheduledAt!,
                      max: DateTime.now().add(const Duration(days: 30)),
                      onChange: (d) => setState(() => _scheduledAt = d),
                    ),
                  ],
                  if (_errors['auction.scheduled_start_at'] case final err?) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(err, style: const TextStyle(color: AppColors.danger, fontSize: AppFont.xs)),
                  ],
                ]),
              ],
              MutedText(t.auction.formCommission),
              if (_eventId == null && _scheduledAt == null) MutedText(t.auction.formStartsAfterApproval),
            ]),
          if (_isAuction)
            _card([
              SectionHeader(t.auction.machine),
              _two(AppField(label: t.auction.make, placeholder: 'MTZ Belarus', controller: _make), AppField(label: t.auction.model, placeholder: '1221.3', controller: _model)),
              _two(
                AppField(label: t.auction.year, placeholder: '2016', keyboardType: TextInputType.number, controller: _year, onChanged: (v) => _clean(_year, v)),
                AppField(label: t.auction.hours, placeholder: '6200', keyboardType: TextInputType.number, controller: _hours, onChanged: (v) => _clean(_hours, v)),
              ),
              AppField(label: t.auction.serialNumber, placeholder: t.common.optional, controller: _serial),
              AppField(label: t.auction.maintenance, placeholder: t.common.optional, controller: _maintenance, maxLines: 5, minLines: 3),
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _label(t.auction.condition),
                for (final comp in _components) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(t.tr('auction.component${comp.split('_').map((p) => p[0].toUpperCase() + p.substring(1)).join()}'),
                      style: const TextStyle(fontSize: AppFont.xs, color: AppColors.muted)),
                  const SizedBox(height: 6),
                  Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
                    for (final r in _ratings)
                      Pill(
                        t.tr('auction.rating${r[0].toUpperCase()}${r.substring(1)}'),
                        small: true,
                        active: _condition[comp] == r,
                        onPressed: () => setState(() => _condition = {..._condition, comp: _condition[comp] == r ? '' : r}),
                      ),
                  ]),
                ],
              ]),
            ]),
          if (!_isAuction)
            _card([
              AppField(label: t.newListing.price, placeholder: t.newListing.pricePlaceholder, keyboardType: const TextInputType.numberWithOptions(decimal: true), controller: _price),
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _label(t.newListing.unit),
                const SizedBox(height: AppSpacing.sm),
                Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
                  for (final u in _priceUnits)
                    Pill(t.tr('priceUnitOption.$u'), small: true, active: _priceUnit == u, onPressed: () => setState(() => _priceUnit = u)),
                ]),
              ]),
            ]),
          if (_isGoods)
            _card([
              SectionHeader(_isAuction ? t.auction.lotQuantity : t.newListing.stock),
              AppField(label: t.newListing.quantityAvailable, placeholder: '100', keyboardType: const TextInputType.numberWithOptions(decimal: true), controller: _quantity),
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _label(t.newListing.unit),
                const SizedBox(height: AppSpacing.sm),
                Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
                  for (final u in _presetUnits)
                    Pill(u, active: !_unitOther && _unit.text == u, onPressed: () => setState(() {
                          _unitOther = false;
                          _unit.text = u;
                        })),
                  Pill(t.newListing.unitOther, active: _unitOther, onPressed: () => setState(() {
                        _unitOther = true;
                        _unit.text = '';
                      })),
                ]),
                if (_unitOther) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppField(placeholder: t.newListing.unitPlaceholder, controller: _unit, autofocus: true),
                ],
              ]),
            ]),
          if (!_isGoods)
            _card([
              SectionHeader(t.newListing.specs),
              _two(AppField(label: t.newListing.make, placeholder: 'John Deere', controller: _make), AppField(label: t.newListing.model, placeholder: '6155M', controller: _model)),
              AppField(label: t.newListing.horsepower, placeholder: '155', keyboardType: TextInputType.number, controller: _hp),
            ]),
        ]);
      default:
        final cityEntry = cities.where((c) => c.slug == _city?.slug).firstOrNull;
        final unitLabel = priceUnitLabel(selected?.defaultPriceUnit ?? _priceUnit);
        final price = double.tryParse(_price.text.replaceAll(',', '.'));
        return StepPane(children: [
          StepTitle(t.book.stepConfirm),
          CityPicker(
            label: _isGoods ? t.newListing.goodsCityLabel : t.newListing.cityLabel,
            value: _city?.slug,
            exact: _city?.exact ?? false,
            onChange: (c) => setState(() {
              _city = c;
              _errors.remove('city');
            }),
            error: _errors['city'],
          ),
          AppCard(
            child: Column(children: [
              SummaryRow(icon: Ionicons.pricetags, label: t.newListing.title, value: _title.text.isEmpty ? '–' : _title.text),
              if (path.isNotEmpty) SummaryRow(icon: Ionicons.albums, label: t.newListing.category, value: path.map((c) => categoryName(c.name, c.slug)).join(' › ')),
              if (_isAuction) ...[
                SummaryRow(icon: Icons.gavel, label: t.auction.saleMode, value: t.auction.saleAuction),
                SummaryRow(icon: Ionicons.build, label: t.auction.grade, value: t.tr('auction.grade${_lotGrade[0].toUpperCase()}${_lotGrade.substring(1)}')),
                SummaryRow(icon: Ionicons.cash, label: t.auction.startingPrice, value: _startingPrice.text.isEmpty ? '–' : fmtMoney(int.tryParse(_startingPrice.text))),
                if (_reservePrice.text.isNotEmpty) SummaryRow(icon: Ionicons.lockClosed, label: t.auction.reservePrice, value: fmtMoney(int.tryParse(_reservePrice.text))),
                if (_buyNowPrice.text.isNotEmpty) SummaryRow(icon: Ionicons.flash, label: t.auction.buyNowPrice, value: fmtMoney(int.tryParse(_buyNowPrice.text))),
                if (_eventId == null) SummaryRow(icon: Ionicons.time, label: t.auction.formDuration, value: t.auction.formDays(n: _durationDays)),
                if (_eventId == null && _scheduledAt != null)
                  SummaryRow(icon: Ionicons.calendar, label: t.auction.formScheduledStart, value: fmtWhenSummary(_scheduledAt!)),
              ] else
                SummaryRow(icon: Ionicons.cash, label: t.newListing.price, value: price != null ? '${fmtMoney(price)} $unitLabel' : '–'),
              if (_isGoods && _quantity.text.isNotEmpty)
                SummaryRow(icon: Ionicons.cube, label: t.newListing.quantityAvailable, value: '${_quantity.text}${_unit.text.isNotEmpty ? ' ${_unit.text}' : ''}'),
              SummaryRow(
                icon: Ionicons.location,
                label: _isGoods ? t.newListing.goodsCityLabel : t.newListing.cityLabel,
                value: cityEntry != null ? cityName(cityEntry, context.locale) : '–',
              ),
            ]),
          ),
        ]);
    }
  }

  void _clean(TextEditingController c, String v) {
    final d = _digits(v);
    if (d != v) c.value = TextEditingValue(text: d, selection: TextSelection.collapsed(offset: d.length));
  }
}
