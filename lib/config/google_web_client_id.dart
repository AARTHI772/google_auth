/// Web OAuth 2.0 client ID (required for Google Sign-In on Android).
///
/// How to get it:
/// 1. [Firebase Console](https://console.firebase.google.com/) → project **fir-auth-43e01**
/// 2. **Authentication** → **Sign-in method** → enable **Google** → Save
/// 3. **Project settings** (gear) → **Your apps** → **Add app** → **Web** (if you have no Web app)
/// 4. Copy **Web client ID** (ends with `.apps.googleusercontent.com`)
/// 5. Paste below, then **re-download** `google-services.json` and replace
///    `android/app/google-services.json` (it should contain `oauth_client` with `client_type: 3`)
///
/// Or: Google Cloud Console → APIs & Services → Credentials → OAuth 2.0 Client IDs → Web client
const String googleWebClientId =
    '1057911718633-0084asf8jbq9slbuonols1kp2qgk13mo.apps.googleusercontent.com';

bool get isGoogleWebClientIdConfigured =>
    googleWebClientId.isNotEmpty &&
    googleWebClientId.contains('.apps.googleusercontent.com');
