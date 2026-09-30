import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Design tokens — the same values as the RN app's theme/index.ts (which in
/// turn mirrors the web palette), so the brand reads identically.
abstract final class AppColors {
  static const background = Color(0xFFF6F7F3);
  static const foreground = Color(0xFF0F1A14);
  static const card = Color(0xFFFFFFFF);
  static const muted = Color(0xFF6B7167);
  static const mutedSoft = Color(0xFF9AA094);
  static const border = Color(0xFFE3E6DD);
  static const borderSoft = Color(0xFFEEF1EA);

  static const primary = Color(0xFF1F6B3A);
  static const primaryDark = Color(0xFF19582F);
  static const primaryForeground = Color(0xFFF4FBF3);
  static const primarySoft = Color(0xFFE3F3E7);

  static const accent = Color(0xFFD8A23B);
  static const accentSoft = Color(0xFFFBEDD2);

  static const danger = Color(0xFFC0392B);
  static const dangerSoft = Color(0xFFFBE1DE);

  static const info = Color(0xFF2C6FB0);
  static const infoSoft = Color(0xFFDFEAF8);

  // Status pills.
  static const amber = Color(0xFF8A5A14);
  static const amberSoft = Color(0xFFFBEDD2);
  static const green = Color(0xFF19582F);
  static const greenSoft = Color(0xFFE3F3E7);
  static const red = Color(0xFF8A2418);
  static const redSoft = Color(0xFFFBE1DE);
  static const blue = Color(0xFF194D80);
  static const blueSoft = Color(0xFFDFEAF8);
  static const gray = Color(0xFF4B5048);
  static const graySoft = Color(0xFFECEDEA);

  static const white = Color(0xFFFFFFFF);
  static const star = Color(0xFFE0A92E);
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 10;
  static const double lg = 14;
  static const double xl = 20;
  static const double pill = 999;
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class AppFont {
  static const double xs = 12;
  static const double sm = 13;
  static const double base = 15;
  static const double md = 16;
  static const double lg = 18;
  static const double xl = 22;
  static const double xxl = 28;
}

/// RN shadows translated to BoxShadow (RN radius ≈ Flutter blur; RN's
/// opacity goes on the colour).
abstract final class AppShadow {
  static const _ink = Color(0xFF10231A);

  static final card = [BoxShadow(color: _ink.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))];

  /// A stronger lift for premium surfaces (sheets, the gallery).
  /// Product cards lift a little more than the rest of the UI: a soft,
  /// green-tinted shadow (the same family as the web's `.card-listing`).
  static final listing = [
    BoxShadow(color: _ink.withValues(alpha: 0.05), blurRadius: 3, offset: const Offset(0, 1)),
    BoxShadow(color: AppColors.primary.withValues(alpha: 0.22), blurRadius: 24, spreadRadius: -8, offset: const Offset(0, 12)),
  ];

  static final raised = [BoxShadow(color: _ink.withValues(alpha: 0.12), blurRadius: 22, offset: const Offset(0, 10))];

  /// Tinted green glow so the primary action reads as the hero control.
  static final primary = [
    BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 14, offset: const Offset(0, 6)),
  ];
}

enum StatusTone {
  green(AppColors.greenSoft, AppColors.green),
  amber(AppColors.amberSoft, AppColors.amber),
  red(AppColors.redSoft, AppColors.red),
  blue(AppColors.blueSoft, AppColors.blue),
  gray(AppColors.graySoft, AppColors.gray);

  const StatusTone(this.bg, this.fg);
  final Color bg;
  final Color fg;
}

/// Map a booking/listing/payment status to a badge tone.
StatusTone statusTone(String? status) => switch (status) {
      'completed' || 'accepted' || 'available' || 'paid' || 'active' => StatusTone.green,
      'pending' || 'in_progress' || 'processing' || 'busy' => StatusTone.amber,
      'declined' || 'cancelled' || 'failed' || 'inactive' || 'suspended' => StatusTone.red,
      'scheduled' || 'maintenance' || 'refunded' => StatusTone.blue,
      _ => StatusTone.gray,
    };

/// Brand colours that Material's ColorScheme has no role for (soft fills,
/// accent, info, star). Read with `context.palette`; a dark palette can be
/// added later without touching the widgets that use it.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.muted,
    required this.mutedSoft,
    required this.borderSoft,
    required this.primarySoft,
    required this.accent,
    required this.accentSoft,
    required this.dangerSoft,
    required this.info,
    required this.infoSoft,
    required this.star,
    required this.whatsapp,
  });

  final Color muted, mutedSoft, borderSoft, primarySoft, accent, accentSoft, dangerSoft, info, infoSoft, star, whatsapp;

  static const light = AppPalette(
    muted: AppColors.muted,
    mutedSoft: AppColors.mutedSoft,
    borderSoft: AppColors.borderSoft,
    primarySoft: AppColors.primarySoft,
    accent: AppColors.accent,
    accentSoft: AppColors.accentSoft,
    dangerSoft: AppColors.dangerSoft,
    info: AppColors.info,
    infoSoft: AppColors.infoSoft,
    star: AppColors.star,
    whatsapp: Color(0xFF25D366),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      muted: c(muted, other.muted),
      mutedSoft: c(mutedSoft, other.mutedSoft),
      borderSoft: c(borderSoft, other.borderSoft),
      primarySoft: c(primarySoft, other.primarySoft),
      accent: c(accent, other.accent),
      accentSoft: c(accentSoft, other.accentSoft),
      dangerSoft: c(dangerSoft, other.dangerSoft),
      info: c(info, other.info),
      infoSoft: c(infoSoft, other.infoSoft),
      star: c(star, other.star),
      whatsapp: c(whatsapp, other.whatsapp),
    );
  }
}

/// Short theme accessors: `context.cs.primary`, `context.tt.titleSmall`,
/// `context.palette.primarySoft`.
extension ThemeContext on BuildContext {
  ColorScheme get cs => Theme.of(this).colorScheme;
  TextTheme get tt => Theme.of(this).textTheme;
  AppPalette get palette => Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

/// The brand type scale as Material text roles. Sizes are the AppFont steps;
/// unstyled Text keeps Material's bodyMedium.
TextTheme _textTheme(TextTheme base) => base
    .copyWith(
      headlineSmall: const TextStyle(fontSize: AppFont.xxl, fontWeight: FontWeight.w800, height: 1.2),
      titleLarge: const TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w700, height: 1.25),
      titleMedium: const TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w600, height: 1.3),
      titleSmall: const TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w700, height: 1.3),
      bodyLarge: const TextStyle(fontSize: AppFont.base, height: 21 / 15),
      bodySmall: const TextStyle(fontSize: AppFont.sm, height: 1.35),
      labelLarge: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w600),
      labelMedium: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600),
      labelSmall: const TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w700, letterSpacing: 0.2),
    )
    .apply(bodyColor: AppColors.foreground, displayColor: AppColors.foreground);

/// The app theme: system font and the brand palette, with every Material
/// colour role and component theme set so stock widgets match the brand.
ThemeData buildTheme() {
  // Seeded so every role is filled, then pinned to the exact brand colours.
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
  ).copyWith(
    primary: AppColors.primary,
    onPrimary: AppColors.primaryForeground,
    primaryContainer: AppColors.primarySoft,
    onPrimaryContainer: AppColors.primaryDark,
    secondary: AppColors.accent,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.accentSoft,
    onSecondaryContainer: AppColors.amber,
    error: AppColors.danger,
    onError: Colors.white,
    errorContainer: AppColors.dangerSoft,
    onErrorContainer: AppColors.red,
    surface: AppColors.card,
    onSurface: AppColors.foreground,
    onSurfaceVariant: AppColors.muted,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: AppColors.background,
    surfaceContainer: AppColors.background,
    surfaceContainerHigh: AppColors.borderSoft,
    surfaceContainerHighest: AppColors.graySoft,
    outline: AppColors.border,
    outlineVariant: AppColors.borderSoft,
    surfaceTint: Colors.transparent,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    dividerColor: AppColors.border,
    extensions: const [AppPalette.light],
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
  final text = _textTheme(base.textTheme);
  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg));
  const buttonPadding = EdgeInsets.symmetric(vertical: 12, horizontal: 16);
  OutlineInputBorder field(Color c) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide(color: c));

  return base.copyWith(
    textTheme: text,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.foreground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.foreground),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.primaryForeground,
        disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
        disabledForegroundColor: AppColors.primaryForeground.withValues(alpha: 0.8),
        padding: buttonPadding,
        minimumSize: const Size(0, 44),
        shape: buttonShape,
        textStyle: text.labelLarge,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.foreground,
        disabledForegroundColor: AppColors.foreground.withValues(alpha: 0.5),
        side: const BorderSide(color: AppColors.border),
        padding: buttonPadding,
        minimumSize: const Size(0, 44),
        shape: buttonShape,
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        minimumSize: const Size(0, 44),
        shape: buttonShape,
        textStyle: text.labelMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
      hintStyle: const TextStyle(color: AppColors.mutedSoft, fontSize: AppFont.base),
      helperStyle: const TextStyle(fontSize: AppFont.xs, color: AppColors.muted),
      errorStyle: const TextStyle(fontSize: AppFont.xs, color: AppColors.danger),
      helperMaxLines: 3,
      errorMaxLines: 3,
      border: field(AppColors.border),
      enabledBorder: field(AppColors.border),
      focusedBorder: field(AppColors.primary),
      errorBorder: field(AppColors.danger),
      focusedErrorBorder: field(AppColors.danger),
      disabledBorder: field(AppColors.borderSoft),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.card,
      selectedColor: AppColors.primary,
      disabledColor: AppColors.borderSoft,
      side: const BorderSide(color: AppColors.border),
      shape: const StadiumBorder(),
      labelStyle: text.labelMedium?.copyWith(color: AppColors.foreground),
      secondaryLabelStyle: text.labelMedium?.copyWith(color: Colors.white),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      showCheckmark: false,
      elevation: 0,
      pressElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.background,
      modalBackgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      showDragHandle: false, // per sheet, once each stops drawing its own
      dragHandleColor: AppColors.border,
      dragHandleSize: Size(40, 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      titleTextStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      contentTextStyle: text.bodyLarge?.copyWith(color: AppColors.muted),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.foreground,
      contentTextStyle: text.bodyLarge?.copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.primary : AppColors.border),
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: AppColors.muted,
      titleTextStyle: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      subtitleTextStyle: text.bodySmall?.copyWith(color: AppColors.muted),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1, space: 1),
    badgeTheme: BadgeThemeData(
      backgroundColor: AppColors.danger,
      textColor: Colors.white,
      textStyle: text.labelSmall?.copyWith(fontSize: 10),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.primary),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColors.primary),
  );
}
