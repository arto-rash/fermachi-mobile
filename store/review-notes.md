# Notes for App Review and Google Play review

Paste the "Notes" block into App Store Connect (App Review Information → Notes) and Play Console (App content → App access → "All or some functionality is restricted", add instructions).

## Review accounts

Two dedicated accounts on production, on Fermachi's **test numbers**. A test number never receives an SMS: the confirmation code is always `000000`, so a reviewer can also sign up again or reset the password without a phone.

| Role | Phone | Password |
|---|---|---|
| Farmer | 050 000 00 02 | `<set by the owner, typed only into App Store Connect / Play Console>` |
| Tractor owner (approved) | 050 000 00 03 | `<set by the owner, typed only into App Store Connect / Play Console>` |

**Before submitting, the owner should:**
1. Set each password: in the app, on Daxil ol, tap "Şifrəni unutmusunuz?", enter the number, use the code `000000` and choose a password. Never write the passwords in this repo.
2. Sign in as the tractor owner, open Traktorlarım and add a tractor based near the farmer's area (base location, radius, at least the "Şum" work), so the review job can be taken.
3. Sign in as the farmer and add a farm (Təsərrüfatlarım) near that tractor.

## Notes block (copy as is, fill in the two passwords)

```
Fermachi is a tractor-sharing app for Azerbaijan: farmers order tractor work (ploughing, sowing, spraying...), and the first tractor owner nearby takes the job.

Sign in with a phone number and password (the "+994" country code is preselected):
- Farmer: 050 000 00 02, password: ________
- Tractor owner: 050 000 00 03, password: ________
These are test numbers: no SMS is sent, and any confirmation code is 000000.

To try the main flow:
1. As the farmer, tap "Traktor çağır", pick a work (e.g. Şum), keep the farm on the map, choose "İndi" and tap "Göndər".
2. Sign out (Profil → Çıxış), sign in as the tractor owner. The job appears on Əsas; tap "Qəbul et".
3. Back as the farmer, the job shows who took it and a "Kartla ödə" button.

Payments: the farmer pays for a real-world service (tractor work done on their field). Payment opens the payment provider's hosted card page; no digital goods or subscriptions are sold in the app, so in-app purchase does not apply. FermachiAI (the farming assistant) is free.

Account deletion: Profil → scroll to the bottom → "Hesabı sil". Also on the web: https://fermachi.com/delete-account

The app's language follows the phone (Azerbaijani, English, Russian) and can be changed in Profil → Dil.
```

## Contact for the reviewer

App Store Connect asks for a contact name, phone and email. Use a real person who can answer during review. Support details are in Admin → Əlaqə on the website.
