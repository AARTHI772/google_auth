# Fix: "package certificate hash" / Google Sign-In on Android

Your debug app uses this certificate. **Add both fingerprints** in Firebase, then **re-download** `google-services.json`.

## Step 1 — Add SHA fingerprints in Firebase

1. Open [Firebase Console](https://console.firebase.google.com/) → project **fir-auth-43e01**
2. **Project settings** (gear) → **Your apps** → Android app `com.example.auth_firebase`
3. Click **Add fingerprint** and add **both**:

**SHA-1**
```
7D:2B:E3:A0:8A:D4:D3:99:12:D4:10:59:C8:F1:E8:76:18:6A:63:E8
```

**SHA-256**
```
55:79:B2:86:3B:1D:47:3F:D3:63:79:ED:E3:79:C0:AB:7B:2A:B8:12:4C:85:64:9D:ED:62:98:68:A6:F2:C4:9C
```

## Step 2 — Enable Google sign-in

1. **Build** → **Authentication** → **Sign-in method**
2. Enable **Google** → set support email → **Save**

## Step 3 — Web client ID

1. **Project settings** → **Your apps** → **Web** app
2. Copy **Web client ID** (`....apps.googleusercontent.com`)
3. Paste into `lib/config/google_web_client_id.dart`:

```dart
const String googleWebClientId = 'YOUR_ID.apps.googleusercontent.com';
```

4. Paste the **same value** in `android/app/src/main/res/values/strings.xml`:

```xml
<string name="default_web_client_id" translatable="false">YOUR_ID.apps.googleusercontent.com</string>
```

## Step 4 — Update google-services.json

After steps 1–2, **download** `google-services.json` again from Firebase (Android app settings).

The new file should include `oauth_client` entries (not empty `[]`).

Replace: `android/app/google-services.json`

## Step 5 — Rebuild

```powershell
cd c:\auth_firebase
flutter clean
flutter pub get
flutter run
```

## Regenerate SHA (another PC / release keystore)

```powershell
cd c:\auth_firebase\android
.\gradlew signingReport
```

Add every SHA-1 and SHA-256 you use to Firebase.
