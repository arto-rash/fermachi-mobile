# Fermachi — Mobile

React Native (Expo SDK 56) mobile client for **Fermachi**, the "Uber for tractors"
marketplace targeting Azerbaijan. It talks to the Laravel + Sanctum API in
[`../hello-farmer-backend`](../hello-farmer-backend) and mirrors the web app in
[`../hello-farmer-web`](../hello-farmer-web).

## Stack

- **Expo SDK 54** / React Native 0.81 / React 19 (pinned to match the Expo Go app, which
  only runs one SDK at a time)
- **expo-router** — file-based navigation (typed routes)
- **@tanstack/react-query** — server state, caching, optimistic refetch
- **axios** — HTTP with a Sanctum bearer-token interceptor
- **expo-secure-store** — encrypted token persistence
- **@expo/vector-icons** (Ionicons), **expo-image**
- Design tokens mirrored from the web app's palette (green `#1f6b3a`, AZN currency)

## Roles & features

The UI adapts to the signed-in user's role (`farmer` / `owner` / `operator` / `admin`):

| Area | Farmer | Owner | Operator |
|------|--------|-------|----------|
| **Home** | Discover available tractors, browse by service, quick "request a service" | Fleet dashboard: pending/active/earnings + requests needing action | Assigned jobs |
| **Bookings** | Own requests with status filters | Incoming requests | Assigned jobs |
| **Booking detail** | Cancel, pay, review | Accept (+ assign tractor & quote), decline, start, complete (+ invoice), review | Start, complete |
| **Farms** | CRUD farms (region presets w/ coordinates) | — | — |
| **Fleet** | — | Add tractors, toggle availability, delete | — |
| **Messages** | Per-booking chat threads (polled) | ✓ | ✓ |
| **Notifications** | Bell w/ unread badge, mark read / mark all | ✓ | ✓ |
| **Profile** | Account info, sign out | ✓ | ✓ |

Auth (login / register with role picker), token bootstrap, and global 401 → sign-out
are handled in [`lib/auth.tsx`](lib/auth.tsx).

## Project layout

```
app/                       expo-router routes
  _layout.tsx              providers (QueryClient, Auth, SafeArea, Gesture) + auth gate
  (auth)/                  login, register
  (tabs)/                  role-adaptive tab bar: index(home), bookings, farms,
                           fleet, messages, profile
  tractor/[id].tsx         public tractor detail + "request"
  book.tsx                 create-booking flow (modal)
  booking/[id].tsx         full lifecycle + accept/complete/review/pay/cancel sheets
  farm/new.tsx             add farm (modal)
  fleet/new.tsx            add tractor (modal)
  fleet/[id].tsx           tractor management
  conversation/[id].tsx    chat thread
  notifications.tsx
components/                ui.tsx (design system), cards.tsx (domain), Brand.tsx
lib/                       api.ts, services.ts, auth.tsx, query.ts, types.ts, format.ts
theme/                     colors, spacing, status-tone mapping
```

## Running

```bash
# 1. install (uses --legacy-peer-deps because of a benign react-dom peer mismatch
#    in the Expo 56 dependency graph)
npm install --legacy-peer-deps

# 2. point the app at your API (see API base resolution below)
cp .env.example .env        # edit EXPO_PUBLIC_API_BASE_URL if needed

# 3. start Metro
npx expo start              # then scan the QR in Expo Go
# on a separate / isolated Wi-Fi (or if the phone can't reach Metro), use a tunnel:
npx expo start --tunnel
```

> **Expo Go SDK:** this project is pinned to **SDK 54** to match the Expo Go app on the
> device. Expo Go runs exactly one SDK; bumping the SDK here requires a matching Expo Go.

Make sure the backend is up: in `../hello-farmer-backend`, `php artisan serve`
(listens on `:8000`). Seeded demo accounts (password `password`):
`farmer@fermachi.test`, `owner@fermachi.test`, `operator@fermachi.test`,
`admin@fermachi.test`. The login screen has one-tap buttons to fill them.

### API base URL resolution

`lib/api.ts` resolves the base URL in this order:

1. `EXPO_PUBLIC_API_BASE_URL` env var
2. `app.json` → `expo.extra.apiBaseUrl`
3. A localhost default, auto-remapped per platform:
   - **Android emulator** → `10.0.2.2` (the host loopback)
   - **iOS simulator** → `localhost`
   - **Physical device** → inferred from the Metro host (your LAN IP)

For a physical device, the most reliable option is to set
`EXPO_PUBLIC_API_BASE_URL=http://<your-LAN-ip>:8000`.

## Quality checks

```bash
npx tsc --noEmit     # typecheck (clean)
npx expo-doctor      # project/dependency checks (18/18)
npx expo export --platform ios --output-dir dist   # full bundle check
```

## Notes & roadmap

- **Payments** use the backend's stub gateway, which marks payments completed instantly.
- **Messaging** is REST + polling (15–30s). The backend has DB tables ready for a
  realtime transport (Reverb/Pusher) — swap polling for a socket when that lands.
- **Push tokens**: `NotificationApi.registerDevice` is wired to `/device-tokens`; hook it
  up to `expo-notifications` to register a real Expo push token on launch.
- **Location**: discovery uses the user's saved `home_lat/lng` for radius search. Add
  `expo-location` for live "near me" search.
