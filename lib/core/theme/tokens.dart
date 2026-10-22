import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Design tokens: the "E · Tarla" palette (paper, olive, wheat), the same
/// values as the web's globals.css so the brand reads identically.
abstract final class AppColors {
  static const background = Color(0xFFF6F1E7);
  static const foreground = Color(0xFF1F2A17);
  static const card = Color(0xFFFFFFFF);
  static const muted = Color(0xFF67635A);
  static const mutedSoft = Color(0xFF9C9684);
  static const border = Color(0xFFDCD2BE);
  static const borderSoft = Color(0xFFEFE8DA);

  static const primary = Color(0xFF2D4A1E);
  static const primaryDark = Color(0xFF223916);
  static const primaryForeground = Color(0xFFF6F1E7);
  static const primarySoft = Color(0xFFE4EDD5);

  static const accent = Color(0xFFF2C66D);
  static const accentSoft = Color(0xFFFBEBC6);

  static const danger = Color(0xFFA8361F);
  static const dangerSoft = Color(0xFFF6E0D6);

  static const info = Color(0xFF2E5E86);
  static const infoSoft = Color(0xFFDCE7EE);

  // Status pills.
  static const amber = Color(0xFF9A4A1C);
  static const amberSoft = Color(0xFFF6E2D2);
  static const green = Color(0xFF376B25);
  static const greenSoft = Color(0xFFE4EDD5);
  static const red = Color(0xFF8A2418);
  static const redSoft = Color(0xFFF6DDD5);
  static const blue = Color(0xFF254E73);
  static const blueSoft = Color(0xFFDCE7EE);
  static const gray = Color(0xFF4E5A42);
  static const graySoft = Color(0xFFEFE8DA);

  static const white = Color(0xFFFFFFFF);
  static const star = Color(0xFFE0A92E);
  static const surface2 = Color(0xFFEFE8DA);
  static const subtle = Color(0xFF4E5A42);
  static const onAccent = Color(0xFF1F2A17);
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

/// Flat (18 Oct 2026, the founders' call): no shadows anywhere. Surfaces are
/// told apart by their 1px border in `c.border`. The names stay so a lift
/// can come back in one place.
abstract final class AppShadow {
  static const List<BoxShadow> card = [];
  static const List<BoxShadow> listing = [];
  static const List<BoxShadow> raised = [];
  static const List<BoxShadow> primary = [];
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
    required this.surface2,
    required this.subtle,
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

  /// A second, warmer surface ("saman"): soft panels, neutral tags.
  final Color surface2;

  /// Secondary text that reads stronger than [muted].
  final Color subtle;

  static const light = AppTokens(
    background: Color(0xFFF6F1E7),
    foreground: Color(0xFF1F2A17),
    card: Color(0xFFFFFFFF),
    muted: Color(0xFF67635A),
    mutedSoft: Color(0xFF9C9684),
    border: Color(0xFFDCD2BE),
    borderSoft: Color(0xFFEFE8DA),
    primary: Color(0xFF2D4A1E),
    primaryDark: Color(0xFF223916),
    primaryForeground: Color(0xFFF6F1E7),
    primarySoft: Color(0xFFE4EDD5),
    accent: Color(0xFFF2C66D),
    accentSoft: Color(0xFFFBEBC6),
    danger: Color(0xFFA8361F),
    dangerSoft: Color(0xFFF6E0D6),
    info: Color(0xFF2E5E86),
    infoSoft: Color(0xFFDCE7EE),
    amber: Color(0xFF9A4A1C),
    amberSoft: Color(0xFFF6E2D2),
    green: Color(0xFF376B25),
    greenSoft: Color(0xFFE4EDD5),
    red: Color(0xFF8A2418),
    redSoft: Color(0xFFF6DDD5),
    blue: Color(0xFF254E73),
    blueSoft: Color(0xFFDCE7EE),
    gray: Color(0xFF4E5A42),
    graySoft: Color(0xFFEFE8DA),
    star: Color(0xFFE0A92E),
    whatsapp: Color(0xFF25D366),
    onPhoto: Color(0xFFFFFFFF),
    scrim: Color(0x8C14180E),
    onAccent: Color(0xFF1F2A17),
    surface2: Color(0xFFEFE8DA),
    subtle: Color(0xFF4E5A42),
  );

  static const dark = AppTokens(
    background: Color(0xFF12160E),
    foreground: Color(0xFFF1ECE0),
    card: Color(0xFF1C2216),
    muted: Color(0xFFA9A592),
    mutedSoft: Color(0xFF7C7969),
    border: Color(0xFF323B29),
    borderSoft: Color(0xFF252C1E),
    primary: Color(0xFFB9D69A),
    primaryDark: Color(0xFFCFE3B8),
    primaryForeground: Color(0xFF12160E),
    primarySoft: Color(0xFF26331C),
    accent: Color(0xFFF2C66D),
    accentSoft: Color(0xFF3A2F17),
    danger: Color(0xFFEF8B74),
    dangerSoft: Color(0xFF3A1F18),
    info: Color(0xFF9CC2E0),
    infoSoft: Color(0xFF1A2733),
    amber: Color(0xFFEE9A6A),
    amberSoft: Color(0xFF3A2418),
    green: Color(0xFF9BCB7A),
    greenSoft: Color(0xFF22301A),
    red: Color(0xFFF09A88),
    redSoft: Color(0xFF3A1F18),
    blue: Color(0xFF9CC2E0),
    blueSoft: Color(0xFF1A2733),
    gray: Color(0xFFC9C6B4),
    graySoft: Color(0xFF252C1E),
    star: Color(0xFFF2C66D),
    whatsapp: Color(0xFF25D366),
    onPhoto: Color(0xFFFFFFFF),
    scrim: Color(0x99000000),
    onAccent: Color(0xFF1F2A17),
    surface2: Color(0xFF252C1E),
    subtle: Color(0xFFC9C6B4),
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
      surface2: c(surface2, o.surface2),
      subtle: c(subtle, o.subtle),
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

/// The two typefaces: Onest for text, Geologica for headlines, prices and
/// the brand word. Both cover Azerbaijani (Ə ə), Cyrillic and ₼.
abstract final class AppFonts {
  static const text = 'Onest';
  static const display = 'Geologica';
}

/// A Geologica headline or big number (the design's "d" / "num" styles):
/// 40 hero, 30 screen title, 20 section (w700).
TextStyle displayStyle({double size = 30, FontWeight weight = FontWeight.w800, Color? color, double? height}) => TextStyle(
  fontFamily: AppFonts.display,
  fontSize: size,
  fontWeight: weight,
  letterSpacing: size >= 24 ? -0.6 : -0.3,
  height: height ?? (size >= 24 ? 1.06 : 1.2),
  color: color,
);

/// The small uppercase label above a title ("SƏNİN SİFARİŞİN").
TextStyle eyebrowStyle({Color? color, double size = 12}) =>
    TextStyle(fontSize: size, fontWeight: FontWeight.w800, letterSpacing: 1.4, color: color);

/// The brand type scale as Material text roles. Sizes are the AppFont steps;
/// unstyled Text keeps Material's bodyMedium. Headlines use Geologica.
TextTheme _textTheme(TextTheme base, AppTokens k) => base
    .copyWith(
      displaySmall: displayStyle(size: 40),
      headlineMedium: displayStyle(size: 30),
      headlineSmall: displayStyle(size: AppFont.xxl, height: 1.15),
      titleLarge: displayStyle(size: 20, weight: FontWeight.w700),
      titleMedium: TextStyle(fontFamily: AppFonts.text, fontSize: AppFont.lg, fontWeight: FontWeight.w700, height: 1.3),
      titleSmall: TextStyle(fontFamily: AppFonts.text, fontSize: AppFont.md, fontWeight: FontWeight.w700, height: 1.3),
      bodyLarge: TextStyle(fontFamily: AppFonts.text, fontSize: AppFont.base, height: 21 / 15),
      bodySmall: TextStyle(fontFamily: AppFonts.text, fontSize: AppFont.sm, height: 1.35),
      labelLarge: TextStyle(fontFamily: AppFonts.text, fontSize: AppFont.base, fontWeight: FontWeight.w700),
      labelMedium: TextStyle(fontFamily: AppFonts.text, fontSize: AppFont.sm, fontWeight: FontWeight.w600),
      labelSmall: TextStyle(fontFamily: AppFonts.text, fontSize: AppFont.xs, fontWeight: FontWeight.w700, letterSpacing: 0.2),
    )
    .apply(bodyColor: k.foreground, displayColor: k.foreground);

/// The app theme: Onest/Geologica and the brand palette, with every Material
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
    fontFamily: AppFonts.text,
    scaffoldBackgroundColor: k.background,
    // Platform defaults: ink ripples and predictive-back transitions on
    // Android, Cupertino slides on iOS.
    dividerColor: k.border,
    extensions: [k],
  );
  final text = _textTheme(base.textTheme, k);
  // Buttons are pills (E · Tarla); 48 tall by default, 54 in bottom bars.
  const buttonShape = StadiumBorder();
  const buttonPadding = EdgeInsets.symmetric(vertical: 12, horizontal: 20);
  OutlineInputBorder field(Color c) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c));

  return base.copyWith(
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: k.background,
      foregroundColor: k.foreground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      // Titles sit left, with the back button, as on the web.
      centerTitle: false,
      titleTextStyle: TextStyle(fontFamily: AppFonts.text, fontSize: 17, fontWeight: FontWeight.w700, color: k.foreground),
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
        minimumSize: const Size(0, 48),
        shape: buttonShape,
        textStyle: text.labelLarge,
        elevation: 0,
        shadowColor: Colors.transparent,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: k.foreground,
        disabledForegroundColor: k.foreground.withValues(alpha: 0.5),
        side: BorderSide(color: k.border),
        backgroundColor: k.card,
        padding: buttonPadding,
        minimumSize: const Size(0, 48),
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
      contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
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
      labelStyle: text.labelMedium?.copyWith(color: k.foreground, fontSize: 14),
      secondaryLabelStyle: text.labelMedium?.copyWith(color: k.primaryForeground, fontSize: 14),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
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
      // Count badges are red with white text, as on the web.
      backgroundColor: k.danger,
      textColor: Colors.white,
      textStyle: text.labelSmall?.copyWith(fontSize: 10),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: k.primary),
    textSelectionTheme: TextSelectionThemeData(cursorColor: k.primary),
  );
}
