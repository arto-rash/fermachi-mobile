import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';

import '../core/cities.dart';
import '../core/geo.dart';
import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import '../data/models.g.dart';
import 'dialogs.dart';
import 'ui.dart';

class CityChoice {
  const CityChoice({required this.slug, required this.lat, required this.lng, required this.exact});
  final String slug;
  final double lat, lng;

  /// True when lat/lng is the device's own fix, not the town centre.
  final bool exact;
}

/// One of Azerbaijan's places (a listing's city, a member's or a farm's
/// region): a field showing the chosen one that opens a searchable sheet;
/// "use my location" picks the nearest and keeps the exact point.
class CityPicker extends ConsumerWidget {
  const CityPicker({super.key, this.label, this.hint, required this.value, this.exact = false, required this.onChange, this.error, this.locate = false});
  final String? label;

  /// Shown while nothing is chosen (default: "Şəhər seçin").
  final String? hint;
  final String? value;
  final bool exact;
  final ValueChanged<CityChoice> onChange;
  final String? error;

  /// A "find me" button beside the field (as on the web): the nearest place to the device.
  final bool locate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final list = ref.watch(citiesProvider).value ?? const <City>[];
    final current = list.where((c) => c.slug == value).firstOrNull;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      if (label != null) ...[FieldLabel(label!), const SizedBox(height: 6)],
      Row(children: [
      Expanded(
      child: Pressable(
        onPressed: () async {
          final c = await showModalBottomSheet<CityChoice>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => _CitySheet(selected: value),
          );
          if (c != null) onChange(c);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          decoration: BoxDecoration(
            color: context.c.card,
            border: Border.all(color: error != null ? context.c.danger : context.c.border),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(children: [
            Icon(Ionicons.location, size: 18, color: current != null ? context.c.primary : context.c.muted),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                current != null ? cityName(current, context.locale) : (hint ?? t.newListing.cityPick),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFont.base,
                  color: current != null ? context.c.foreground : context.c.mutedSoft,
                  fontWeight: current != null ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            if (current != null && exact) ...[
              Text(t.newListing.cityExact, style: TextStyle(fontSize: AppFont.xs, color: context.c.primary, fontWeight: FontWeight.w600)),
              const SizedBox(width: AppSpacing.sm),
            ],
            Icon(Ionicons.chevronDown, size: 16, color: context.c.muted),
          ]),
        ),
      ),
      ),
      if (locate) ...[const SizedBox(width: AppSpacing.sm), _LocateButton(list: list, onChange: onChange)],
      ]),
      if (error != null) ...[
        const SizedBox(height: 6),
        Text(error!, style: TextStyle(fontSize: AppFont.xs, color: context.c.danger)),
      ],
    ]);
  }
}

/// The nearest place to the device, in one tap.
class _LocateButton extends StatefulWidget {
  const _LocateButton({required this.list, required this.onChange});
  final List<City> list;
  final ValueChanged<CityChoice> onChange;
  @override
  State<_LocateButton> createState() => _LocateButtonState();
}

class _LocateButtonState extends State<_LocateButton> {
  bool _busy = false;

  Future<void> _go() async {
    setState(() => _busy = true);
    try {
      final here = await getCurrentLocation();
      final near = here.fromDevice ? nearestCity(widget.list, here.lat, here.lng) : null;
      if (!mounted) return;
      if (near == null) {
        showToast(context, context.t.newListing.cityNoFix);
      } else {
        widget.onChange(CityChoice(slug: near.slug, lat: here.lat, lng: here.lng, exact: true));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Pressable(
        onPressed: _busy || widget.list.isEmpty ? null : _go,
        semanticLabel: context.t.newListing.cityUseMine,
        child: Container(
          width: 52,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.c.card,
            border: Border.all(color: context.c.border),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: _busy
              ? const SizedBox(width: 18, height: 18, child: AppSpinner(strokeWidth: 2))
              : Icon(Ionicons.navigate, size: 20, color: context.c.primary),
        ),
      );
}

class _CitySheet extends ConsumerStatefulWidget {
  const _CitySheet({required this.selected});
  final String? selected;
  @override
  ConsumerState<_CitySheet> createState() => _CitySheetState();
}

class _CitySheetState extends ConsumerState<_CitySheet> {
  String _q = '';
  bool _locating = false, _failed = false;

  Future<void> _locate(List<City> list) async {
    setState(() {
      _locating = true;
      _failed = false;
    });
    try {
      final here = await getCurrentLocation();
      final near = here.fromDevice ? nearestCity(list, here.lat, here.lng) : null;
      if (!mounted) return;
      if (near != null) {
        Navigator.pop(context, CityChoice(slug: near.slug, lat: here.lat, lng: here.lng, exact: true));
      } else {
        setState(() => _failed = true);
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final mq = MediaQuery.of(context);
    final async = ref.watch(citiesProvider);
    final list = async.value ?? const <City>[];
    final filtered = searchCities(list, _q);
    return Padding(
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: mq.size.height * 0.82),
        decoration: BoxDecoration(color: context.c.background, borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
        padding: EdgeInsets.only(top: AppSpacing.md, bottom: mq.padding.bottom + AppSpacing.md),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
            child: Row(children: [
              Expanded(child: Text(t.newListing.cityPick, style: const TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800))),
              Pressable(onPressed: () => Navigator.pop(context), child: Icon(Ionicons.close, size: 24, color: context.c.muted)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
            child: TextField(
              autocorrect: false,
              onChanged: (v) => setState(() => _q = v),
              style: const TextStyle(fontSize: AppFont.base),
              decoration: fieldDecoration(hint: t.newListing.citySearch),
            ),
          ),
          if (_q.isEmpty)
            Pressable(
              onPressed: _locating || list.isEmpty ? null : () => _locate(list),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                child: Row(children: [
                  if (_locating)
                    const SizedBox(width: 20, height: 20, child: AppSpinner(strokeWidth: 2))
                  else
                    Icon(Ionicons.navigate, size: 20, color: context.c.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_locating ? t.newListing.cityLocating : t.newListing.cityUseMine,
                          style: TextStyle(fontSize: AppFont.base, color: context.c.primary, fontWeight: FontWeight.w700)),
                      if (_failed) Text(t.newListing.cityNoFix, style: TextStyle(fontSize: AppFont.xs, color: context.c.muted)),
                    ]),
                  ),
                ]),
              ),
            ),
          if (async.isLoading)
            const Padding(padding: EdgeInsets.symmetric(vertical: AppSpacing.lg), child: Center(child: AppSpinner()))
          else if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(t.newListing.cityNone, textAlign: TextAlign.center, style: TextStyle(color: context.c.muted)),
            )
          else
            Flexible(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  final c = filtered[i];
                  final on = c.slug == widget.selected;
                  return Pressable(
                    onPressed: () => Navigator.pop(context, CityChoice(slug: c.slug, lat: c.lat, lng: c.lng, exact: false)),
                    child: Container(
                      color: on ? context.c.primarySoft : Colors.transparent,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                      child: Row(children: [
                        Expanded(child: Text(cityName(c, context.locale), style: TextStyle(fontSize: AppFont.base, color: context.c.foreground))),
                        if (on) Icon(Ionicons.checkmark, size: 18, color: context.c.primary),
                      ]),
                    ),
                  );
                },
              ),
            ),
        ]),
      ),
    );
  }
}
