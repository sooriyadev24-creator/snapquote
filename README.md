# SnapQuote — Voice-to-Quote & Invoice App (Flutter Android)

A monetization-first Android utility built for **solo tradespeople & freelancers** (electricians, plumbers, HVAC/AC techs, cleaners, handymen, photographers).

Built around **late-2026 subscription benchmarks** (RevenueCat State of Subscription Apps 2026 & Adapty SOIS 2026):
- **Utilities retention edge**: 58.1% first-renewal retention (vs. 30.3% Health & Fitness) and 73.6% weekly-plan revenue share.
- **Hard-capped paywall**: 3 free documents -> Pro paywall (5.1× higher Day-35 download-to-paid conversion than freemium).
- **Retention moat**: Offline Client Book, reusable Rate Card, sent quotes/invoices, and WhatsApp Day 3/7/14 overdue payment chasers.
- **No fragile native plugin deps**: Zero third-party plugin conflicts — uses a tiny native Kotlin `MethodChannel` (`MainActivity.kt`) for offline JSON storage, Android `SpeechRecognizer` voice dictation, `PrintManager` branded PDF generation, native Share Sheet, and direct WhatsApp (`wa.me`) links.

## Features
- **30-Second Voice Builder**: Tap mic (native Android SpeechRecognizer) or type naturally (`"Quote AC deep clean $180 + gas refill $65 for Rahul Sharma 18% GST"`). Parses type, client, items, tax, and due date offline.
- **Branded PDF Export**: Uses Android `WebView` + `PrintManager` to generate print/save-ready PDF quotes and invoices.
- **1-Tap Quote → Invoice**: Convert approved quotes into invoices and track `Paid`, `Pending`, and `Overdue` KPIs live.
- **1-Tap WhatsApp Chasers**: Day 3 friendly nudge, Day 7 follow-up, and Day 14 final reminder pre-filled with payment link / UPI ID.
- **Multi-Currency + Tax**: Instant toggle for `USD`, `INR (GST)`, `GBP (VAT)`, `EUR (VAT)`, and `AUD (GST)`.
- **Paywall + Built-in $1K/Week Revenue Calculator**: Sandbox-ready subscription plans (Annual `$79.99/yr`, Weekly `$6.99/wk`, Monthly `$19.99/mo`) plus consumable AI Voice Credits pack.

## Wiring Real Google Play Billing (RevenueCat)
1. Add `purchases_flutter` to `pubspec.yaml` and configure your Google Play app inside RevenueCat.
2. In `lib/screens/paywall_screen.dart`, replace `_activateSandbox()` with `Purchases.purchasePackage(package)`.
3. **Critical Android Fix**: In Google Play Console → Monetization → Subscriptions, enable **14-day Grace Period** and **30-day Account Hold** to recover the ~31% involuntary Android billing failures.
4. For production multi-device cloud sync, add Firebase Auth + Firestore (or keep offline-first + Pro Cloud Backup).

## Local Commands
```bash
flutter analyze
flutter test
flutter build apk --release
```
The release APK outputs to `build/app/outputs/flutter-apk/app-release.apk`.
