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

/// The app theme: system font, the brand palette, no Material tint/ripple
/// colouring that would drift from the RN look.
ThemeData buildTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.primary,
    onPrimary: AppColors.primaryForeground,
    secondary: AppColors.accent,
    error: AppColors.danger,
    surface: AppColors.card,
    onSurface: AppColors.foreground,
    outline: AppColors.border,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    dividerColor: AppColors.border,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: AppColors.foreground, displayColor: AppColors.foreground),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.foreground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.foreground),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.primary),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColors.primary),
  );
}
