# Privacy answers for the stores

Ready answers for Apple's **App Privacy** form (App Store Connect → App Privacy) and Google's **Data safety** form (Play Console → App content). They describe what the app really does as of version 1.0.0.

Facts behind them:
- **No analytics, advertising or crash-reporting SDKs.** The app ships Firebase Cloud Messaging for push only. There is no tracking and no ads.
- **Login is a phone number and a password.** The number is confirmed once by SMS.
- **Card payments run on the payment provider's own page.** The app and server never see or store card numbers; Fermachi keeps only the payment record (amount, status).
- **Service providers** that process data on Fermachi's behalf:
  - the SMS gateway (ATL, phone number);
  - the AI model provider (OpenRouter, FermachiAI messages and photos the user attaches);
  - the weather provider (OpenWeather, coordinates of a farm);
  - map tiles and place search (MapTiler / OpenStreetMap, map area and search text);
  - Firebase (push token).

  These are not "sharing" or "tracking" in either store's terms.
- **All traffic is HTTPS.**
- **Account deletion:** in the app, Profil → Hesabı sil; on the web, https://fermachi.com/delete-account. The account is closed and personal data anonymised.

---

## Apple: App Privacy

**Do you or your third-party partners collect data from this app?** Yes.

**Is any data used to track the user?** No (no data is linked with third-party data for advertising, and nothing is shared with data brokers).

Data types to tick. For **every** one, the answers are:
- **Linked to the user's identity:** Yes.
- **Used for tracking:** No.
- **Purpose:** App Functionality (plus Customer Support where noted).

| Category | Data type | What it is in Fermachi |
|---|---|---|
| Contact Info | Name | Account name |
| Contact Info | Phone Number | Login and contact between farmer and owner |
| Contact Info | Email Address | Optional, for notifications |
| Location | Precise Location | Farm pins and field boundaries, the tractor's base, device location when the user taps "my location" or asks for weather |
| User Content | Photos or Videos | Profile photo, photos in chat and support, photos sent to FermachiAI |
| User Content | Other User Content | Chat messages, support messages, FermachiAI questions, reviews and ratings, job notes |
| User Content | Customer Support | Support conversations (purpose: Customer Support) |
| Identifiers | User ID | Account ID |
| Identifiers | Device ID | Push notification token |
| Purchases | Purchase History | Tractor jobs and their payments (amounts, status) |
| Sensitive Info | Sensitive Info | Owner/driver approval documents: ID card photo, FIN, driving licence |

Not collected: financial info (card data stays with the payment provider), health, browsing history, search history, contacts, diagnostics, usage data, advertising data.

---

## Google Play: Data safety

**Does your app collect or share any of the required user data types?** Yes.

**Is all of the user data collected by your app encrypted in transit?** Yes.

**Do you provide a way for users to request that their data is deleted?** Yes. In the app: Profil → Hesabı sil. On the web: https://fermachi.com/delete-account.

**Shared with third parties:** No. Service providers acting on Fermachi's behalf don't count as sharing.

For **each** type below:
- **Collected:** Yes.
- **Shared:** No.
- **Processed ephemerally:** No.
- **Required or optional:** as marked.
- **Purpose:** App functionality, Account management where noted.

| Category | Data type | Required? | Purpose |
|---|---|---|---|
| Personal info | Name | Required | App functionality, Account management |
| Personal info | Phone number | Required | App functionality, Account management |
| Personal info | Email address | Optional | Account management |
| Personal info | Other info (ID card photo, FIN, driving licence) | Optional (tractor owners only) | App functionality (account approval) |
| Location | Precise location | Optional | App functionality |
| Photos and videos | Photos | Optional | App functionality |
| Messages | Other in-app messages | Optional | App functionality |
| Financial info | Purchase history | Optional | App functionality |
| App info and performance | (none) | | |
| Device or other IDs | Device or other IDs (push token) | Optional | App functionality |

Not collected: contacts, calendar, health, web browsing, app activity analytics, audio, files.
