import 'package:flutter/material.dart';

import '../core/theme/tokens.dart';

/// The app's pill chip: a Material ChoiceChip styled as the brand pill
/// (solid green when selected). Being a real chip, it reports its selected
/// state to screen readers.
class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, required this.active, required this.onPressed, this.small = false, this.icon});
  final String label;
  final bool active;
  final VoidCallback? onPressed;
  final bool small;

  /// Optional leading icon (e.g. a filter pill).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final fg = active ? cs.onPrimary : cs.onSurface;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      onSelected: onPressed == null ? null : (_) => onPressed!(),
      avatar: icon == null ? null : Icon(icon, size: small ? 13 : 15, color: active ? cs.onPrimary : context.palette.muted),
      labelStyle: (small ? context.tt.labelMedium!.copyWith(fontSize: AppFont.xs) : context.tt.labelMedium)!.copyWith(color: fg),
      labelPadding: EdgeInsets.only(left: icon == null ? 0 : 2),
      padding: EdgeInsets.symmetric(vertical: small ? 5 : 7, horizontal: small ? 11 : 15),
      side: BorderSide(color: active ? cs.primary : cs.outline),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
