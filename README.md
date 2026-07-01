# Student Portal — Flutter + Firebase

Sign in with **Google** or **Phone OTP**, then save and view **student details** in Cloud Firestore.

## Features

- Google Sign-In (Firebase Auth)
- Phone number + SMS OTP login
- Student profile form (name, roll number, course, department, etc.)
- Profile home screen with edit
- Data stored per user in Firestore: `students/{uid}`

## Project structure

```
lib/
  main.dart                 # App routing: auth → profile → home
  models/student.dart
  services/auth_service.dart
  services/student_service.dart
  screens/login_screen.dart
  screens/student_form_screen.dart
  screens/home_screen.dart
  widgets/phone_login_tab.dart
  config/google_web_client_id.dart
  firebase_options.dart
```

## Firebase setup

### 1. Authentication

Enable in [Firebase Console](https://console.firebase.google.com/) → **Authentication** → **Sign-in method**:

| Provider | Required |
|----------|----------|
| **Google** | Yes |
| **Phone** | Yes |

**Phone SMS issues?** See [FIREBASE_PHONE_SETUP.md](FIREBASE_PHONE_SETUP.md): **17499 BILLING_NOT_ENABLED** → upgrade to **Blaze** or use **test phone numbers**; **17006** → enable **India (IN)** in SMS region policy.

For **Phone** testing without SMS cost, add test numbers under Phone → **Phone numbers for testing**.

### 2. Cloud Firestore

1. **Build** → **Firestore Database** → **Create database** (start in test mode for development)
2. **Rules** tab → paste rules from `firestore.rules` in this project (users can only read/write their own `students/{uid}` document)
3. **Publish** rules

### 3. Android (Google + Phone)

- `android/app/google-services.json` — configured
- SHA-1 / SHA-256 in Firebase — see `FIREBASE_ANDROID_SETUP.md`
- Web client ID in `lib/config/google_web_client_id.dart` and `strings.xml`

### 4. Phone OTP on Android

- SHA fingerprints must be in Firebase (same as Google)
- Physical device or emulator with Google Play services works best
- For quick tests, use Firebase **test phone numbers** (fixed OTP)

## Run

```powershell
cd c:\auth_firebase
flutter pub get
flutter run
```

## User flow

1. **Login** — Phone OTP tab (default) or Google tab
2. **Student form** — first-time users fill required fields
3. **Home** — view profile; edit via app bar; sign out

## Example test phone (Firebase Console)

| Phone | OTP |
|-------|-----|
| +91 9999999999 | 123456 |

(Add your own under Authentication → Phone → testing)

## Dependencies

- `firebase_core`, `firebase_auth`, `google_sign_in`, `cloud_firestore`
