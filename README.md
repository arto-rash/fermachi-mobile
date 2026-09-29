# Fermachi — Flutter app

The Flutter port of the Expo/React Native app in `../mobile`. Same backend,
same screens, same strings (az / en / ru), same design tokens.

## Run

```bash
flutter pub get
# local API (php artisan serve on :8000; Android emulator maps localhost → 10.0.2.2)
flutter run --dart-define-from-file=env/local.json
# production API
flutter run --dart-define-from-file=env/prod.json
```

## Generated code

Regenerate after changing the sources (Node needed, uses the RN app's TypeScript):

```bash
node tool/gen_models.cjs ../mobile/lib/types.ts lib/data/models.g.dart   # wire types
node tool/gen_i18n.cjs                                                      # i18n/*.json → strings.g.dart
```

`i18n/strings_{az,en,ru}.i18n.json` is now the source of the app's text:
every key must exist in all three or generation fails.

## Push

Firebase config files are not committed. Add `ios/Runner/GoogleService-Info.plist`
and `android/app/google-services.json` from the Firebase console; without them
push is disabled and the app still updates live over the WebSocket.

## Structure

- `lib/core/` env, API client, auth, storage, i18n, theme, format, geo, cities, realtime, push, query cache
- `lib/data/` models (generated) and endpoints (`api.dart`)
- `lib/features/<area>/` screens, mirroring the RN `app/` routes
- `lib/widgets/` the design system and shared components
- `PARITY.md` what is ported and what is not yet
