import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../config/google_web_client_id.dart';

typedef PhoneCodeSent = void Function(
  String verificationId,
  int? resendToken,
);

class AuthService {
  AuthService({FirebaseAuth? firebaseAuth})
      : _auth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
  bool _googleSignInReady = false;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> _ensureGoogleSignIn() async {
    if (_googleSignInReady) return;

    await GoogleSignIn.instance.initialize(
      serverClientId:
          isGoogleWebClientIdConfigured ? googleWebClientId : null,
    );
    _googleSignInReady = true;
  }

  Future<UserCredential?> signInWithGoogle() async {
    if (kIsWeb) {
      return _auth.signInWithPopup(GoogleAuthProvider());
    }

    await _ensureGoogleSignIn();

    try {
      final GoogleSignInAccount account =
          await GoogleSignIn.instance.authenticate();
      final GoogleSignInAuthentication googleAuth = account.authentication;

      if (googleAuth.idToken == null) {
        throw StateError(
          'Google did not return an ID token. Check Firebase SHA keys and '
          'google-services.json, then rebuild.',
        );
      }

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      return _auth.signInWithCredential(credential);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      if (e.code == GoogleSignInExceptionCode.clientConfigurationError) {
        throw StateError(
          'Google Sign-In is not configured. See FIREBASE_ANDROID_SETUP.md.',
        );
      }
      rethrow;
    }
  }

  /// Sends an SMS OTP. [phoneNumber] must be E.164 format (e.g. +919876543210).
  Future<void> sendPhoneOtp({
    required String phoneNumber,
    required PhoneCodeSent onCodeSent,
    required void Function(FirebaseAuthException error) onFailed,
    int? forceResendingToken,
  }) async {
    final completer = Completer<void>();

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      forceResendingToken: forceResendingToken,
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
      verificationFailed: (FirebaseAuthException e) {
        onFailed(e);
        if (!completer.isCompleted) {
          completer.completeError(e);
        }
      },
      codeSent: (String verificationId, int? resendToken) {
        onCodeSent(verificationId, resendToken);
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
      codeAutoRetrievalTimeout: (_) {},
    );

    return completer.future;
  }

  Future<UserCredential> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return _auth.signInWithCredential(credential);
  }

  static String normalizePhoneNumber(String countryCode, String localNumber) {
    final digitsOnly = localNumber.replaceAll(RegExp(r'\D'), '');
    final code = countryCode.startsWith('+') ? countryCode : '+$countryCode';
    return '$code$digitsOnly';
  }

  Future<void> signOut() async {
    final user = _auth.currentUser;
    final usedGoogle = user?.providerData.any(
          (info) => info.providerId == 'google.com',
        ) ??
        false;

    if (!kIsWeb && usedGoogle) {
      try {
        await _ensureGoogleSignIn();
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    await _auth.signOut();
  }
}
