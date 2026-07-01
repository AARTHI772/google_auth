import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/auth_service.dart';
import '../utils/auth_error_messages.dart';

class PhoneLoginTab extends StatefulWidget {
  const PhoneLoginTab({super.key, required this.authService});

  final AuthService authService;

  @override
  State<PhoneLoginTab> createState() => _PhoneLoginTabState();
}

class _PhoneLoginTabState extends State<PhoneLoginTab> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _countryCodeController = TextEditingController(text: '+91');

  bool _isSendingOtp = false;
  bool _isVerifying = false;
  bool _otpSent = false;
  String? _verificationId;
  int? _resendToken;
  String? _errorMessage;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _countryCodeController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp({bool resend = false}) async {
    final localNumber = _phoneController.text.trim();
    if (localNumber.length < 10) {
      setState(() => _errorMessage = 'Enter a valid 10-digit mobile number.');
      return;
    }

    setState(() {
      _isSendingOtp = true;
      _errorMessage = null;
    });

    final phone = AuthService.normalizePhoneNumber(
      _countryCodeController.text.trim(),
      localNumber,
    );

    try {
      await widget.authService.sendPhoneOtp(
        phoneNumber: phone,
        forceResendingToken: resend ? _resendToken : null,
        onCodeSent: (verificationId, resendToken) {
          if (!mounted) return;
          setState(() {
            _verificationId = verificationId;
            _resendToken = resendToken;
            _otpSent = true;
          });
        },
        onFailed: (error) {
          if (!mounted) return;
          setState(() => _errorMessage = phoneAuthErrorMessage(error));
        },
      );
    } on FirebaseAuthException catch (e) {
      setState(() => _errorMessage = phoneAuthErrorMessage(e));
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) {
        setState(() => _isSendingOtp = false);
      }
    }
  }

  Future<void> _verifyOtp() async {
    final verificationId = _verificationId;
    if (verificationId == null) {
      setState(() => _errorMessage = 'Request OTP first.');
      return;
    }

    final code = _otpController.text.trim();
    if (code.length != 6) {
      setState(() => _errorMessage = 'Enter the 6-digit OTP.');
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      await widget.authService.verifyPhoneOtp(
        verificationId: verificationId,
        smsCode: code,
      );
    } on FirebaseAuthException catch (e) {
      setState(() => _errorMessage = phoneAuthErrorMessage(e));
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Sign in with your mobile number. Firebase will send a one-time password (OTP).',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 88,
              child: TextField(
                controller: _countryCodeController,
                decoration: const InputDecoration(
                  labelText: 'Code',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Mobile number',
                  hintText: '9876543210',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                enabled: !_otpSent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_otpSent) ...[
          TextField(
            controller: _otpController,
            decoration: const InputDecoration(
              labelText: 'OTP',
              hintText: '6-digit code',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (_errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _errorMessage!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (!_otpSent)
          FilledButton.icon(
            onPressed: _isSendingOtp ? null : () => _sendOtp(),
            icon: _isSendingOtp
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sms_outlined),
            label: Text(_isSendingOtp ? 'Sending OTP...' : 'Send OTP'),
          )
        else ...[
          FilledButton.icon(
            onPressed: _isVerifying ? null : _verifyOtp,
            icon: _isVerifying
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.verified_user_outlined),
            label: Text(_isVerifying ? 'Verifying...' : 'Verify & sign in'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _isSendingOtp ? null : () => _sendOtp(resend: true),
            child: const Text('Resend OTP'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _otpSent = false;
                _verificationId = null;
                _otpController.clear();
                _errorMessage = null;
              });
            },
            child: const Text('Change number'),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          'Real SMS needs Firebase Blaze billing. Free testing: add your number '
          'under Authentication → Phone → Phone numbers for testing. '
          'See FIREBASE_PHONE_SETUP.md.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
