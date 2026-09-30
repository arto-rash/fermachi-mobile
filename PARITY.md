# Parity with the RN app (`../mobile`)

Status: ✅ ported · 🟡 partial · ⬜ not yet

## Phase 0 — foundation
- ✅ theme tokens, design system (`components/ui.tsx` → `widgets/ui.dart`)
- ✅ i18n (966 keys × az/en/ru, generated, key parity enforced)
- ✅ API client, error handling, all endpoint groups (`lib/services.ts` → `data/api.dart`)
- ✅ wire models (generated from `lib/types.ts`)
- ✅ auth, secure storage (same keys), onboarding flag, locale persistence
- ✅ router + onboarding/auth gate, tab shell with raised "+" and services sheet, header badges
- ✅ query cache (TanStack-style keys, invalidation, infinite lists, polling)

## Phase 1 — core flows
- ✅ onboarding slides · login · register wizard (OTP, role, sectors, seller, photo crop, map) · forgot password
- ✅ home / marketplace (banners, FermachiAI, weather, auctions, search, shelves, near-me, category sheet)
- ✅ listing detail (gallery, video, contact reveal) · my listings · manage listing (status, photos, premium, delete)
- ✅ create / edit listing wizard (category, photos, video, auction terms + condition report, city)
- ✅ book wizard (book a listing / post an open request) · orders list · booking detail (negotiation, escrow pay, all panels)
- ✅ profile (avatar, email, seller/VÖEN, language, links, sign out, delete account)
- ✅ realtime (Reverb/Pusher protocol, user channel) · FCM push · visit beacon

## Phase 2 — the rest
- ✅ messages list · conversation (realtime, attachments)
- ✅ FermachiAI list + chat (streaming over the user channel, markdown, `fermachi:` links, paywall)
- ✅ notifications · support (FAQ, chat, rating, contact block) · open requests (near-me, claim, capability gate)
- ✅ farms tab + farm form (point or polygon map) · equipment list + form (type-to-function gating)
- ✅ weather · billing · legal
- ✅ auctions list · my auctions · sale · lot (bid sheet, SIMA gate, live bids on `auction.{id}`)
- ✅ admin console (stats, moderation + photo removal, support inbox/thread, conversation oversight)
- ✅ demo walkthrough

Known RN bug not carried over: RN calls `t("common.ok")`, which no locale defines.
The Flutter dictionaries add `common.ok` (az "Oldu", en "OK", ru "ОК").

## Phase 3 — delight & polish
- ✅ all 24 pool delights (`widgets/delights/`: kit + core + groups A/B/C), boot loader, ambient travelers, admin demo panel
- ✅ coach-mark tour overlay (`widgets/tour_overlay.dart`, targets via `TourTarget`), replay from Profile
- ✅ app icon (iOS + Android adaptive/monochrome) and launch screen from the RN brand assets
- ✅ builds: iOS simulator; Android debug + release APK (`flutter build apk --release --no-tree-shake-icons --dart-define-from-file=env/prod.json`), run on an Android 15 emulator
- ⬜ iOS device/TestFlight build (needs an Apple Developer account + signing) · Play-ready release signing (needs a keystore)

`flutter test test/delight_shots_test.dart` renders every delight to `build/delight_shots/` for visual checks.
