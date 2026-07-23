# ZmaQR Mobile — Developer README

> **Quick-start guide for resuming development.**  
> This file documents the full architecture, every screen, and all features so you can jump back in without wasting tokens or time.

---

## 🚀 How to Run

```bash
cd d:\ZmaQR\zmaqr_mobile
flutter run -d chrome --release --web-port 8080 --web-hostname 127.0.0.1
```

Then open: **http://127.0.0.1:8080/**

> **Note:** The app renders inside a **390×844 iPhone-sized viewport** centered on a dark background for a native mobile look on web.

---

## 🗂️ Project Structure

```
zmaqr_mobile/
├── lib/
│   ├── main.dart                        # App entry, routing state machine
│   ├── models/
│   │   ├── payment_profile.dart         # PaymentProfile + BankInfo + AppUser models
│   │   └── saved_contact.dart           # SavedContact model (for Contacts tab)
│   ├── services/
│   │   └── storage_service.dart         # ALL storage logic (SharedPreferences)
│   │                                      Also contains the full Pakistani banks list
│   ├── screens/
│   │   ├── splash_screen.dart           # Animated logo splash
│   │   ├── onboarding_screen.dart       # 3-slide onboarding carousel
│   │   ├── auth_screen.dart             # Email sign-in form
│   │   ├── otp_screen.dart              # OTP verification (simulated)
│   │   ├── username_screen.dart         # @handle picker
│   │   ├── pin_lock_screen.dart         # PIN + Biometric unlock screen
│   │   └── dashboard/
│   │       ├── dashboard_shell.dart     # BottomNav wrapper (4 tabs)
│   │       ├── home_view.dart           # Main dashboard — Hero card + profiles list
│   │       ├── contacts_view.dart       # Saved contacts list (swipe to delete)
│   │       ├── universal_qr_view.dart   # Unified QR for all profiles
│   │       ├── add_profile_view.dart    # Add / Edit profile form + theme picker
│   │       ├── profile_detail_view.dart # Single profile QR detail card
│   │       ├── qr_scanner_view.dart     # Camera QR scanner (mobile_scanner)
│   │       ├── settings_view.dart       # Profile settings, PIN toggle, logout
│   │       ├── privacy_settings_view.dart # Privacy options
│   │       └── payer_flow_view.dart     # Payer-side flow
│   └── widgets/
│       └── bank_logo.dart               # Reusable BankLogo widget (rounded image)
├── assets/
│   └── bank-logos/                      # PNG/JPG logos for all supported banks
└── pubspec.yaml
```

---

## 🔑 Key Concepts

### App Routing (`main.dart`)
The app uses a **simple state machine** with a `_step` string variable:

| `_step` value | Screen shown |
|---|---|
| `splash` | `SplashScreen` |
| `onboarding` | `OnboardingScreen` |
| `auth` | `AuthScreen` |
| `otp` | `OtpScreen` |
| `username` | `UsernameScreen` |
| `lock` | `PinLockScreen` |
| `dashboard` | `DashboardShell` |

No named routes. All navigation is done via `setState(() => _step = '...')`.

### Storage Keys (`storage_service.dart`)
All data is stored in `SharedPreferences`:

| Key | What it stores |
|---|---|
| `zmaqr_profiles_v4` | List of `PaymentProfile` as JSON |
| `zmaqr_session_v2` | `AppUser` object as JSON |
| `zmaqr_pin` | The user's 4-digit PIN string |
| `zmaqr_pin_enabled` | `bool` — is PIN lock on? |
| `zmaqr_contacts_v1` | List of `SavedContact` as JSON |

---

## 🏦 Supported Banks & Wallets

All defined as `const` in `StorageService.pakistanBanks`:

**Commercial Banks:** HBL, Meezan, UBL, Bank Alfalah, MCB, Standard Chartered, NBP, Faysal Bank, Habib Metro, Bank Al Habib, Askari Bank, Soneri Bank, Bank of Punjab, Silk Bank, JS Bank, Sindh Bank, Summit Bank, First Women Bank, Bank of Khyber, SAMBA, SME Bank, Zarai Taraqiati Bank, Industrial Development Bank

**Digital Wallets / Fintech:** JazzCash, Easypaisa, NayaPay, Sadapay, UPaisa, HBL Konnect, TimePey, Oraan, PaisaYaar, Nakhuda

**Microfinance:** NRSP, Mobilink Microfinance, Khushhali, Apna Microfinance

**Raast:** Raast (SBP)

---

## ✨ Feature List

### ✅ Core Features
- **Multi-profile QR Generation** — Add unlimited bank/wallet accounts, each gets a unique QR
- **Default Method Hero Card** — The starred account shows as a big gradient card at the top
- **Universal QR** — One QR encodes ALL your payment profiles (center FAB button)
- **Staggered List Animation** — Cards slide up with a 80ms stagger delay on load
- **Confetti Celebration** — Confetti bursts when you add your first profile

### ✅ Security
- **PIN Lock** — 4-digit PIN screen blocks the app on startup
- **Biometric Unlock** — Fingerprint/FaceID via `local_auth` — auto-triggers on lock screen; fallback to PIN on web
- **Session Persistence** — User stays logged in across refreshes

### ✅ Custom Card Themes
When adding/editing a profile, a **horizontal gradient carousel** lets you pick a card color:

| Theme Name | Gradient Colors |
|---|---|
| Default | Bank's own primary color |
| Ocean Blue | `#00C6FF` → `#0072FF` |
| Cyberpunk | `#FF007A` → `#7928CA` |
| Midnight Dark | `#141E30` → `#243B55` |
| Sunset | `#FF416C` → `#FF4B2B` |
| Emerald | `#11998E` → `#38EF7D` |
| Gold | `#BF953F` → `#FCF6BA` |

The `customTheme` field is stored on `PaymentProfile` as a comma-separated hex string, e.g. `"FF007A,7928CA"`.

### ✅ QR Scanner & Contacts
- **Camera scanner** using `mobile_scanner` package
- Scans any ZmaQR payment QR → parses `Name`, `Bank/Wallet`, `Account/IBAN`
- Shows a **"Save to Contacts" bottom sheet** — swipe to confirm
- Saved contacts appear in the **Contacts tab** (second nav item)
- **Swipe-to-delete** contacts with a red dismiss background

### ✅ Bottom Navigation Layout (Native Flutter UI)
```
[ Profiles ] [ Contacts ] ──── 🔮 QR ──── [ Analytics ] [ Settings ]
                                 ↑
                    Floating above a circular notch cut
```
The app uses Flutter's native `FloatingActionButton` + `BottomAppBar` with `CircularNotchedRectangle()`. 
- **5 Tabs Total:** Added a new **Analytics tab** to show payment profile statistics.
- **Active Indicator:** Tabs feature a smooth animated top-border purple highlight when active.

### ✅ User Profile & Avatar
- Users can upload a custom profile picture using the **`image_picker`** package in the Settings tab.
- The image is compressed, encoded as `base64`, and instantly saved to local storage via `SharedPreferences`.
- The avatar renders globally on both the Settings screen and the Home dashboard header.

---

## 📦 Dependencies

```yaml
qr_flutter: ^4.1.0          # QR code rendering
shared_preferences: ^2.3.2  # Local storage
share_plus: ^10.1.0         # Share/export QR images
google_fonts: ^6.2.1        # Premium typography
confetti: ^0.7.0            # Celebration confetti animation
local_auth: ^2.3.0          # Fingerprint / FaceID
mobile_scanner: ^5.2.3      # Camera QR scanner
```

---

## 🎨 Design System

| Token | Value |
|---|---|
| Primary Purple | `#6C5CE7` |
| Dark Text | `#0F172A` |
| Medium Text | `#64748B` |
| Light Text | `#94A3B8` |
| Border Color | `#E2E8F0` |
| Page Background | `#F8FAFC` |
| Font (Primary) | `Plus Jakarta Sans` |
| Font (Mono/Numbers) | `Space Grotesk` |

---

## ⚠️ Known Limitations (Web Build)

1. **Biometrics** — `local_auth` silently falls back to PIN on Chrome (no native bridge). Works fully on Android/iOS builds.
2. **Camera** — `mobile_scanner` needs camera permission. Works on `127.0.0.1` (localhost = secure context). May fail on non-HTTPS deployments.
3. **`withOpacity` warnings** — Many `deprecated_member_use` warnings exist; use `.withValues(alpha: x)` in a future cleanup pass.
4. **OTP** — The OTP is simulated (any 6-digit code works). Replace with a real backend for production.

---

## 🔧 Quick Fixes / Common Tasks

### Add a new bank
1. Open `lib/services/storage_service.dart`
2. Add a `BankInfo(...)` entry to the `pakistanBanks` list
3. Drop the logo PNG into `assets/bank-logos/`
4. Register the new asset path in `pubspec.yaml` under `assets:`

### Add a new premium theme
Open `lib/screens/dashboard/add_profile_view.dart` → find `_premiumThemes` list → add:
```dart
{'name': 'Your Theme Name', 'value': 'HEXCOLOR1,HEXCOLOR2'},
```

### Change the default seed profiles
Open `lib/services/storage_service.dart` → find `static final List<PaymentProfile> seedProfiles` → modify entries.

### Reset all app data (for testing)
Call `StorageService.resetApp()` — this clears all SharedPreferences keys.

### Run a full analysis check
```bash
cd d:\ZmaQR\zmaqr_mobile
flutter analyze
```

---

*Last updated: July 2026*
