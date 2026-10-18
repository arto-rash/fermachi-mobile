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
      labelStyle: (small ? context.tt.labelMedium!.copyWith(fontSize: AppFont.xs) : context.tt.labelMedium!.copyWith(fontSize: 14)).copyWith(color: fg),
      labelPadding: EdgeInsets.only(left: icon == null ? 0 : 2),
      // Standard density keeps the 48dp touch target; the smaller padding
      // keeps the pill the same size it always was.
      padding: EdgeInsets.symmetric(vertical: small ? 1 : 5, horizontal: small ? 11 : 14),
      side: BorderSide(color: active ? cs.primary : cs.outline),
      // A 48dp touch area around the pill (invisible padding, same look).
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
