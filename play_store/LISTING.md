# SnapQuote — Google Play Store Launch Pack

Everything you need to upload **SnapQuote** to Google Play Console in ~20 minutes.

---

## 1. Copy-Paste Store Listing (ASO-Optimized)

- **App Name (max 30 chars):**
  `SnapQuote: Voice Invoice` *(24 chars)*
- **Short Description (max 80 chars):**
  `Speak a job & send branded PDF quotes, GST invoices & WhatsApp reminders fast.` *(78 chars)*
- **Category:** `Business` (or `Productivity`)
- **Tags:** `Invoicing`, `Business`, `Contractor`, `PDF`, `Productivity`
- **Full Description:**
```text
Stop losing Sunday evenings writing invoices.

SnapQuote is the 30-second voice-to-quote and invoice app built for solo tradespeople, contractors, and freelancers — electricians, plumbers, AC/HVAC techs, cleaners, handymen, and photographers.

SPEAK THE JOB. SEND THE QUOTE. GET PAID.
• 30-Second Voice Builder: Tap the mic and say "Quote AC deep clean $180 + gas refill $65 for Rahul Sharma 18% GST." SnapQuote parses line items, client, tax, and due date automatically.
• Branded PDF Quotes & Invoices: Export clean, client-ready PDF documents directly from your Android phone — no laptop required.
• 1-Tap Quote → Invoice: Turn approved estimates into invoices in one tap.
• WhatsApp Payment Chasers: Send polite Day 3, Day 7, and Day 14 overdue payment reminders with your payment link or UPI ID pre-filled.
• Client Book & Rate Card: Save repeat clients and standard service rates so every future quote takes seconds.
• Multi-Currency & Tax Ready: Supports USD, INR (GST), GBP (VAT), EUR (VAT), and AUD (GST).
• Offline-First & Private: Your quotes, clients, and rates stay stored securely on your device — works even on low-signal job sites.

ONE WON JOB PAYS FOR THE ENTIRE YEAR.
Download SnapQuote free and send your first 3 quotes/invoices before upgrading to Pro.
```

---

## 2. Visual Assets (Already Generated!)

- **App Icon (512×512 PNG):** `play_store/icon_512.png` (also copied into Android `mipmap-*/ic_launcher.png`)
- **Feature Graphic (1024×500 PNG):** `play_store/feature_graphic_1024x500.png`
- **Phone Screenshots (2–8 required, 16:9 or 9:16):** Capture from the running app (Home KPIs, 30s Voice Builder, Branded PDF Preview, Client Book & Rate Card, Pro Paywall).

---

## 3. Google Play Subscriptions Setup (RevenueCat-Ready)

Create these subscriptions in **Play Console → Monetize → Subscriptions**:

| Product ID | Billing Cycle | Free Trial | Price |
|---|---|---|---|
| `snapquote_pro_annual` | 1 Year | 7 days | `$79.99 / yr` (auto-localize INR/GBP/EUR) |
| `snapquote_pro_weekly` | 1 Week | 3 days | `$6.99 / wk` |
| `snapquote_pro_monthly` | 1 Month | None | `$19.99 / mo` |

Create 1 consumable in-app product:
- `voice_credits_50` → `$4.99` one-time

**Critical 2026 Android Retention Setting:**
In Play Console → Subscription Settings, turn ON:
- **Grace Period:** `14 days`
- **Account Hold:** `30 days`
*(Recovers ~15–20% of the 31% involuntary Google Play billing failures!)*

---

## 4. Play Console Forms Cheatsheet

- **Privacy Policy URL:** Host `play_store/privacy_policy.html` free via GitHub Pages (after replacing `support@snapquote.example`).
- **Data Safety:**
  - Data collected off-device: **No** (until you add Firebase/cloud sync or analytics)
  - Encrypted in transit: **Yes** (Play Billing / HTTPS links)
  - Account deletion: No account required; users clear data via *Reset Demo* or app storage settings.
- **Content Rating (IARC):** Utility / Productivity → **Everyone (PEGI 3 / E)**.
- **Ads:** **No**, app does not contain ads.
- **Target Audience:** **18+** (business tool).

---

## 5. Generate Your Upload Keystore & Build Signed `.aab`

Run once on your computer (back up `upload-keystore.jks` + passwords safely!):
```bash
keytool -genkey -v -keystore android/app/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
Create `android/key.properties` (DO NOT commit to git):
```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=upload-keystore.jks
```
Then build locally:
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### Or Use Automated GitHub Actions (`.github/workflows/android-release.yml`)
1. Push `/home/antigravity/snapquote` to a GitHub repo.
2. Add GitHub Secrets (`Settings → Secrets and variables → Actions`):
   - `ANDROID_KEYSTORE_BASE64` (`base64 -w0 android/app/upload-keystore.jks`)
   - `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`
   - `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` (optional, for automatic Internal Testing upload!)
3. Every push to `main` builds a **signed `.aab` + `.apk`** cleanly (and auto-uploads to Google Play Internal Testing once the service account secret is set).

---

## 6. Note for New Personal Play Accounts

Google requires **new personal Play Developer accounts** to run a **Closed Test with at least 12 testers opted in for 14 continuous days** before applying for Production access. Upload to **Closed Testing** first, recruit 12+ testers (friends, contractors, indie dev groups), then promote to Production!
