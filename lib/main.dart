import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/router.dart';
import 'app/session_effects.dart';
import 'app/welcome_intro.dart';
import 'core/tour.dart';
import 'core/auth.dart';
import 'core/i18n/i18n_runtime.dart' show AppLocale;
import 'core/i18n/locale.dart';
import 'core/onboarding.dart';
import 'core/query.dart' show queryRetry;
import 'core/storage.dart';
import 'core/theme/theme_mode.dart';
import 'core/theme/tokens.dart';
import 'widgets/delights/ambient.dart';
import 'widgets/tour_overlay.dart';
import 'widgets/delights/celebrate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Phones stay portrait; tablets may rotate.
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final shortest = view.physicalSize.shortestSide / view.devicePixelRatio;
  if (shortest < 600) await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await Prefs.init();
  // Failed fetches retry on network trouble only (see queryRetry).
  final container = ProviderContainer(retry: queryRetry);
  // Restore persisted state before the first frame decides where to go.
  await container.read(localeProvider.notifier).restore();
  unawaited(container.read(onboardingProvider.notifier).restore());
  unawaited(container.read(authProvider.notifier).bootstrap());

  runApp(UncontrolledProviderScope(container: container, child: const FermachiApp()));
}

class FermachiApp extends ConsumerWidget {
  const FermachiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    final strings = ref.watch(stringsProvider);
    return MaterialApp.router(
      title: 'Fermachi',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: router,
      // Flutter's own strings (Copy/Paste, tooltips, pickers) in the app language.
      locale: Locale(locale.name),
      supportedLocales: [for (final l in AppLocale.values) Locale(l.name)],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // Large system text is honoured up to 1.4×, past which fixed layouts
      // (cards, the tab bar) can't grow further without breaking.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.4,
        child: L10nScope(
          strings: strings,
          locale: locale,
          child: SessionEffects(
            router: router,
            child: Stack(
              children: [
                child!,
                // Background life for members (never intercepts touches).
                // Paused while the tour runs, so nothing crosses the spotlight.
                if (ref.watch(authProvider).signedIn && !ref.watch(tourProvider.select((s) => s.running))) const AmbientDelights(),
                const CelebrationLayer(),
                const WelcomeIntro(),
                const TourOverlay(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
