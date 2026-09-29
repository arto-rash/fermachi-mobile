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

### Web (UI testing only)

```bash
flutter build web --debug --dart-define-from-file=env/web.local.json   # API on :8010
python3 -m http.server 3020 --directory build/web
```

Push and the map picker (WebView) are native-only; everything else runs.

### iOS on a slow connection

CocoaPods clones the whole `firebase-ios-sdk` repo for each Firebase pod. The
Podfile builds those pods from a sparse checkout instead, when one exists at
`~/development/firebase-ios-sdk` (or `$FIREBASE_IOS_SDK`). Match the tag to
`firebase_sdk_version!` in the `firebase_core` plugin:

```bash
git clone --depth 1 --filter=blob:none --sparse --branch CocoaPods-12.19.0 \
  https://github.com/firebase/firebase-ios-sdk.git ~/development/firebase-ios-sdk
cd ~/development/firebase-ios-sdk && git sparse-checkout add FirebaseCore \
  FirebaseCoreInternal FirebaseCoreExtension FirebaseInstallations FirebaseMessaging Interop
```

Swift Package Manager is disabled (`flutter config --no-enable-swift-package-manager`)
for the same reason.

## Generated code

Regenerate after changing the sources (Node needed, uses the RN app's TypeScript):

```bash
node tool/gen_models.cjs ../mobile/lib/types.ts lib/data/models.g.dart   # wire types
node tool/gen_i18n.cjs                                                      # i18n/*.json → strings.g.dart
node tool/gen_mdi.cjs <pub-cache>/material_design_icons_flutter-*/lib/icon_map.dart  # MDI codepoints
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
