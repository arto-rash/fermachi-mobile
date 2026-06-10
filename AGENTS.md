# Fermachi Mobile — agent notes

Expo **SDK 54** client for the Fermachi API. The SDK is pinned to 54 to match the
Expo Go app on the test device (Expo Go runs exactly one SDK — newer *and* older projects
are rejected). **Expo changes fast — read the exact versioned docs at
https://docs.expo.dev/versions/v54.0.0/ before writing native code.** If you bump the SDK,
update Expo Go to the same version (or use a dev/EAS build).

Setup specifics already handled here:
- `main` is `expo-router/entry`; no `babel.config.js` (babel-preset-expo auto-configures
  reanimated/worklets).
- Reanimated 4 needs `react-native-worklets` (installed).
- `expo-image` has no config plugin on SDK 54 — keep it out of `app.json` `plugins`.
- `.npmrc` sets `legacy-peer-deps=true` (benign react-dom peer mismatch in the Expo graph).
- Managed workflow: no `android/`/`ios/` folders. `npm run android/ios` uses `expo start`.

Architecture, features, and run instructions live in [README.md](README.md).
Key files: `lib/api.ts` (axios + token), `lib/auth.tsx` (auth context), `lib/services.ts`
(typed endpoints), `app/_layout.tsx` (providers + auth gate), `app/(tabs)/_layout.tsx`
(role-adaptive tabs).

Checks: `npx tsc --noEmit`, `npx expo-doctor`, `npx expo export --platform ios`.
Install with `npm install --legacy-peer-deps` (benign react-dom peer mismatch in the
Expo 56 graph).
