// Place an order. Two flows: book an existing listing
// (3 steps: pick, details, confirm) or post an open request (category,
// where & when, confirm).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/api/api_error.dart';
import '../../core/auth.dart';
import '../../core/format.dart';
import '../../core/geo.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/catalog.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import '../../widgets/map_picker.dart';
import '../../widgets/stepper.dart';
import '../../widgets/ui.dart';
import '../../widgets/when_picker.dart';
import '../../widgets/delights/celebrate.dart';

/// Tomorrow at 08:00.
DateTime _defaultWhen() {
  final d = DateTime.now().add(const Duration(days: 1));
  return DateTime(d.year, d.month, d.day, 8);
}

String _n(num n) => n == n.roundToDouble() ? n.round().toString() : n.toString();
double? _parse(String s) => double.tryParse(s.replaceAll(',', '.'));

String _firstError(ApiError e) => e.errors?.values.firstOrNull?.firstOrNull ?? e.message;

class BookScreen extends ConsumerStatefulWidget {
  const BookScreen({super.key, this.listingId, this.mode});
  final int? listingId;
  final String? mode;
  @override
  ConsumerState<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends ConsumerState<BookScreen> {
  late bool _request = widget.mode == 'request';

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final scaffold = (Widget body) => Scaffold(appBar: AppBar(title: Text(t.nav.placeAnOrder)), body: body);
    // Admins browse but don't order (also enforced server-side).
    if (ref.watch(authProvider).hasRole('admin')) {
      return scaffold(Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Text(t.book.adminBrowseOnly, textAlign: TextAlign.center, style: const TextStyle(fontSize: AppFont.base, color: AppColors.muted)),
        ),
      ));
    }
    if (widget.listingId != null) return scaffold(_BookListing(presetId: widget.listingId));
    return scaffold(Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
        child: _ModeToggle(request: _request, onChange: (r) => setState(() => _request = r)),
      ),
      Expanded(child: _request ? const _PostRequest() : const _BookListing(presetId: null)),
    ]));
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.request, required this.onChange});
  final bool request;
  final ValueChanged<bool> onChange;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget item(bool value, String label, IconData icon) {
      final active = request == value;
      return Expanded(
        child: Pressable(
          onPressed: () => onChange(value),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
              color: active ? AppColors.card : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 16, color: active ? AppColors.primary : AppColors.muted),
              const SizedBox(width: 6),
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: AppFont.sm, color: active ? AppColors.primary : AppColors.muted)),
              ),
            ]),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.borderSoft, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(children: [
        item(false, t.book.modeBookListing, Ionicons.pricetagOutline),
        item(true, t.book.modePostRequest, Ionicons.megaphoneOutline),
      ]),
    );
  }
}

/// A selectable row with a radio (farms, delivery options).
class _SelectRow extends StatelessWidget {
  const _SelectRow({required this.active, required this.title, required this.subtitle, required this.icon, required this.onPressed});
  final bool active;
  final String title, subtitle;
  final IconData icon;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => Pressable(
        onPressed: onPressed,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.card,
            border: Border.all(color: active ? AppColors.primary : AppColors.border, width: 1.5),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(children: [
            Icon(icon, size: 20, color: active ? AppColors.primary : AppColors.muted),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w600, color: AppColors.foreground)),
                Text(subtitle, style: const TextStyle(fontSize: AppFont.xs, color: AppColors.muted)),
              ]),
            ),
            Icon(active ? Ionicons.radioButtonOn : Ionicons.radioButtonOff, size: 20, color: active ? AppColors.primary : AppColors.mutedSoft),
          ]),
        ),
      );
}

String _farmSubtitle(Farm f, BuildContext context) {
  final t = context.t;
  return [
    if (f.sizeHectares != null) '${_n(f.sizeHectares!)} ${t.common.ha}',
    f.region ?? f.address ?? t.book.locationSet,
  ].join(' · ');
}

Widget _farmList(BuildContext context, List<Farm> farms, int? selected, ValueChanged<int> onPick) {
  final t = context.t;
  if (farms.isEmpty) {
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        BodyText(t.book.noFarmsYet, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: AppSpacing.md),
        AppButton(t.book.addAFarm, icon: Ionicons.add, variant: ButtonVariant.outline, onPressed: () => context.push('/farm/new')),
      ]),
    );
  }
  return Column(children: [
    for (final f in farms) ...[
      _SelectRow(active: selected == f.id, title: f.name, subtitle: _farmSubtitle(f, context), icon: Ionicons.mapOutline, onPressed: () => onPick(f.id)),
      const SizedBox(height: AppSpacing.sm),
    ],
  ]);
}

// ---------------------------------------------------------------- Book a listing
class _BookListing extends StatefulWidget {
  const _BookListing({required this.presetId});
  final int? presetId;
  @override
  State<_BookListing> createState() => _BookListingState();
}

class _BookListingState extends State<_BookListing> {
  late final int _firstStep = widget.presetId != null ? 2 : 1;
  late int _step = _firstStep;
  late int? _pickedId = widget.presetId;
  String _search = '';
  int? _pickCategoryId;
  int? _farmId;
  DateTime _when = _defaultWhen();
  final _quantity = TextEditingController(text: '1');
  final _hectares = TextEditingController();
  final _hours = TextEditingController(text: '4');
  // Farm or a pin on the map; null until chosen (pin when there are no farms).
  bool? _usePointPref;
  PointResult? _point;
  String _delivery = 'pickup';
  final _notes = TextEditingController();
  String? _error;
  bool _saving = false;
  bool _prefilledHa = false;

  @override
  void dispose() {
    _quantity.dispose();
    _hectares.dispose();
    _hours.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return QueryBuilder<List<Farm>>(
      queryKey: Qk.farms,
      fetch: FarmApi.list,
      builder: (context, fq) => QueryBuilder<Listing>(
        queryKey: Qk.listing(widget.presetId ?? -1),
        fetch: () => DiscoveryApi.get(widget.presetId!),
        enabled: widget.presetId != null,
        builder: (context, pq) => QueryBuilder<ApiPage<Listing>>(
          queryKey: Qk.listings(const {'per_page': 50}),
          fetch: () => DiscoveryApi.search(const {'per_page': 50}),
          enabled: widget.presetId == null,
          builder: (context, bq) => QueryBuilder<List<Category>>(
            queryKey: Qk.categories(),
            fetch: () => CatalogApi.categories(),
            enabled: widget.presetId == null,
            builder: (context, cq) {
              if ((widget.presetId != null && pq.loading) || fq.loading) return const LoadingView();
              final farms = fq.data ?? const <Farm>[];
              final browse = bq.data?.data ?? const <Listing>[];
              final listing = pq.data ?? browse.where((l) => l.id == _pickedId).firstOrNull;
              final isGoods = listing?.type == 'goods';
              final farmId = _farmId ?? farms.firstOrNull?.id;
              final farm = farms.where((f) => f.id == farmId).firstOrNull;
              // Services and rentals need a place, as does seller delivery: a farm
              // or a pin on the map.
              final needsFarm = listing != null && (!isGoods || _delivery == 'seller_delivery');
              final usePoint = _usePointPref ?? farms.isEmpty;
              final isHourly = !isGoods && listing?.priceUnit == 'per_hour';
              // The farm knows its area: prefill so the estimate uses real hectares.
              if (!_prefilledHa && farm?.sizeHectares != null && _hectares.text.isEmpty) {
                _prefilledHa = true;
                _hectares.text = _n(farm!.sizeHectares!);
              }
              final hectaresPrefilled = farm?.sizeHectares != null && _hectares.text == _n(farm!.sizeHectares!);
              double? estimate;
              if (listing?.price != null) {
                final p = listing!.price!;
                if (isGoods) {
                  final q = _parse(_quantity.text) ?? 0;
                  estimate = q > 0 ? p * q : null;
                } else if (listing.priceUnit == 'per_hectare') {
                  final ha = _parse(_hectares.text) ?? 0;
                  estimate = ha > 0 ? p * ha : null;
                } else if (isHourly) {
                  final h = int.tryParse(_hours.text) ?? 0;
                  estimate = h > 0 ? p * h : null;
                } else {
                  estimate = p;
                }
              }

              String? validate() {
                if (listing == null) return t.book.pickListingFirst;
                if (isGoods && !((_parse(_quantity.text) ?? 0) > 0)) return t.book.enterQuantity;
                if (isHourly) {
                  final h = int.tryParse(_hours.text) ?? 0;
                  if (h < 1 || h > 240) return t.book.enterHours;
                }
                if (needsFarm) {
                  if (usePoint && _point == null) return t.book.pickLocationFirst;
                  if (!usePoint && farmId == null) return t.book.addFarmFirst;
                }
                return null;
              }

              Future<void> submit() async {
                setState(() => _saving = true);
                try {
                  final b = await BookingApi.create({
                    'listing_id': listing!.id,
                    // The place: a farm, or a pin (seller delivery needs one too).
                    'farm_id': needsFarm && !usePoint ? farmId : null,
                    'location_lat': needsFarm && usePoint ? _point?.lat : null,
                    'location_lng': needsFarm && usePoint ? _point?.lng : null,
                    'scheduled_for': isGoods ? null : _when.toUtc().toIso8601String(),
                    'quantity': isGoods ? (_parse(_quantity.text) ?? 1) : null,
                    'delivery_method': isGoods ? _delivery : null,
                    'estimated_hectares': !isGoods && _hectares.text.isNotEmpty ? _parse(_hectares.text) : null,
                    'estimated_hours': isHourly ? int.tryParse(_hours.text) : null,
                    'notes': _notes.text.isEmpty ? null : _notes.text,
                  });
                  queryClient.invalidate(const ['bookings']);
                  celebrate(Wins.orderPlaced);
                  if (context.mounted) context.pushReplacement('/booking/${b.id}');
                } on ApiError catch (e) {
                  setState(() => _error = _firstError(e));
                } catch (_) {
                  setState(() => _error = t.book.couldNotPlaceOrder);
                } finally {
                  if (mounted) setState(() => _saving = false);
                }
              }

              void next() {
                setState(() => _error = null);
                if (_step == 1) {
                  if (listing == null) return setState(() => _error = t.book.pickListingFirst);
                  return setState(() => _step = 2);
                }
                final problem = validate();
                if (problem != null) return setState(() => _error = problem);
                if (_step == 2) return setState(() => _step = 3);
                submit();
              }

              Widget pane;
              if (_step == 1) {
                // Listings attach to leaf categories: a root chip matches its subtree.
                Set<int>? subtree;
                if (_pickCategoryId != null) {
                  final node = flattenCategories(cq.data ?? const []).where((e) => e.node.id == _pickCategoryId).firstOrNull?.node;
                  subtree = node == null ? {_pickCategoryId!} : flattenCategories([node]).map((e) => e.node.id).toSet();
                }
                final q = _search.trim().toLowerCase();
                final results = browse
                    .where((l) =>
                        // Imported listings are referral-only: never bookable.
                        l.isExternal != true &&
                        (subtree == null || (l.category != null && subtree.contains(l.category!.id))) &&
                        (q.isEmpty || l.title.toLowerCase().contains(q)))
                    .toList();
                pane = StepPane(children: [
                  StepTitle(t.book.whatDoYouNeed),
                  TextField(onChanged: (v) => setState(() => _search = v), decoration: fieldDecoration(hint: t.discover.searchPlaceholder)),
                  SizedBox(
                    height: 36,
                    child: ListView(scrollDirection: Axis.horizontal, children: [
                      _Chip(t.common.all, active: _pickCategoryId == null, onPressed: () => setState(() => _pickCategoryId = null)),
                      for (final c in cq.data ?? const <Category>[])
                        _Chip(categoryName(c.name, c.slug), active: _pickCategoryId == c.id, onPressed: () => setState(() => _pickCategoryId = c.id)),
                    ]),
                  ),
                  if (bq.loading)
                    const SizedBox(height: 120, child: LoadingView())
                  else if (results.isEmpty)
                    AppCard(child: BodyText(t.book.noListingsAvailable, style: const TextStyle(color: AppColors.muted)))
                  else
                    Column(children: [
                      for (final l in results) ...[
                        ListingCard(
                          listing: l,
                          selected: _pickedId == l.id,
                          onPressed: () => setState(() {
                            _pickedId = l.id;
                            _error = null;
                            _step = 2;
                          }),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ]),
                ]);
              } else if (_step == 2 && listing != null) {
                pane = StepPane(children: [
                  StepTitle(t.book.stepDetails),
                  _SelectedListing(listing: listing),
                  if (isGoods) ...[
                    AppField(
                      label: '${t.book.quantity}${listing.unit != null ? ' (${listing.unit})' : ''}',
                      placeholder: t.book.quantityPlaceholder,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      controller: _quantity,
                      onChanged: (_) => setState(() {}),
                      hint: listing.quantityAvailable != null ? '${_n(listing.quantityAvailable!)} ${t.book.available}' : null,
                    ),
                    Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      SectionHeader(t.booking.delivery),
                      _SelectRow(
                          active: _delivery == 'pickup',
                          title: t.booking.deliveryPickup,
                          subtitle: t.booking.deliveryFreePickup,
                          icon: Ionicons.walkOutline,
                          onPressed: () => setState(() => _delivery = 'pickup')),
                      const SizedBox(height: AppSpacing.sm),
                      _SelectRow(
                          active: _delivery == 'seller_delivery',
                          title: t.booking.deliverySeller,
                          subtitle: t.booking.deliveryFee,
                          icon: Ionicons.carOutline,
                          onPressed: () => setState(() => _delivery = 'seller_delivery')),
                      const SizedBox(height: AppSpacing.sm),
                      Opacity(
                        opacity: 0.45,
                        child: _SelectRow(
                            active: false,
                            title: '${t.booking.deliveryPlatform} · ${t.booking.comingSoon}',
                            subtitle: 'Fermachi',
                            icon: Ionicons.cubeOutline,
                            onPressed: null),
                      ),
                    ]),
                  ] else ...[
                    Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      SectionHeader(t.book.when),
                      WhenPicker(value: _when, onChange: (d) => setState(() => _when = d)),
                    ]),
                    if (listing.priceUnit == 'per_hectare')
                      AppField(
                        label: t.book.estimatedSize,
                        placeholder: t.book.estimatedSizePlaceholder,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        controller: _hectares,
                        onChanged: (_) => setState(() {}),
                        hint: hectaresPrefilled ? t.book.farmSizePrefilled : t.book.estimatedSizeHint,
                      ),
                    if (isHourly)
                      AppField(
                        label: t.book.estHours,
                        placeholder: '4',
                        keyboardType: TextInputType.number,
                        controller: _hours,
                        onChanged: (_) => setState(() {}),
                      ),
                  ],
                  if (needsFarm)
                    Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      SectionHeader(t.book.locationLabel),
                      Row(children: [
                        _LocChip(active: !usePoint, icon: Ionicons.mapOutline, label: t.book.useMyFarm, onPressed: () => setState(() => _usePointPref = false)),
                        const SizedBox(width: AppSpacing.sm),
                        _LocChip(active: usePoint, icon: Ionicons.locationOutline, label: t.book.dropPin, onPressed: () => setState(() => _usePointPref = true)),
                      ]),
                      const SizedBox(height: AppSpacing.sm),
                      if (!usePoint)
                        _farmList(context, farms, farmId, (id) => setState(() => _farmId = id))
                      else ...[
                        MutedText(t.map.pickLocationHint),
                        const SizedBox(height: AppSpacing.sm),
                        MapPicker(
                          mode: MapMode.point,
                          centerLat: farms.firstOrNull?.latitude ?? kDefaultLat,
                          centerLng: farms.firstOrNull?.longitude ?? kDefaultLng,
                          initialPoint: _point,
                          height: 300,
                          onPoint: (p) => setState(() => _point = p),
                        ),
                        if (_point != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          MutedText('${t.map.locationSelected}: ${_point!.lat.toStringAsFixed(4)}, ${_point!.lng.toStringAsFixed(4)}'),
                        ],
                      ],
                    ]),
                ]);
              } else if (listing != null) {
                pane = StepPane(children: [
                  StepTitle(t.book.stepConfirm),
                  AppCard(
                    child: Column(children: [
                      SummaryRow(icon: Ionicons.pricetag, label: isGoods ? t.book.ordering : t.book.requesting, value: listing.title),
                      if (isGoods) ...[
                        SummaryRow(icon: Ionicons.cube, label: t.book.quantity, value: '${_quantity.text}${listing.unit != null ? ' ${listing.unit}' : ''}'),
                        SummaryRow(icon: Ionicons.car, label: t.booking.delivery, value: _delivery == 'pickup' ? t.booking.deliveryPickup : t.booking.deliverySeller),
                        if (_delivery == 'seller_delivery' && !usePoint && farm != null) SummaryRow(icon: Ionicons.map, label: t.book.farm, value: farm.name),
                        if (_delivery == 'seller_delivery' && usePoint && _point != null) SummaryRow(icon: Ionicons.location, label: t.book.locationLabel, value: '${_point!.lat.toStringAsFixed(4)}, ${_point!.lng.toStringAsFixed(4)}'),
                      ] else ...[
                        if (!usePoint && farm != null) SummaryRow(icon: Ionicons.map, label: t.book.farm, value: farm.name),
                        if (usePoint && _point != null) SummaryRow(icon: Ionicons.location, label: t.book.locationLabel, value: '${_point!.lat.toStringAsFixed(4)}, ${_point!.lng.toStringAsFixed(4)}'),
                        SummaryRow(icon: Ionicons.calendar, label: t.book.when, value: fmtWhenSummary(_when)),
                        if (listing.priceUnit == 'per_hectare' && _hectares.text.isNotEmpty)
                          SummaryRow(icon: Ionicons.resize, label: t.book.estimatedSize, value: '${_hectares.text} ${t.common.ha}'),
                        if (isHourly) SummaryRow(icon: Ionicons.time, label: t.book.estHours, value: _hours.text),
                      ],
                    ]),
                  ),
                  if (estimate != null)
                    AppCard(
                      color: AppColors.primarySoft,
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            MutedText(t.book.estimatedTotal),
                            Text(fmtMoney(estimate, listing.currency),
                                style: const TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w800, color: AppColors.primary)),
                          ]),
                        ),
                        const Icon(Ionicons.cashOutline, size: 28, color: AppColors.primary),
                      ]),
                    ),
                  AppField(label: t.book.notesForProvider, placeholder: t.book.notesPlaceholder, controller: _notes, maxLines: 5, minLines: 3),
                ]);
              } else {
                pane = const LoadingView();
              }

              return Column(children: [
                StepDots(step: _step, total: 3),
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      KeyedSubtree(key: ValueKey(_step), child: pane),
                      if (_error != null) ...[
                        const SizedBox(height: AppSpacing.lg),
                        Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: AppFont.sm)),
                      ],
                    ]),
                  ),
                ),
                WizardBar(
                  onBack: _step > _firstStep ? () => setState(() {
                        _error = null;
                        _step--;
                      }) : null,
                  nextLabel: _step < 3 ? t.common.continue_ : (isGoods ? t.book.placeOrder : t.book.sendRequest),
                  nextIcon: _step < 3 ? Ionicons.chevronForward : (isGoods ? Ionicons.cart : Ionicons.paperPlane),
                  nextDisabled: _step == 1 && listing == null,
                  nextLoading: _saving,
                  onNext: next,
                ),
              ]);
            },
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, {required this.active, required this.onPressed});
  final String label;
  final bool active;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: AppSpacing.sm),
        child: Pressable(
          onPressed: onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 14),
            decoration: BoxDecoration(
              color: active ? AppColors.primary : AppColors.card,
              border: Border.all(color: active ? AppColors.primary : AppColors.border),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(label, style: TextStyle(color: active ? Colors.white : AppColors.foreground, fontWeight: FontWeight.w600, fontSize: AppFont.sm)),
          ),
        ),
      );
}

class _SelectedListing extends StatelessWidget {
  const _SelectedListing({required this.listing});
  final Listing listing;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AppCard(
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
          child: const Icon(Ionicons.pricetag, size: 20, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            MutedText(listing.type == 'goods' ? t.book.ordering : t.book.requesting),
            Text(listing.title, style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: AppColors.foreground)),
          ]),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Open request
class _PostRequest extends StatefulWidget {
  const _PostRequest();
  @override
  State<_PostRequest> createState() => _PostRequestState();
}

class _PostRequestState extends State<_PostRequest> {
  int _step = 1;
  int? _categoryId;
  bool _usePoint = false;
  int? _farmId;
  PointResult? _point;
  DateTime _when = _defaultWhen();
  final _quantity = TextEditingController(text: '1');
  final _notes = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _quantity.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return QueryBuilder<List<Category>>(
      queryKey: Qk.categories(),
      fetch: () => CatalogApi.categories(),
      builder: (context, cq) => QueryBuilder<List<Farm>>(
        queryKey: Qk.farms,
        fetch: FarmApi.list,
        builder: (context, fq) {
          if (cq.loading || fq.loading) return const LoadingView();
          final cats = cq.data ?? const <Category>[];
          final farms = fq.data ?? const <Farm>[];
          final category = cats.where((c) => c.id == _categoryId).firstOrNull;
          final isGoods = category?.type == 'goods';
          final farmId = _farmId ?? farms.firstOrNull?.id;
          final farm = farms.where((f) => f.id == farmId).firstOrNull;
          final centerLat = farms.firstOrNull?.latitude ?? kDefaultLat;
          final centerLng = farms.firstOrNull?.longitude ?? kDefaultLng;

          String? validatePlace() {
            if (!_usePoint && farmId == null) return t.book.pickLocationFirst;
            if (_usePoint && _point == null) return t.book.pickLocationFirst;
            if (isGoods && !((_parse(_quantity.text) ?? 0) > 0)) return t.book.enterQuantity;
            return null;
          }

          Future<void> submit() async {
            setState(() => _saving = true);
            try {
              final b = await BookingApi.create({
                'category_id': _categoryId,
                'farm_id': _usePoint ? null : farmId,
                'location_lat': _usePoint ? _point?.lat : null,
                'location_lng': _usePoint ? _point?.lng : null,
                'scheduled_for': isGoods ? null : _when.toUtc().toIso8601String(),
                'quantity': isGoods ? (_parse(_quantity.text) ?? 1) : null,
                'notes': _notes.text.isEmpty ? null : _notes.text,
              });
              queryClient.invalidate(const ['bookings']);
              queryClient.invalidate(const ['open-requests']);
              celebrate(Wins.orderPlaced);
              if (context.mounted) context.pushReplacement('/booking/${b.id}');
            } on ApiError catch (e) {
              setState(() => _error = _firstError(e));
            } catch (_) {
              setState(() => _error = t.book.couldNotPostRequest);
            } finally {
              if (mounted) setState(() => _saving = false);
            }
          }

          void next() {
            setState(() => _error = null);
            if (_step == 1) {
              if (_categoryId == null) return setState(() => _error = t.book.pickCategoryFirst);
              return setState(() => _step = 2);
            }
            final problem = validatePlace();
            if (problem != null) return setState(() => _error = problem);
            if (_step == 2) return setState(() => _step = 3);
            submit();
          }

          Widget locChip(bool point, IconData icon, String label) =>
              _LocChip(active: _usePoint == point, icon: icon, label: label, onPressed: () => setState(() => _usePoint = point));

          final Widget pane;
          if (_step == 1) {
            pane = StepPane(children: [
              StepTitle(t.book.chooseCategory),
              AppCard(
                color: AppColors.primarySoft,
                child: Row(children: [
                  const Icon(Ionicons.megaphoneOutline, size: 22, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: BodyText(t.book.postRequestHint, style: const TextStyle(color: AppColors.primary))),
                ]),
              ),
              Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
                for (final c in cats)
                  Pressable(
                    onPressed: () => setState(() {
                      _categoryId = c.id;
                      _error = null;
                      _step = 2;
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                      decoration: BoxDecoration(
                        color: _categoryId == c.id ? AppColors.primary : AppColors.card,
                        border: Border.all(color: _categoryId == c.id ? AppColors.primary : AppColors.border),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(categoryName(c.name, c.slug),
                          style: TextStyle(color: _categoryId == c.id ? Colors.white : AppColors.foreground, fontWeight: FontWeight.w600, fontSize: AppFont.sm)),
                    ),
                  ),
              ]),
            ]);
          } else if (_step == 2) {
            pane = StepPane(children: [
              StepTitle(t.book.whereAndWhen),
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SectionHeader(t.book.locationLabel),
                Row(children: [
                  locChip(false, Ionicons.mapOutline, t.book.useMyFarm),
                  const SizedBox(width: AppSpacing.sm),
                  locChip(true, Ionicons.locationOutline, t.book.dropPin),
                ]),
                const SizedBox(height: AppSpacing.sm),
                if (!_usePoint)
                  _farmList(context, farms, farmId, (id) => setState(() => _farmId = id))
                else ...[
                  MutedText(t.map.pickLocationHint),
                  const SizedBox(height: AppSpacing.sm),
                  MapPicker(mode: MapMode.point, centerLat: centerLat, centerLng: centerLng, initialPoint: _point, height: 300, onPoint: (p) => setState(() => _point = p)),
                  if (_point != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    MutedText('${t.map.locationSelected}: ${_point!.lat.toStringAsFixed(4)}, ${_point!.lng.toStringAsFixed(4)}'),
                  ],
                ],
              ]),
              if (category != null)
                isGoods
                    ? AppField(label: t.book.quantity, placeholder: t.book.quantityPlaceholder, keyboardType: const TextInputType.numberWithOptions(decimal: true), controller: _quantity)
                    : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        SectionHeader(t.book.when),
                        WhenPicker(value: _when, onChange: (d) => setState(() => _when = d)),
                      ]),
            ]);
          } else {
            final locationLabel = !_usePoint
                ? (farm?.name ?? '–')
                : (_point != null ? '${_point!.lat.toStringAsFixed(4)}, ${_point!.lng.toStringAsFixed(4)}' : '–');
            pane = StepPane(children: [
              StepTitle(t.book.stepConfirm),
              AppCard(
                child: Column(children: [
                  if (category != null) SummaryRow(icon: Ionicons.albums, label: t.newListing.category, value: categoryName(category.name, category.slug)),
                  SummaryRow(icon: Ionicons.map, label: t.book.locationLabel, value: locationLabel),
                  isGoods
                      ? SummaryRow(icon: Ionicons.cube, label: t.book.quantity, value: _quantity.text)
                      : SummaryRow(icon: Ionicons.calendar, label: t.book.when, value: fmtWhenSummary(_when)),
                ]),
              ),
              AppField(label: t.book.notesForProvider, placeholder: t.book.notesPlaceholder, controller: _notes, maxLines: 5, minLines: 3),
            ]);
          }

          return Column(children: [
            StepDots(step: _step, total: 3),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  KeyedSubtree(key: ValueKey(_step), child: pane),
                  if (_error != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: AppFont.sm)),
                  ],
                ]),
              ),
            ),
            WizardBar(
              onBack: _step > 1 ? () => setState(() {
                    _error = null;
                    _step--;
                  }) : null,
              nextLabel: _step < 3 ? t.common.continue_ : t.book.postRequest,
              nextIcon: _step < 3 ? Ionicons.chevronForward : Ionicons.megaphone,
              nextDisabled: _step == 1 && _categoryId == null,
              nextLoading: _saving,
              onNext: next,
            ),
          ]);
        },
      ),
    );
  }
}

/// Farm-or-pin toggle chip, shared by both booking flows.
class _LocChip extends StatelessWidget {
  const _LocChip({required this.active, required this.icon, required this.label, required this.onPressed});
  final bool active;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Pressable(
          onPressed: onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            decoration: BoxDecoration(
              color: active ? AppColors.primary : AppColors.card,
              border: Border.all(color: active ? AppColors.primary : AppColors.border),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 15, color: active ? Colors.white : AppColors.muted),
              const SizedBox(width: 6),
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: active ? Colors.white : AppColors.foreground, fontWeight: FontWeight.w600, fontSize: AppFont.sm)),
              ),
            ]),
          ),
        ),
      );
}
