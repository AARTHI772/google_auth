import 'package:firebase_auth/firebase_auth.dart';

/// User-friendly messages for Firebase Auth phone errors.
String phoneAuthErrorMessage(FirebaseAuthException error) {
  final message = error.message ?? '';
  final lower = message.toLowerCase();

  if (lower.contains('billing_not_enabled') || message.contains('17499')) {
    return 'Real SMS OTP requires Firebase Blaze (billing).\n\n'
        'Option A — Enable billing (for real +91 numbers):\n'
        'Firebase Console → Upgrade → Blaze plan\n'
        '(Link a billing account; SMS has small per-message cost.)\n\n'
        'Option B — Free testing (no billing):\n'
        'Authentication → Sign-in method → Phone →\n'
        'Phone numbers for testing → add +91 number + fixed OTP\n\n'
        'See FIREBASE_PHONE_SETUP.md';
  }

  if (error.code == 'operation-not-allowed' &&
      (lower.contains('region enabled') ||
          lower.contains('sms unable to be sent') ||
          message.contains('17006'))) {
    return 'SMS to this country is not allowed yet.\n\n'
        'In Firebase Console:\n'
        '1. Authentication → Sign-in method → enable Phone\n'
        '2. Authentication → Settings → SMS region policy\n'
        '3. Choose Allow (allowlist) → add India (IN)\n'
        '4. Save, wait 1–2 minutes, try again\n\n'
        'See FIREBASE_PHONE_SETUP.md in the project folder.';
  }

  if (error.code == 'invalid-phone-number') {
    return 'Invalid phone number. Use 10 digits without spaces (e.g. 9361947504).';
  }

  if (error.code == 'too-many-requests') {
    return 'Too many attempts. Wait a few minutes and try again.';
  }

  if (error.code == 'quota-exceeded') {
    return 'SMS quota exceeded. Use a test phone number in Firebase Console '
        'or try again later.';
  }

  if (error.code == 'invalid-verification-code') {
    return 'Wrong OTP. Check the code and try again.';
  }

  if (error.code == 'session-expired') {
    return 'OTP expired. Tap Resend OTP.';
  }

  return message.isNotEmpty ? message : 'Phone sign-in failed (${error.code}).';
}
