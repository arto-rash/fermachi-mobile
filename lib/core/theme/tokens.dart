import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

/// Badge colours by meaning; resolved for the current appearance.
enum StatusTone {
  green,
  amber,
  red,
  blue,
  gray;

  Color bgOf(BuildContext context) {
    final k = context.c;
    return switch (this) { green => k.greenSoft, amber => k.amberSoft, red => k.redSoft, blue => k.blueSoft, gray => k.graySoft };
  }

  Color fgOf(BuildContext context) {
    final k = context.c;
    return switch (this) { green => k.green, amber => k.amber, red => k.red, blue => k.blue, gray => k.gray };
  }
}

/// Map a booking/listing/payment status to a badge tone.
StatusTone statusTone(String? status) => switch (status) {
      'completed' || 'accepted' || 'available' || 'paid' || 'active' => StatusTone.green,
      'pending' || 'in_progress' || 'processing' || 'busy' => StatusTone.amber,
      'declined' || 'cancelled' || 'failed' || 'inactive' || 'suspended' => StatusTone.red,
      'scheduled' || 'maintenance' || 'refunded' => StatusTone.blue,
      _ => StatusTone.gray,
    };

/// The dark counterparts of [AppColors] (same names, same roles).
abstract final class AppColorsDark {
  static const background = Color(0xFF0F1512);
  static const foreground = Color(0xFFE6EDE7);
  static const card = Color(0xFF172019);
  static const muted = Color(0xFF9AAA9F);
  static const mutedSoft = Color(0xFF6F7F74);
  static const border = Color(0xFF2B3A31);
  static const borderSoft = Color(0xFF1F2A23);
  static const primary = Color(0xFF6FCB8C);
  static const primaryDark = Color(0xFF8FD3A5);
  static const primaryForeground = Color(0xFF0B2614);
  static const primarySoft = Color(0xFF1E3527);
  static const accent = Color(0xFFE0AD4F);
  static const accentSoft = Color(0xFF3A2E17);
  static const danger = Color(0xFFEF8274);
  static const dangerSoft = Color(0xFF3A1F1B);
  static const info = Color(0xFF8DB8E8);
  static const infoSoft = Color(0xFF1B2A3A);
  static const amber = Color(0xFFE8B561);
  static const amberSoft = Color(0xFF3A2E17);
  static const green = Color(0xFF8FD3A5);
  static const greenSoft = Color(0xFF1E3527);
  static const red = Color(0xFFF0978B);
  static const redSoft = Color(0xFF3A1F1B);
  static const blue = Color(0xFF8DB8E8);
  static const blueSoft = Color(0xFF1B2A3A);
  static const gray = Color(0xFFB7BFB4);
  static const graySoft = Color(0xFF262E28);
  static const star = Color(0xFFE8B84A);
  static const whatsapp = Color(0xFF25D366);
  static const onPhoto = Color(0xFFFFFFFF);
  static const scrim = Color(0x99000000);
  static const onAccent = Color(0xFF1A1305);
}

/// Every brand colour as a theme extension, light and dark, read with
/// `context.c.<name>` (the names are [AppColors]'). Widgets use these instead
/// of the constants so the whole app follows the chosen appearance.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.background,
    required this.foreground,
    required this.card,
    required this.muted,
    required this.mutedSoft,
    required this.border,
    required this.borderSoft,
    required this.primary,
    required this.primaryDark,
    required this.primaryForeground,
    required this.primarySoft,
    required this.accent,
    required this.accentSoft,
    required this.danger,
    required this.dangerSoft,
    required this.info,
    required this.infoSoft,
    required this.amber,
    required this.amberSoft,
    required this.green,
    required this.greenSoft,
    required this.red,
    required this.redSoft,
    required this.blue,
    required this.blueSoft,
    required this.gray,
    required this.graySoft,
    required this.star,
    required this.whatsapp,
    required this.onPhoto,
    required this.scrim,
    required this.onAccent,
  });

  final Color background;
  final Color foreground;
  final Color card;
  final Color muted;
  final Color mutedSoft;
  final Color border;
  final Color borderSoft;
  final Color primary;
  final Color primaryDark;
  final Color primaryForeground;
  final Color primarySoft;
  final Color accent;
  final Color accentSoft;
  final Color danger;
  final Color dangerSoft;
  final Color info;
  final Color infoSoft;
  final Color amber;
  final Color amberSoft;
  final Color green;
  final Color greenSoft;
  final Color red;
  final Color redSoft;
  final Color blue;
  final Color blueSoft;
  final Color gray;
  final Color graySoft;
  final Color star;
  final Color whatsapp;
  final Color onPhoto;
  final Color scrim;
  final Color onAccent;

  static const light = AppTokens(
    background: Color(0xFFF6F7F3),
    foreground: Color(0xFF0F1A14),
    card: Color(0xFFFFFFFF),
    muted: Color(0xFF6B7167),
    mutedSoft: Color(0xFF9AA094),
    border: Color(0xFFE3E6DD),
    borderSoft: Color(0xFFEEF1EA),
    primary: Color(0xFF1F6B3A),
    primaryDark: Color(0xFF19582F),
    primaryForeground: Color(0xFFF4FBF3),
    primarySoft: Color(0xFFE3F3E7),
    accent: Color(0xFFD8A23B),
    accentSoft: Color(0xFFFBEDD2),
    danger: Color(0xFFC0392B),
    dangerSoft: Color(0xFFFBE1DE),
    info: Color(0xFF2C6FB0),
    infoSoft: Color(0xFFDFEAF8),
    amber: Color(0xFF8A5A14),
    amberSoft: Color(0xFFFBEDD2),
    green: Color(0xFF19582F),
    greenSoft: Color(0xFFE3F3E7),
    red: Color(0xFF8A2418),
    redSoft: Color(0xFFFBE1DE),
    blue: Color(0xFF194D80),
    blueSoft: Color(0xFFDFEAF8),
    gray: Color(0xFF4B5048),
    graySoft: Color(0xFFECEDEA),
    star: Color(0xFFE0A92E),
    whatsapp: Color(0xFF25D366),
    onPhoto: Color(0xFFFFFFFF),
    scrim: Color(0x730C1710),
    onAccent: Color(0xFF0F1A14),
  );

  static const dark = AppTokens(
    background: Color(0xFF0F1512),
    foreground: Color(0xFFE6EDE7),
    card: Color(0xFF172019),
    muted: Color(0xFF9AAA9F),
    mutedSoft: Color(0xFF6F7F74),
    border: Color(0xFF2B3A31),
    borderSoft: Color(0xFF1F2A23),
    primary: Color(0xFF6FCB8C),
    primaryDark: Color(0xFF8FD3A5),
    primaryForeground: Color(0xFF0B2614),
    primarySoft: Color(0xFF1E3527),
    accent: Color(0xFFE0AD4F),
    accentSoft: Color(0xFF3A2E17),
    danger: Color(0xFFEF8274),
    dangerSoft: Color(0xFF3A1F1B),
    info: Color(0xFF8DB8E8),
    infoSoft: Color(0xFF1B2A3A),
    amber: Color(0xFFE8B561),
    amberSoft: Color(0xFF3A2E17),
    green: Color(0xFF8FD3A5),
    greenSoft: Color(0xFF1E3527),
    red: Color(0xFFF0978B),
    redSoft: Color(0xFF3A1F1B),
    blue: Color(0xFF8DB8E8),
    blueSoft: Color(0xFF1B2A3A),
    gray: Color(0xFFB7BFB4),
    graySoft: Color(0xFF262E28),
    star: Color(0xFFE8B84A),
    whatsapp: Color(0xFF25D366),
    onPhoto: Color(0xFFFFFFFF),
    scrim: Color(0x99000000),
    onAccent: Color(0xFF1A1305),
  );

  @override
  AppTokens copyWith() => this;

  @override
  AppTokens lerp(AppTokens? o, double t) {
    if (o == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppTokens(
      background: c(background, o.background),
      foreground: c(foreground, o.foreground),
      card: c(card, o.card),
      muted: c(muted, o.muted),
      mutedSoft: c(mutedSoft, o.mutedSoft),
      border: c(border, o.border),
      borderSoft: c(borderSoft, o.borderSoft),
      primary: c(primary, o.primary),
      primaryDark: c(primaryDark, o.primaryDark),
      primaryForeground: c(primaryForeground, o.primaryForeground),
      primarySoft: c(primarySoft, o.primarySoft),
      accent: c(accent, o.accent),
      accentSoft: c(accentSoft, o.accentSoft),
      danger: c(danger, o.danger),
      dangerSoft: c(dangerSoft, o.dangerSoft),
      info: c(info, o.info),
      infoSoft: c(infoSoft, o.infoSoft),
      amber: c(amber, o.amber),
      amberSoft: c(amberSoft, o.amberSoft),
      green: c(green, o.green),
      greenSoft: c(greenSoft, o.greenSoft),
      red: c(red, o.red),
      redSoft: c(redSoft, o.redSoft),
      blue: c(blue, o.blue),
      blueSoft: c(blueSoft, o.blueSoft),
      gray: c(gray, o.gray),
      graySoft: c(graySoft, o.graySoft),
      star: c(star, o.star),
      whatsapp: c(whatsapp, o.whatsapp),
      onPhoto: c(onPhoto, o.onPhoto),
      scrim: c(scrim, o.scrim),
      onAccent: c(onAccent, o.onAccent),
    );
  }
}

/// Earlier name for [AppTokens], kept so `context.palette` reads the same.
typedef AppPalette = AppTokens;

/// Short theme accessors: `context.cs.primary`, `context.tt.titleSmall`,
/// `context.palette.primarySoft`.
extension ThemeContext on BuildContext {
  ColorScheme get cs => Theme.of(this).colorScheme;
  TextTheme get tt => Theme.of(this).textTheme;

  /// The brand colours for the current appearance.
  AppTokens get c => Theme.of(this).extension<AppTokens>() ?? AppTokens.light;
  AppTokens get palette => c;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

/// The brand type scale as Material text roles. Sizes are the AppFont steps;
/// unstyled Text keeps Material's bodyMedium.
TextTheme _textTheme(TextTheme base, AppTokens k) => base
    .copyWith(
      headlineSmall: TextStyle(fontSize: AppFont.xxl, fontWeight: FontWeight.w800, height: 1.2),
      titleLarge: TextStyle(fontSize: AppFont.xl, fontWeight: FontWeight.w700, height: 1.25),
      titleMedium: TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w600, height: 1.3),
      titleSmall: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w700, height: 1.3),
      bodyLarge: TextStyle(fontSize: AppFont.base, height: 21 / 15),
      bodySmall: TextStyle(fontSize: AppFont.sm, height: 1.35),
      labelLarge: TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w600),
      labelMedium: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600),
      labelSmall: TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w700, letterSpacing: 0.2),
    )
    .apply(bodyColor: k.foreground, displayColor: k.foreground);

/// The app theme: system font and the brand palette, with every Material
/// colour role and component theme set so stock widgets match the brand.
ThemeData buildTheme([Brightness brightness = Brightness.light]) {
  final k = brightness == Brightness.dark ? AppTokens.dark : AppTokens.light;
  // Seeded so every role is filled, then pinned to the exact brand colours.
  final scheme = ColorScheme.fromSeed(
    seedColor: k.primary,
    dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    brightness: brightness,
  ).copyWith(
    primary: k.primary,
    onPrimary: k.primaryForeground,
    primaryContainer: k.primarySoft,
    onPrimaryContainer: k.primaryDark,
    secondary: k.accent,
    onSecondary: k.onAccent,
    secondaryContainer: k.accentSoft,
    onSecondaryContainer: k.amber,
    error: k.danger,
    // Dark danger is a light red (readable as text), so text on it is dark.
    onError: brightness == Brightness.dark ? const Color(0xFF2A0E0A) : Colors.white,
    errorContainer: k.dangerSoft,
    onErrorContainer: k.red,
    surface: k.card,
    onSurface: k.foreground,
    onSurfaceVariant: k.muted,
    surfaceContainerLowest: k.card,
    surfaceContainerLow: k.background,
    surfaceContainer: k.background,
    surfaceContainerHigh: k.borderSoft,
    surfaceContainerHighest: k.graySoft,
    outline: k.border,
    outlineVariant: k.borderSoft,
    surfaceTint: Colors.transparent,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: k.background,
    // Platform defaults: ink ripples and predictive-back transitions on
    // Android, Cupertino slides on iOS.
    dividerColor: k.border,
    extensions: [k],
  );
  final text = _textTheme(base.textTheme, k);
  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg));
  const buttonPadding = EdgeInsets.symmetric(vertical: 12, horizontal: 16);
  OutlineInputBorder field(Color c) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide(color: c));

  return base.copyWith(
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: k.background,
      foregroundColor: k.foreground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: k.foreground),
      // Status-bar icons that read on the app bar in either appearance.
      systemOverlayStyle: brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: k.primary,
        foregroundColor: k.primaryForeground,
        disabledBackgroundColor: k.primary.withValues(alpha: 0.5),
        disabledForegroundColor: k.primaryForeground.withValues(alpha: 0.8),
        padding: buttonPadding,
        minimumSize: const Size(0, 44),
        shape: buttonShape,
        textStyle: text.labelLarge,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: k.foreground,
        disabledForegroundColor: k.foreground.withValues(alpha: 0.5),
        side: BorderSide(color: k.border),
        padding: buttonPadding,
        minimumSize: const Size(0, 44),
        shape: buttonShape,
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: k.primary,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        minimumSize: const Size(0, 44),
        shape: buttonShape,
        textStyle: text.labelMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: k.card,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
      hintStyle: TextStyle(color: k.mutedSoft, fontSize: AppFont.base),
      helperStyle: TextStyle(fontSize: AppFont.xs, color: k.muted),
      errorStyle: TextStyle(fontSize: AppFont.xs, color: k.danger),
      helperMaxLines: 3,
      errorMaxLines: 3,
      border: field(k.border),
      enabledBorder: field(k.border),
      focusedBorder: field(k.primary),
      errorBorder: field(k.danger),
      focusedErrorBorder: field(k.danger),
      disabledBorder: field(k.borderSoft),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: k.card,
      selectedColor: k.primary,
      disabledColor: k.borderSoft,
      side: BorderSide(color: k.border),
      shape: const StadiumBorder(),
      labelStyle: text.labelMedium?.copyWith(color: k.foreground),
      secondaryLabelStyle: text.labelMedium?.copyWith(color: k.primaryForeground),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      showCheckmark: false,
      elevation: 0,
      pressElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: k.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: BorderSide(color: k.border),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: k.background,
      modalBackgroundColor: k.background,
      surfaceTintColor: Colors.transparent,
      showDragHandle: false, // per sheet, once each stops drawing its own
      // On tablets a sheet stays a comfortable width, centred.
      constraints: const BoxConstraints(maxWidth: 640),
      dragHandleColor: k.border,
      dragHandleSize: Size(40, 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: k.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      titleTextStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      contentTextStyle: text.bodyLarge?.copyWith(color: k.muted),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: k.foreground,
      contentTextStyle: text.bodyLarge?.copyWith(color: k.background),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? k.primary : k.border),
      thumbColor: WidgetStatePropertyAll(k.card),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: k.muted,
      titleTextStyle: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      subtitleTextStyle: text.bodySmall?.copyWith(color: k.muted),
    ),
    dividerTheme: DividerThemeData(color: k.border, thickness: 1, space: 1),
    badgeTheme: BadgeThemeData(
      // Badges keep a strong red fill in both appearances.
      backgroundColor: AppColors.danger,
      textColor: Colors.white,
      textStyle: text.labelSmall?.copyWith(fontSize: 10),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: k.primary),
    textSelectionTheme: TextSelectionThemeData(cursorColor: k.primary),
  );
}
