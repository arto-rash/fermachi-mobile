// The design system. Same sizes,
// weights, radii and colours, so screens read the same.

import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ionicons/ionicons.dart';

import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import 'placeholder_art.dart';

/// Pixel width to decode an image at when it's shown [logical] points wide,
/// so a thumbnail doesn't hold a full-size photo in memory.
int cacheW(BuildContext context, double logical) => (logical * MediaQuery.devicePixelRatioOf(context)).round();

// ---------------------------------------------------------------- Text
class TitleText extends StatelessWidget {
  const TitleText(this.text, {super.key, this.style, this.textAlign});
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  @override
  Widget build(BuildContext context) => Text(text,
      textAlign: textAlign,
      style: context.tt.titleLarge!.merge(style));
}

class SubtitleText extends StatelessWidget {
  const SubtitleText(this.text, {super.key, this.style});
  final String text;
  final TextStyle? style;
  @override
  Widget build(BuildContext context) => Text(text,
      style: context.tt.titleMedium!.merge(style));
}

class BodyText extends StatelessWidget {
  const BodyText(this.text, {super.key, this.style, this.textAlign});
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  @override
  Widget build(BuildContext context) => Text(text,
      textAlign: textAlign,
      style: context.tt.bodyLarge!.merge(style));
}

class MutedText extends StatelessWidget {
  const MutedText(this.text, {super.key, this.style, this.textAlign, this.maxLines});
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  @override
  Widget build(BuildContext context) => Text(text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : null,
      style: context.tt.bodySmall!.copyWith(color: context.palette.muted).merge(style));
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action});
  final String title;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Row(children: [
          Expanded(
              child: Text(title, style: context.tt.titleSmall)),
          ?action,
        ]),
      );
}

/// A tappable text link padded to a 44pt target (never bare text in a tap).
class TextLink extends StatelessWidget {
  const TextLink(this.text, {super.key, required this.onPressed, this.bold = true, this.align = TextAlign.center, this.style});
  final String text;
  final VoidCallback? onPressed;
  final bool bold;
  final TextAlign align;
  final TextStyle? style;
  @override
  Widget build(BuildContext context) => Pressable(
        onPressed: onPressed,
        pressedOpacity: 0.6,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: Align(
              widthFactor: 1,
              alignment: Alignment.center,
              child: Text(text,
                  textAlign: align,
                  style: TextStyle(
                          color: context.c.primary,
                          fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                          fontSize: AppFont.sm)
                      .merge(style)),
            ),
          ),
        ),
      );
}

// ---------------------------------------------------------------- Pressable
/// The app's tap wrapper for custom-drawn controls: an opacity (and optional
/// nudge) on press, a real button to screen readers (with [selected] for
/// toggles), and reachable and activatable from a keyboard or switch control.
/// Stock Material widgets (buttons, chips, cards) get ink ripples instead.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onPressed,
    this.onLongPress,
    this.pressedOpacity = 0.85,
    this.pressedScale = 1,
    this.pressedOffset = 0,
    this.semanticLabel,
    this.selected,
  });
  final Widget child;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final double pressedOpacity;
  final double pressedScale;
  final double pressedOffset;
  final String? semanticLabel;

  /// For toggle-like controls (tabs, option cards): announced as selected.
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  bool _focused = false;
  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null || widget.onLongPress != null;
    Widget child = widget.child;
    if (_down && widget.pressedOffset != 0) child = Transform.translate(offset: Offset(0, widget.pressedOffset), child: child);
    if (_down && widget.pressedScale != 1) child = Transform.scale(scale: widget.pressedScale, child: child);
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      enabled: enabled,
      selected: widget.selected,
      child: FocusableActionDetector(
        enabled: widget.onPressed != null,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
            widget.onPressed?.call();
            return null;
          }),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _set(true) : null,
          onTapUp: enabled ? (_) => _set(false) : null,
          onTapCancel: enabled ? () => _set(false) : null,
          onTap: widget.onPressed,
          onLongPress: widget.onLongPress,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 90),
            opacity: _down || _focused ? widget.pressedOpacity : 1,
            child: child,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Segmented
/// A pill-shaped one-of-N switch (language, appearance). Each option is a
/// selectable button for screen readers.
class SegmentedPills<T> extends StatelessWidget {
  const SegmentedPills({super.key, required this.options, required this.value, required this.onChanged});
  final List<({T value, String label, IconData? icon})> options;
  final T value;
  final ValueChanged<T> onChanged;

  static const _duration = Duration(milliseconds: 260);
  static const _curve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final index = options.indexWhere((o) => o.value == value);
    // One card-coloured pill slides under the labels to the chosen option.
    // (Fading each option's own fill in and out left both half-white for a
    // moment on every switch.)
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.borderSoft, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Stack(children: [
        if (index >= 0)
          Positioned.fill(
            child: AnimatedAlign(
              duration: _duration,
              curve: _curve,
              alignment: Alignment(options.length == 1 ? 0 : -1 + 2 * index / (options.length - 1), 0),
              child: FractionallySizedBox(
                widthFactor: 1 / options.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: c.border),
                  ),
                ),
              ),
            ),
          ),
        Row(children: [
          for (final o in options)
            Expanded(
              child: Pressable(
                selected: o.value == value,
                semanticLabel: o.label,
                pressedOpacity: 0.7,
                onPressed: () => onChanged(o.value),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
                  child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                    if (o.icon != null) ...[
                      TweenAnimationBuilder<Color?>(
                        tween: ColorTween(end: o.value == value ? c.primary : c.muted),
                        duration: _duration,
                        builder: (_, col, _) => Icon(o.icon, size: 15, color: col),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Flexible(
                      child: AnimatedDefaultTextStyle(
                        duration: _duration,
                        curve: _curve,
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: AppFont.sm, color: o.value == value ? c.primary : c.muted),
                        child: Text(o.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
        ]),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Card
/// The outlined, softly lifted surface every section sits on. A Material Card
/// (shape and colour from the theme); tappable cards get ink.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(AppSpacing.lg), this.margin, this.onPressed, this.color});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onPressed;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final inner = Padding(padding: padding, child: child);
    final shape = Theme.of(context).cardTheme.shape as RoundedRectangleBorder?;
    return Container(
      margin: margin,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.xl)),
      child: Card(
        color: color,
        clipBehavior: onPressed == null ? Clip.none : Clip.antiAlias,
        shape: shape,
        child: onPressed == null ? inner : InkWell(onTap: onPressed, child: inner),
      ),
    );
  }
}

// ---------------------------------------------------------------- Button
/// [accent] is the wheat button for the one most important action on a
/// screen; [glass] is the translucent white button that sits on photos;
/// [warn] is the quiet rust outline for backing out (cancel), [danger] the
/// solid red for confirming something destructive.
enum ButtonVariant { primary, accent, outline, ghost, danger, glass, warn }

/// The app's button: a pill (FilledButton / OutlinedButton / TextButton styled
/// by the theme), keeping the brand's glow on the primary action. Heights: 48,
/// 36 when [small], 54 when [large] (bottom bars, heroes).
class AppButton extends StatelessWidget {
  const AppButton(
    this.title, {
    super.key,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.loading = false,
    this.icon,
    this.small = false,
    this.large = false,
    this.full = false,
  });
  final String title;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final bool loading;
  final IconData? icon;
  final bool small;
  final bool large;
  final bool full;

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final disabled = onPressed == null || loading;
    final k = context.c;
    final fg = switch (variant) {
      ButtonVariant.primary => cs.onPrimary,
      ButtonVariant.accent => k.onAccent,
      ButtonVariant.danger => cs.onError,
      ButtonVariant.glass => k.onPhoto,
      ButtonVariant.warn => k.amber,
      _ => cs.onSurface,
    };
    final label = Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
      if (icon != null) ...[Icon(icon, size: small ? 15 : 17), const SizedBox(width: AppSpacing.sm)],
      Flexible(child: Text(title, textAlign: TextAlign.center)),
    ]);
    // A quick request never flashes a spinner: the label stays until the wait
    // passes AppSpinner's delay, then cross-fades to it.
    final content = loading
        ? _DelayedSwap(
            delay: AppSpinner.defaultDelay,
            before: label,
            after: SizedBox(width: 18, height: 18, child: AppSpinner(strokeWidth: 2, color: fg, delay: Duration.zero)),
          )
        : label;
    final size = ButtonStyle(
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: small ? 7 : 12, horizontal: small ? 14 : (large ? 24 : 20))),
      minimumSize: WidgetStatePropertyAll(Size(full ? double.infinity : 0, small ? 36 : (large ? 54 : 48))),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      textStyle: WidgetStatePropertyAll(small ? context.tt.labelMedium : context.tt.labelLarge),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    // While loading the button keeps its colours (it's busy, not disabled).
    final onTap = disabled ? (loading ? () {} : null) : onPressed;
    final Widget button = switch (variant) {
      ButtonVariant.primary => FilledButton(onPressed: onTap, style: size, child: content),
      ButtonVariant.danger => FilledButton(
          onPressed: onTap,
          style: size.merge(FilledButton.styleFrom(
            backgroundColor: cs.error,
            foregroundColor: cs.onError,
            disabledBackgroundColor: cs.error.withValues(alpha: 0.5),
          )),
          child: content,
        ),
      ButtonVariant.accent => FilledButton(
          onPressed: onTap,
          style: size.merge(FilledButton.styleFrom(
            backgroundColor: k.accent,
            foregroundColor: k.onAccent,
            disabledBackgroundColor: k.accent.withValues(alpha: 0.5),
            disabledForegroundColor: k.onAccent.withValues(alpha: 0.7),
          )),
          child: content,
        ),
      ButtonVariant.glass => OutlinedButton(
          onPressed: onTap,
          style: size.merge(OutlinedButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.18),
            foregroundColor: k.onPhoto,
            side: BorderSide(color: Colors.white.withValues(alpha: 0.38)),
          )),
          child: content,
        ),
      ButtonVariant.outline => OutlinedButton(onPressed: onTap, style: size, child: content),
      ButtonVariant.warn => OutlinedButton(
          onPressed: onTap,
          style: size.merge(OutlinedButton.styleFrom(foregroundColor: k.amber, side: BorderSide(color: k.border))),
          child: content,
        ),
      ButtonVariant.ghost => TextButton(
          onPressed: onTap,
          style: size.merge(TextButton.styleFrom(foregroundColor: cs.onSurface)),
          child: content,
        ),
    };
    // Flat: no lift under the primary button.
    return button;
  }
}

// ---------------------------------------------------------------- Badge
class AppBadge extends StatelessWidget {
  const AppBadge(this.label, {super.key, this.tone = StatusTone.gray});
  final String label;
  final StatusTone tone;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 10),
        decoration: BoxDecoration(color: tone.bgOf(context), borderRadius: BorderRadius.circular(AppRadius.pill)),
        child: Text(label, style: context.tt.labelSmall!.copyWith(color: tone.fgOf(context))),
      );
}

// ---------------------------------------------------------------- Icon button
/// How an [AppIconButton] is filled. The icon colour always follows the tone
/// (never the parent), so an icon can't end up dark on a dark fill.
enum IconTone { outline, primary, accent, glass, plain }

/// A 44pt round icon button (call, chat, back on a photo, header actions).
/// [label] is required: it's what screen readers announce.
class AppIconButton extends StatelessWidget {
  const AppIconButton(this.icon, {super.key, required this.label, required this.onPressed, this.tone = IconTone.outline, this.size = 44, this.iconSize = 20, this.badge = false});
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final IconTone tone;
  final double size;
  final double iconSize;

  /// A small wheat dot (unread notifications).
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final k = context.c;
    final (Color bg, Color fg, Color? border) = switch (tone) {
      IconTone.primary => (k.primary, k.primaryForeground, null),
      IconTone.accent => (k.accent, k.onAccent, null),
      IconTone.glass => (Colors.white.withValues(alpha: 0.18), k.onPhoto, Colors.white.withValues(alpha: 0.38)),
      IconTone.outline => (k.card, k.foreground, k.border),
      IconTone.plain => (Colors.transparent, k.foreground, null),
    };
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Pressable(
        onPressed: onPressed,
        semanticLabel: label,
        pressedScale: 0.94,
        child: SizedBox(
          width: size < 44 ? 44 : size,
          height: size < 44 ? 44 : size,
          child: Center(
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                border: border == null ? null : Border.all(color: border),
              ),
              child: Stack(alignment: Alignment.center, children: [
                Icon(icon, size: iconSize, color: onPressed == null ? fg.withValues(alpha: 0.5) : fg),
                if (badge)
                  Positioned(
                    top: size * 0.22,
                    right: size * 0.24,
                    child: Container(width: 8, height: 8, decoration: BoxDecoration(color: k.accent, shape: BoxShape.circle)),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Tag
/// Small rounded labels: ok (leaf), warn (rust), accent (wheat), glass (on a
/// photo) and neutral (straw).
enum TagTone { ok, warn, accent, glass, neutral }

class Tag extends StatelessWidget {
  const Tag(this.label, {super.key, this.tone = TagTone.neutral, this.icon});
  final String label;
  final TagTone tone;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final k = context.c;
    final (Color bg, Color fg) = switch (tone) {
      TagTone.ok => (k.greenSoft, k.green),
      TagTone.warn => (k.amberSoft, k.amber),
      TagTone.accent => (k.accent, k.onAccent),
      TagTone.glass => (const Color(0x8C14180E), k.onPhoto),
      TagTone.neutral => (k.surface2, k.subtle),
    };
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 12, color: fg), const SizedBox(width: 4)],
        // Shrinks with an ellipsis when a row is tight, never overflows.
        Flexible(
          child: Text(label,
              maxLines: 1, overflow: TextOverflow.ellipsis, softWrap: false, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg, height: 1.1)),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Input
/// Text-field decoration. The look (white fill, 1px border, radius 10) comes
/// from the theme's inputDecorationTheme; this only adds the per-field bits.
InputDecoration fieldDecoration({String? hint, bool error = false, Widget? suffix, Widget? prefix}) => InputDecoration(
      hintText: hint,
      // Error colouring (the theme's error borders) without an error line:
      // AppField shows the message itself.
      errorText: error ? '' : null,
      errorStyle: error ? const TextStyle(fontSize: 0, height: 0) : null,
      suffixIcon: suffix,
      prefixIcon: prefix,
    );

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key, this.required = false});
  final String label;
  final bool required;
  @override
  Widget build(BuildContext context) => Text.rich(TextSpan(
        text: label,
        style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600, color: context.c.foreground),
        children: [if (required) TextSpan(text: ' *', style: TextStyle(color: context.c.danger))],
      ));
}

class AppField extends StatefulWidget {
  const AppField({
    super.key,
    this.label,
    this.error,
    this.hint,
    this.placeholder,
    this.required = false,
    this.controller,
    this.onChanged,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.autofocus = false,
    this.enabled = true,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
  });
  final String? label, error, hint, placeholder;
  final List<TextInputFormatter>? inputFormatters;
  final bool required;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final int? maxLines, minLines, maxLength;
  final bool autofocus, enabled;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  bool _reveal = false;
  @override
  Widget build(BuildContext context) {
    final pw = widget.obscure;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      if (widget.label != null) ...[FieldLabel(widget.label!, required: widget.required), const SizedBox(height: 6)],
      TextField(
        controller: widget.controller,
        onChanged: widget.onChanged,
        obscureText: pw && !_reveal,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        onSubmitted: widget.onSubmitted,
        maxLines: pw ? 1 : widget.maxLines,
        minLines: widget.minLines,
        maxLength: widget.maxLength,
        autofocus: widget.autofocus,
        enabled: widget.enabled,
        autofillHints: widget.autofillHints,
        textCapitalization: widget.textCapitalization,
        inputFormatters: widget.inputFormatters,
        style: context.tt.bodyLarge,
        // Hint and error live in the decoration, so screen readers announce
        // them with the field.
        decoration: InputDecoration(
          hintText: widget.placeholder,
          helperText: widget.hint,
          errorText: widget.error,
          counterText: '',
          suffixIcon: pw
              ? IconButton(
                  tooltip: _reveal ? context.t.common.hidePassword : context.t.common.showPassword,
                  onPressed: () => setState(() => _reveal = !_reveal),
                  icon: Icon(_reveal ? Ionicons.eyeOffOutline : Ionicons.eyeOutline, size: 20, color: context.palette.muted),
                )
              : null,
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------- Avatar
/// Theme tints (light and dark), the same family as the listing placeholders
/// and the web's avatar tints.
/// Photo, or the faceless farmer (placeholder_art.dart) in a shade picked by name.
class Avatar extends StatelessWidget {
  const Avatar({super.key, this.name, this.size = 40, this.uri});
  final String? name;
  final double size;
  final String? uri;
  @override
  Widget build(BuildContext context) {
    if (uri != null && uri!.isNotEmpty) {
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: uri!,
          width: size,
          height: size,
          memCacheWidth: cacheW(context, size),
          fit: BoxFit.cover,
          placeholder: (_, _) => Container(color: context.c.primarySoft),
          errorWidget: (_, _, _) => Container(color: context.c.primarySoft),
        ),
      );
    }
    return Semantics(
      image: true,
      label: name,
      child: ClipOval(child: SizedBox(width: size, height: size, child: FarmerArt(name: name ?? ''))),
    );
  }
}

// ---------------------------------------------------------------- Stars
class Stars extends StatelessWidget {
  const Stars({super.key, required this.value, this.count, this.size = 14});
  final double value;
  final int? count;
  final double size;
  @override
  Widget build(BuildContext context) {
    final full = value.round();
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 1; i <= 5; i++) ...[
        Icon(i <= full ? Ionicons.star : Ionicons.starOutline, size: size, color: context.c.star),
        if (i < 5) const SizedBox(width: 4),
      ],
      if (value > 0) ...[
        const SizedBox(width: 6),
        Text(value.toStringAsFixed(1),
            style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600, color: context.c.foreground)),
      ],
      if (count != null && count! > 0) ...[const SizedBox(width: 4), MutedText('($count)')],
    ]);
  }
}

// ---------------------------------------------------------------- Rows
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.icon, required this.label, this.value, this.valueWidget});
  final IconData icon;
  final String label;
  final String? value;
  final Widget? valueWidget;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [
          Icon(icon, size: 16, color: context.c.muted),
          const SizedBox(width: AppSpacing.sm),
          Text(label, style: TextStyle(fontSize: AppFont.sm, color: context.c.muted)),
          const SizedBox(width: AppSpacing.sm),
          // The value takes the rest of the row, right-aligned. (A Spacer next
          // to a Flexible split the room in two and left values mid-row.)
          if (valueWidget != null) ...[
            const Spacer(),
            valueWidget!,
          ] else if (value != null)
            Expanded(
              child: Text(value!,
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600, color: context.c.foreground)),
            ),
        ]),
      );
}

class AppDivider extends StatelessWidget {
  const AppDivider({super.key});
  @override
  Widget build(BuildContext context) => const Divider(height: AppSpacing.md * 2 + 1);
}

// ---------------------------------------------------------------- States
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.label});
  final String? label;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(width: 28, height: 28, child: AppSpinner(color: context.c.primary)),
            if (label != null) ...[const SizedBox(height: AppSpacing.md), MutedText(label!)],
          ]),
        ),
      );
}

/// Spinner at the bottom of an infinite list while the next page loads.
class InfiniteFooter extends StatelessWidget {
  const InfiniteFooter({super.key, required this.loading});
  final bool loading;
  @override
  Widget build(BuildContext context) => loading
      ? const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Center(child: SizedBox(width: 22, height: 22, child: AppSpinner(strokeWidth: 2.4))),
        )
      : const SizedBox.shrink();
}

/// The screen's create button: bottom-right, above the tab bar. Place it in
/// a Stack (it positions itself).
class Fab extends StatelessWidget {
  const Fab({super.key, required this.onPressed, this.icon = Ionicons.add, required this.semanticLabel});
  final VoidCallback onPressed;
  final IconData icon;
  final String semanticLabel;
  @override
  Widget build(BuildContext context) => Positioned(
        right: AppSpacing.lg,
        bottom: AppSpacing.xl,
        child: Pressable(
          onPressed: onPressed,
          semanticLabel: semanticLabel,
          pressedScale: 0.96,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: context.c.primary, shape: BoxShape.circle, boxShadow: AppShadow.primary),
            child: Icon(icon, size: 30, color: context.c.primaryForeground),
          ),
        ),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, this.icon = Ionicons.leafOutline, required this.title, this.message, this.action});
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _IconDisc(icon: icon, bg: context.c.primarySoft, fg: context.c.primary),
            Text(title,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w700, color: context.c.foreground)),
            if (message != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280), child: MutedText(message!, textAlign: TextAlign.center)),
              ),
            if (action != null) Padding(padding: const EdgeInsets.only(top: AppSpacing.lg), child: action),
          ]),
        ),
      );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _IconDisc(icon: Ionicons.cloudOfflineOutline, bg: context.c.dangerSoft, fg: context.c.danger),
          Text(t.common.somethingWentWrong,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w700, color: context.c.foreground)),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300), child: MutedText(message, textAlign: TextAlign.center)),
          ),
          if (onRetry != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.lg),
              child: AppButton(t.common.tryAgain, variant: ButtonVariant.outline, icon: Ionicons.refresh, onPressed: onRetry),
            ),
        ]),
      ),
    );
  }
}

class _IconDisc extends StatelessWidget {
  const _IconDisc({required this.icon, required this.bg, required this.fg});
  final IconData icon;
  final Color bg, fg;
  @override
  Widget build(BuildContext context) => Container(
        width: 64,
        height: 64,
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Icon(icon, size: 30, color: fg),
      );
}

/// A red count bubble for header icons ("9+" past nine).
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count});
  final int count;
  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return Badge(label: Text(count > 9 ? '9+' : '$count'));
  }
}


/// The app's loading indicator: the platform's own (iOS activity indicator,
/// Android ring), shown only once a wait passes [delay] and faded in, so fast
/// loads never flash a spinner. Sizes itself to its parent (default 24).
class AppSpinner extends StatefulWidget {
  const AppSpinner({super.key, this.color, this.strokeWidth = 2.4, this.delay = defaultDelay});
  final Color? color;
  final double strokeWidth;
  final Duration delay;
  static const defaultDelay = Duration(milliseconds: 300);

  @override
  State<AppSpinner> createState() => _AppSpinnerState();
}

class _AppSpinnerState extends State<AppSpinner> {
  Timer? _timer;
  late bool _visible = widget.delay == Duration.zero;

  @override
  void initState() {
    super.initState();
    if (!_visible) _timer = Timer(widget.delay, () => mounted ? setState(() => _visible = true) : null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    final cupertino = platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
    return LayoutBuilder(builder: (context, c) {
      final side = [c.maxWidth, c.maxHeight, 24.0].where((v) => v.isFinite).reduce((a, b) => a < b ? a : b);
      final spinner = cupertino
          ? CupertinoActivityIndicator(color: widget.color, radius: side / 2)
          : SizedBox(width: side, height: side, child: CircularProgressIndicator(strokeWidth: widget.strokeWidth, color: widget.color));
      return AnimatedOpacity(opacity: _visible ? 1 : 0, duration: const Duration(milliseconds: 180), child: Center(child: spinner));
    });
  }
}

/// Shows [before], then [after] once [delay] has passed (cross-faded).
class _DelayedSwap extends StatefulWidget {
  const _DelayedSwap({required this.delay, required this.before, required this.after});
  final Duration delay;
  final Widget before, after;
  @override
  State<_DelayedSwap> createState() => _DelayedSwapState();
}

class _DelayedSwapState extends State<_DelayedSwap> {
  Timer? _timer;
  bool _swapped = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () => mounted ? setState(() => _swapped = true) : null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      AnimatedSwitcher(duration: const Duration(milliseconds: 180), child: _swapped ? KeyedSubtree(key: const ValueKey(1), child: widget.after) : KeyedSubtree(key: const ValueKey(0), child: widget.before));
}
