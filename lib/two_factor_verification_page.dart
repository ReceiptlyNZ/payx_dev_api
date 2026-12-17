import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:anywhereservice/controller.dart';
import 'package:kite/kite_ui.dart';

/// Full-page wrapper (kept for route compatibility)
class TwoFactorVerificationPage extends StatelessWidget {
  const TwoFactorVerificationPage({super.key});

  // (WIP) Builds full-page wrapper for 2FA verification dialog
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Center(child: TwoFactorVerificationDialog()),
    );
  }
}

/// Dialog widget for 2FA verification (shown as overlay)
class TwoFactorVerificationDialog extends StatefulWidget {
  const TwoFactorVerificationDialog({super.key});

  @override
  _TwoFactorVerificationDialogState createState() =>
      _TwoFactorVerificationDialogState();
}

class _TwoFactorVerificationDialogState
    extends State<TwoFactorVerificationDialog> {
  final TextEditingController _codeController = TextEditingController();
  final ServerController _serverController = Get.find<ServerController>();
  bool _isLoading = false;

  // (WIP) Builds the 2FA verification dialog with code input and verify button
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header Card
            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.black, width: 1),
              ),
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.black,
                      child: Icon(
                        Icons.verified_user,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 24),
                    Text(
                      'Two-Factor Authentication',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Enter the 6-digit code from your authenticator app',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // Code Input Card
            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.black, width: 1),
              ),
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.key, size: 20, color: Colors.black),
                        SizedBox(width: 8),
                        Text(
                          'Verification Code',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    KiteOtpInput(
                      controller: _codeController,
                      length: 6,
                      autofocus: true,
                      enabled: !_isLoading,
                      onChanged: (_) {},
                      onCompleted: (_) => _verifyCode(),
                      onSubmitted: (_) => _verifyCode(),
                      helper:
                          'Enter the 6-digit code from your authenticator app',
                    ),
                    SizedBox(height: 24),
                    KiteButton(
                      label: _isLoading ? 'Verifying...' : 'Verify Code',
                      leading: const Icon(Icons.check_circle),
                      loading: _isLoading,
                      expand: true,
                      onPressed: _isLoading ? null : _verifyCode,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // Sign Out Option
            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.black, width: 1),
              ),
              child: InkWell(
                onTap: _isLoading ? null : () => _serverController.logout(),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout, size: 18, color: Colors.red[700]),
                      SizedBox(width: 8),
                      Text(
                        'Sign Out',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.red[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // (WIP) Verifies the 6-digit TOTP code entered by user during login
  Future<void> _verifyCode() async {
    final code = _codeController.text.trim();

    if (code.length != 6) {
      Get.snackbar(
        'Invalid Code',
        'Please enter a 6-digit code',
        backgroundColor: Colors.red[700],
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final isValid = await _serverController.verify2FALogin(code);

      if (!mounted) return;
      if (!isValid) {
        Get.snackbar(
          'Invalid Code',
          'The verification code is incorrect. Please try again.',
          backgroundColor: Colors.red[700],
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        _codeController.clear();
      }
    } catch (e) {
      if (mounted) {
        Get.snackbar(
          'Error',
          'An error occurred during verification. Please try again.',
          backgroundColor: Colors.red[700],
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // (WIP) Disposes text controller to free resources
  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }
}
