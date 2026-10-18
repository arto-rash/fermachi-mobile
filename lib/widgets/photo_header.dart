import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/tokens.dart';
import 'ui.dart';

/// A photo filling its box with the E · Tarla fades: a short dark fade at the
/// top (for the status bar and header buttons) and a taller one at the bottom
/// (for white text). The primary colour shows while it loads or if it fails.
class PhotoFill extends StatelessWidget {
  const PhotoFill({super.key, this.url, required this.asset, this.alignment = Alignment.center, this.topFade = 140, this.bottomFade = 0.7});
  final String? url;

  /// The bundled fallback (see Photos).
  final String asset;
  final Alignment alignment;

  /// Height of the top fade in points (0 for none).
  final double topFade;

  /// How much of the box the bottom fade covers (0 to 1).
  final double bottomFade;

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset(asset, fit: BoxFit.cover, alignment: alignment, cacheWidth: cacheW(context, MediaQuery.sizeOf(context).width));
    return Stack(fit: StackFit.expand, children: [
      ColoredBox(color: context.c.primary),
      if (url != null && url!.isNotEmpty)
        CachedNetworkImage(
          imageUrl: url!,
          fit: BoxFit.cover,
          alignment: alignment,
          memCacheWidth: cacheW(context, MediaQuery.sizeOf(context).width),
          fadeInDuration: const Duration(milliseconds: 200),
          errorWidget: (_, _, _) => fallback,
        )
      else
        fallback,
      if (topFade > 0)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: topFade,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x8C14180E), Color(0x0014180E)]),
            ),
          ),
        ),
      if (bottomFade > 0)
        Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: bottomFade,
            widthFactor: 1,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Color(0xE014180E), Color(0x0014180E)]),
              ),
            ),
          ),
        ),
    ]);
  }
}

/// The E · Tarla screen top: a full-bleed photo with white text on it, and
/// the screen's content on a paper "sheet" (top radius 28) that overlaps the
/// photo. Put it at the top of a scroll view.
class PhotoHeader extends StatelessWidget {
  const PhotoHeader({
    super.key,
    this.imageUrl,
    required this.asset,
    this.alignment = Alignment.center,
    this.height = 300,
    this.leading,
    this.trailing,
    this.eyebrow,
    this.title,
    this.subtitle,
    this.actions,
    required this.sheet,
    this.overlap = 28,
  });

  final String? imageUrl;
  final String asset;
  final Alignment alignment;

  /// Photo height, status bar included.
  final double height;

  /// Top-left (usually a glass back/close [AppIconButton]) and top-right slots.
  final Widget? leading;
  final Widget? trailing;

  final String? eyebrow;
  final String? title;
  final String? subtitle;

  /// Buttons under the subtitle (e.g. an accent and a glass AppButton).
  final Widget? actions;

  /// The content under the photo, on the sheet.
  final Widget sheet;

  /// How far the sheet rides up over the photo.
  final double overlap;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final k = context.c;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Stack(children: [
        Positioned(top: 0, left: 0, right: 0, height: height, child: PhotoFill(url: imageUrl, asset: asset, alignment: alignment)),
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            height: height - overlap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (eyebrow != null) Text(eyebrow!.toUpperCase(), style: eyebrowStyle(color: k.accent)),
                  if (title != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(title!, style: displayStyle(size: 34, color: k.onPhoto)),
                    ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(subtitle!, style: TextStyle(fontSize: 14, color: k.onPhoto.withValues(alpha: 0.92))),
                    ),
                  if (actions != null) Padding(padding: const EdgeInsets.only(top: 14), child: actions),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(color: k.background, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
            child: Padding(padding: const EdgeInsets.only(top: 20), child: sheet),
          ),
        ]),
        // Painted last so the header buttons stay tappable over the text area.
        if (leading != null || trailing != null)
          Positioned(
            top: top + 10,
            left: 18,
            right: 18,
            child: Row(children: [
              if (leading != null) Expanded(child: Align(alignment: Alignment.centerLeft, child: leading)) else const Spacer(),
              ?trailing,
            ]),
          ),
      ]),
    );
  }
}
