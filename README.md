# Fermachi mobile app (Flutter)

The Fermachi phone app for iOS and Android, on the same Laravel backend as the
web dashboard. Azerbaijani first, with English and Russian (az / en / ru).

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

Regenerate after changing the sources (Node needed; run `npm install` in `tool/` once):

```bash
node tool/gen_models.cjs tool/wire_types.ts lib/data/models.g.dart   # wire types (edit tool/wire_types.ts)
dart run slang                                                              # i18n/*.json → lib/core/i18n/strings*.g.dart
node tool/gen_mdi.cjs <pub-cache>/material_design_icons_flutter-*/lib/icon_map.dart  # MDI codepoints
```

`i18n/{az,en,ru}.i18n.json` is the source of the app's text (slang, config in
`slang.yaml`). Every key must exist in all three (`flutter test` checks). Counts
use plural forms, e.g. `"bids(plural)": {"one": "{n} ставка", "few": …, "many": …}`;
Russian needs one/few/many, az and en one/other.

## Push

Firebase config files are not committed. Add `ios/Runner/GoogleService-Info.plist`
and `android/app/google-services.json` from the Firebase console; without them
push is disabled and the app still updates live over the WebSocket.

## Links and sharing

Share buttons (listing, auction lot, sale, news article) share the public
`https://fermachi.com/...` URL. Incoming links are routed by `lib/core/deep_links.dart`
(`/marketplace/:id` → `/listing/:id`, `/auctions/:id`, `/auctions/sales/:slug`,
`/blog/:slug` → `/news/:slug`); a link that arrives before sign-in opens after it.

The app side is configured (Android intent filter with `autoVerify`, iOS
`Runner.entitlements` associated domains). For the OS to hand links to the app,
the web must serve the verification files, which it does once two Vercel env
vars are set (until then they 404):

- `APPLE_TEAM_ID`: the Apple Developer team that signs the app
  (serves `/.well-known/apple-app-site-association`). The iOS target also needs
  that team as its signing team.
- `ANDROID_CERT_SHA256`: SHA-256 fingerprint of the **release** signing key
  (serves `/.well-known/assetlinks.json`), e.g.
  `keytool -list -v -keystore release.jks | grep SHA256`. Comma-separate several.

Test without verification: `adb shell am start -a android.intent.action.VIEW -d https://fermachi.com/marketplace/1 com.fermachi.mobile`.

## Structure

- `lib/core/` env, API client, auth, storage, i18n, theme, format, geo, cities, realtime, push, query cache
- `lib/data/` models (generated) and endpoints (`api.dart`)
- `lib/features/<area>/` screens, one folder per area of the app
- `lib/widgets/` the design system and shared components

## Store release

`tool/release.sh ios|android` builds against production (`env/prod.json`, refuses a
non-https API) with `--no-tree-shake-icons`; bump the `+build` in `pubspec.yaml`
for every upload.

- Android: release is signed by the upload key in `android/key.properties`
  (gitignored: `storeFile`, `storePassword`, `keyAlias`, `keyPassword`); without
  it, release falls back to the debug key. Play App Signing holds the app key.
- iOS: iPhone only. Set the Team ID in `ios/ExportOptions.plist` (and in Xcode
  signing), then `flutter build ipa`. Push (`aps-environment`) and the privacy
  manifest (`Runner/PrivacyInfo.xcprivacy`) are in place; permission prompts are
  localized in `Runner/{az,en,ru}.lproj/InfoPlist.strings`.

## Not done yet

- Apple Developer account and signing team (TestFlight / App Store).
- Push needs the Firebase project files (see REALTIME.md in the workspace root).
- App links need `APPLE_TEAM_ID` and `ANDROID_CERT_SHA256` on Vercel (see Links and sharing).
- `MAPTILER_KEY` in `env/prod.json` (empty = public OSM tiles).
