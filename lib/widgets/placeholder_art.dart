// Placeholder illustrations for things without a photo: a drawing of what a
// listing is (canister, sack, seed packet, tractor, drone, cow…) over a field
// at sunrise, and a faceless farmer for people. The drawings live in
// placeholder_art.g.dart, shared with the web (web/components/placeholder-art.ts).

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/theme/tokens.dart';
import '../data/models.g.dart';
import 'placeholder_art.g.dart';

export 'placeholder_art.g.dart' show Scene;

/// Root category slug -> the scene that shows what the listing is.
const _sceneByRoot = <String, Scene>{
  'plant-protection': Scene.protection,
  'fertilizer': Scene.fertilizer,
  'seed': Scene.seed,
  'feed': Scene.feed,
  'produce': Scene.produce,
  'tractor': Scene.machinery,
  'harvester': Scene.machinery,
  'machinery-sale': Scene.machinery,
  'sprayer-rig': Scene.machinery,
  'irrigation': Scene.machinery,
  'drone': Scene.machinery,
  'transport': Scene.machinery,
  'plowing': Scene.fieldwork,
  'planting': Scene.fieldwork,
  'spraying': Scene.fieldwork,
  'harrowing': Scene.fieldwork,
  'harvesting': Scene.fieldwork,
  'baling': Scene.fieldwork,
  'agronomy': Scene.fieldwork,
  'agro-services': Scene.fieldwork,
  'labor-crew': Scene.fieldwork,
  'soil-testing': Scene.fieldwork,
  'livestock': Scene.livestock,
  'veterinary': Scene.livestock,
};

/// The placeholder scene for a photoless listing: by its root category, else
/// by how it's transacted (rent a machine, hire a service, buy goods).
Scene sceneFor(String? type, List<CategoryPathNode>? path) {
  final root = path == null || path.isEmpty ? null : path.first.slug;
  final byRoot = root == null ? null : _sceneByRoot[root];
  if (byRoot != null) return byRoot;
  return switch (type) { 'rental' => Scene.machinery, 'service' => Scene.fieldwork, _ => Scene.produce };
}

/// Every {{n}} in [svg] replaced by a shade n% of the way from [bg] to [fg].
String _paint(String svg, Color bg, Color fg) => svg.replaceAllMapped(RegExp(r'\{\{(\d+)\}\}'), (m) {
      final c = Color.lerp(bg, fg, int.parse(m[1]!) / 100)!;
      return '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    });

/// A listing scene in one tint's shades. Covers its box (a 4:3 drawing,
/// cropped evenly when the box is another shape).
class FieldArt extends StatelessWidget {
  const FieldArt({super.key, required this.bg, required this.fg, this.scene = Scene.machinery});
  final Color bg, fg;
  final Scene scene;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: bg,
        child: ClipRect(
          child: SvgPicture.string(
            '<svg viewBox="0 0 160 120" xmlns="http://www.w3.org/2000/svg">${_paint(sceneArt[scene]!, bg, fg)}</svg>',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        ),
      );
}

/// Same as the web's `hashString` (32-bit wrap), so a person gets the same
/// shade in both apps.
int hashName(String s) {
  var h = 0;
  for (final c in s.codeUnits) {
    h = ((h << 5) - h + c).toSigned(32);
  }
  return h;
}

/// The farmer's shades: the theme tints plus three extra, light and dark
/// (the web's --cyan / --rose / --purple tokens).
List<({Color bg, Color fg})> _farmerTints(BuildContext context) {
  final c = context.c;
  final dark = context.isDark;
  return [
    (bg: c.greenSoft, fg: c.green),
    (bg: c.blueSoft, fg: c.blue),
    (bg: c.amberSoft, fg: c.amber),
    (bg: c.graySoft, fg: c.gray),
    dark ? (bg: const Color(0xFF163330), fg: const Color(0xFF86D4CC)) : (bg: const Color(0xFFDCF1EF), fg: const Color(0xFF11605C)),
    dark ? (bg: const Color(0xFF3A1E23), fg: const Color(0xFFEBA3AD)) : (bg: const Color(0xFFF8E1E4), fg: const Color(0xFF8A2F3C)),
    dark ? (bg: const Color(0xFF2A2238), fg: const Color(0xFFC3AEEA)) : (bg: const Color(0xFFEBE4F6), fg: const Color(0xFF5A3D8A)),
  ];
}

/// The faceless farmer for a photoless person (straw hat, shirt, overalls),
/// in one of seven shades picked by [name]. Fills a square; the caller clips
/// it to a circle.
class FarmerArt extends StatelessWidget {
  const FarmerArt({super.key, required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final tints = _farmerTints(context);
    final t = tints[hashName(name).abs() % tints.length];
    return SvgPicture.string(
      '<svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">${_paint(farmerArt, t.bg, t.fg)}</svg>',
      fit: BoxFit.cover,
    );
  }
}
