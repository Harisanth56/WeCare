# WeCare — Age With Dignity

*(TECHNOVA 26 | IDEATEK – Age With Dignity | Flutter Cross-Platform App)*

**WeCare** is an online-first, WCAG AAA high-contrast elderly-care ecosystem built in **Flutter** spanning **Mobile** (Seniors, Remote Children, RWA-Verified Youth Volunteers) and **Desktop/Web** (Ward RWA Admin & Live Ecosystem Split View) — with **offline-capable local mobile medicine push alarms** so a senior never misses a pill even without Wi-Fi.

## Key Features

- **Calm Craft UI & Onboarding:** Editorial `Outfit` + `Work Sans` typography (`google_fonts`), `430px` phone-framed mobile layout on desktop browsers, Welcome Screen, Zero-Password Senior QR Handshake & 3-Step Setup, Child/Volunteer/Admin Auth, and Volunteer RWA KYC Gate.
- **Two-Mode Adaptive Senior UI (`Simple` vs `Intermediate`) + 3-Way Safe Switcher:** Zero-scroll 4-button Voice-First mode for tech-shy elders, Guided Visual mode with circular medicine progress ring, plus Child remote Mode Lock.
- **Offline Mobile Medicine Push Notifications:** `flutter_local_notifications` + `timezone` schedule exact on-device daily reminders (`8:00 AM`, `1:00 PM`, `8:30 PM`) with `"I Took This ✓"` quick actions that sync back to Supabase once online.
- **Agentic Hybrid Voice Mitr:** Natural TTS (`flutter_tts` calibrated per Web/Mobile) + `speech_to_text`, optional online Gemini API (`--dart-define`) + deterministic offline intent routing.
- **Zero-App Linked Neighbours & `$0` WhatsApp-First SOS Cascade:** 3-second Safe-Cancel countdown, local siren, `tel:` SIM call, pre-filled `wa.me` WhatsApp SOS, Just-in-Time Medical Card, and Missed 10:30 AM Check-In detection.
- **Silver Wisdom Two-Way Dignity Exchange:** Seniors share lifetime skills (*Math, Traditional Cooking, Woodworking, Stories*) ↔ receive friendly help (*₹0 Digital Payments / UPI Practice*) from RWA-verified youth volunteers, with a guilt-free **Resting Today** toggle.
- **Safe Digital Helper:** Scam SMS & spoken live-call (*Digital Arrest*, *Bank KYC*, *UPI Cashback PIN*) analyzer + Risk-Free ₹0 UPI Sandbox.

## Secure Supabase & Gemini Setup (`$0` Free Tier — Never Commit Keys)

1. Create a free project at **https://supabase.com**.
2. Open **SQL Editor** in Supabase and run [supabase/schema.sql](supabase/schema.sql) (creates tables, RLS policies, Realtime publications, and Ward 12 sample data).
3. Copy `dart_defines.example.json` to `dart_defines.json` (**already ignored by `.gitignore`**) and paste your keys:
   ```json
   {
     "SUPABASE_URL": "https://your-project.supabase.co",
     "SUPABASE_ANON_KEY": "your-anon-key",
     "GEMINI_API_KEY": "your-optional-gemini-key"
   }
   ```
4. Run Flutter safely:
   ```bash
   flutter run --dart-define-from-file=dart_defines.json
   ```

*(If `dart_defines.json` is omitted, the app runs smoothly in local interactive demo mode.)*

## Running Tests & Static Analysis

```bash
flutter analyze
flutter test
```
