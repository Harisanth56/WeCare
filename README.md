# WeCare — Age With Dignity

*(TECHNOVA 26 | IDEATEK – Age With Dignity | Flutter Cross-Platform App)*

**WeCare** is a compassionate, WCAG AAA high-contrast elderly-care ecosystem built with a single Flutter codebase spanning **Mobile** (Seniors, Remote Children, Youth Volunteers) and **Desktop/Web** (Ward RWA Admin & Live Ecosystem Split View).

## Key Features

- **Two-Mode Adaptive Senior UI (`Simple` vs `Intermediate`) + 3-Way Safe Switcher:** Zero-scroll 4-button Voice-First mode for tech-shy elders, Guided Visual mode for independent seniors, plus Child remote Mode Lock and confirmation-guarded switching.
- **Agentic Hybrid Voice Mitr:** Continuous voice & 1-tap phrase chips (`flutter_tts` + `speech_to_text`), powered by optional Gemini API (`--dart-define`) with instant deterministic offline fallback.
- **Zero-App Linked Neighbours & `$0` WhatsApp-First SOS Cascade:** 3-second Safe-Cancel countdown, local siren, automatic push to Child & RWA Admin, native `tel:` SIM call, pre-filled `wa.me` WhatsApp SOS, Just-in-Time Medical Card, and Missed 10:30 AM Check-In detection.
- **Silver Wisdom Two-Way Dignity Exchange:** Seniors share lifetime skills (*Math Tutoring, Traditional Cooking, Basic Woodworking, Stories*) from their seat and receive friendly help (*₹0 Digital Payments / UPI Practice, Tech Setup*) from RWA-verified youth volunteers, with a guilt-free **Resting Today** toggle.
- **Safe Digital Helper:** Indian scam SMS & spoken live-call (*Digital Arrest*, *Bank KYC*, *Electricity Cut*, *UPI Cashback PIN*) analyzer + Risk-Free ₹0 UPI Practice Sandbox.
- **3-Tier Trusted Service Delivery:** RWA-verified fixed-rate partners (e.g., ₹150 Plumber), optional volunteer safety escort, and **Cash on Delivery** or **Child Pays Remotely**.

## Secure API Key Setup (Never Commit Keys)

No API keys are stored in source control. Voice Mitr works **100% offline** by default using deterministic intent routing.

To optionally enable online Gemini intent classification:
1. Copy `dart_defines.example.json` to `dart_defines.json` (already listed in `.gitignore`).
2. Put your key inside `dart_defines.json`:
   ```json
   {
     "GEMINI_API_KEY": "your-actual-key"
   }
   ```
3. Run Flutter with:
   ```bash
   flutter run --dart-define-from-file=dart_defines.json
   ```

## Running Tests & Static Analysis

```bash
flutter analyze
flutter test
```
