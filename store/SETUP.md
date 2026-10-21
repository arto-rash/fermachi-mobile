# Getting Fermachi into the App Store and Google Play: your part

The code side is ready (Part A). These accounts must be created by you, in this order. Each step says what it costs and what to send back.

## 1. Apple Developer Program ($99 per year)

1. **Choose organization, not individual.** With an organization account the App Store shows **"Fermachi"** as the seller. An individual account shows your personal name and can't be moved to a company later without a transfer.
2. An organization needs a **D-U-N-S number** (free, takes a few days to two weeks). Check or request it here: https://developer.apple.com/enroll/duns-lookup/
   - You also need the company's legal name and address exactly as registered, a website (fermachi.com), and a work email on that domain.
3. Enrol: https://developer.apple.com/programs/enroll/ (sign in with an Apple ID that has two-factor authentication).
4. Once approved, open https://developer.apple.com/account → Membership details and copy the **Team ID** (10 characters, like `AB12CD34EF`).

**Send me:** the Team ID.

## 2. Google Play Console ($25 once)

1. Sign up: https://play.google.com/console/signup
2. **Choose an organization account** (needs the same D-U-N-S number).
   - New **personal** accounts must run a closed test with at least **12 testers for 14 days** before they may publish.
   - Organization accounts are exempt.
3. Google verifies the identity, which can take a few days.

**Send me:** nothing yet. I'll tell you when to create the app record and upload.

## 3. Firebase (free), for push notifications

1. https://console.firebase.google.com → Add project → name it "Fermachi". Google Analytics is not needed; switch it off.
2. **Add an iOS app** with bundle ID `com.fermachi.mobile`. Download **`GoogleService-Info.plist`**.
3. **Add an Android app** with package name `com.fermachi.mobile`. Download **`google-services.json`**.
4. **APNs key**, after step 1 is done:
   1. In https://developer.apple.com/account/resources/authkeys create a key with "Apple Push Notifications service (APNs)" ticked, and download the **`.p8`** file. It can be downloaded only once; keep it safe.
   2. Note its Key ID.
   3. In Firebase → Project settings → Cloud Messaging → Apple app configuration, upload the `.p8` with the Key ID and your Team ID.
5. **Server key:** Firebase → Project settings → Service accounts → Generate new private key. This downloads a JSON file. The server uses it to send pushes (`FCM_CREDENTIALS`).

**Send me:** `GoogleService-Info.plist`, `google-services.json` and the service-account JSON. Don't post these in public chats.

## 4. MapTiler (free plan)

1. Sign up at https://cloud.maptiler.com
2. Account → API keys → create a key. Restrict it to the app if offered, or leave it open for now.

**Send me:** the API key.

## 5. Back up the Android upload key (do this now)

`~/fermachi-release/` on this Mac holds the Android **upload keystore**, and `mobile/android/key.properties` holds its passwords.
- Copy both into your password manager or another safe place.
- Without them you can't update the Android app until Google resets the upload key, which needs a support request and takes days.
- Never commit them to git (they're already ignored).

## 6. Review accounts (before submitting)

Set the passwords of the two review accounts (050 000 00 02 farmer, 050 000 00 03 tractor owner) yourself and prepare their data, as in `review-notes.md`. Type the passwords only into App Store Connect and Play Console.

---

## Checklist of what to send back

- [ ] Apple Team ID
- [ ] `GoogleService-Info.plist`
- [ ] `google-services.json`
- [ ] Firebase service-account JSON
- [ ] MapTiler API key

## Part B: what I'll do next

1. **Firebase in the apps and push on the server:**
   - put the Team ID into the iOS project;
   - add the two Firebase files;
   - set `FCM_CREDENTIALS` on the server, and check that a push arrives on a real phone.
2. Add the MapTiler key to the production build.
3. Build the iOS archive and the Android bundle with `tool/release.sh`.
4. **App links:** set `APPLE_TEAM_ID` and `ANDROID_CERT_SHA256` (from Play App Signing) on Vercel, so fermachi.com links open the app. Then check that both verify.
5. **Store records:** create the App Store Connect app and the Play app, paste the listing (`listing.az.md`, `listing.en.md`, `listing.ru.md`), the privacy answers (`privacy-answers.md`) and the review notes, and add the screenshots.
6. **Testing and review:**
   1. TestFlight (iOS) and an internal test track (Android). You try it on your phones.
   2. Submit both for review.
