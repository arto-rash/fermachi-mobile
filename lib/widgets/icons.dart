import 'package:flutter/widgets.dart';
import 'package:ionicons/ionicons.dart';
import 'mdi_icons.g.dart';

/// A Material Design icon by its kebab-case name (API icons such as sector
/// and category glyphs use these names, as RN's MaterialCommunityIcons did).
IconData mdi(String? name, [IconData fallback = Ionicons.leaf]) {
  if (name == null || name.isEmpty) return fallback;
  return MdiIcons.fromString(name) ?? fallback;
}
