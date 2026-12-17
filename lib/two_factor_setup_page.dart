import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:anywhereservice/controller.dart';
import 'package:kite/kite_ui.dart';

class TwoFactorSetupPage extends StatefulWidget {
  const TwoFactorSetupPage({super.key});

  @override
  _TwoFactorSetupPageState createState() => _TwoFactorSetupPageState();
}

class _TwoFactorSetupPageState extends State<TwoFactorSetupPage> {
  final TextEditingController _codeController = TextEditingController();
  final ServerController _serverController = Get.find<ServerController>();
  String? _qrCodeData;
  bool _isLoading = false;
  bool _isSetupComplete = false;

  // (WIP) Initializes state and triggers 2FA setup process
  @override
  void initState() {
    super.initState();
    _setupTwoFactor();
  }

  // (WIP) Calls ServerController to generate 2FA secret and QR code data
  Future<void> _setupTwoFactor() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final qrData = await _serverController.setup2FA();
      if (!mounted) return;
      setState(() {
        _qrCodeData = qrData;
      });
    } catch (e) {
      if (mounted) {
        Get.snackbar(
          'Setup Error',
          'Failed to setup 2FA. Please try again.',
          backgroundColor: Colors.blue,
          colorText: Colors.white,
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

  // (WIP) Builds the main scaffold with loading, setup, or success page based on state
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_serverController.isEnrollmentRequired.value,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: _isLoading
            ? Center(child: CircularProgressIndicator())
            : _isSetupComplete
            ? _buildSuccessPage()
            : _buildSetupPage(),
      ),
    );
  }

  // (WIP) Builds the 2FA setup page with QR code and verification code input
  Widget _buildSetupPage() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Page Title
          Row(
            children: [
              IconButton(
                tooltip: _serverController.isEnrollmentRequired.value
                    ? 'Sign out'
                    : 'Back',
                icon: Icon(
                  _serverController.isEnrollmentRequired.value
                      ? Icons.logout
                      : Icons.arrow_back,
                  color: _serverController.isEnrollmentRequired.value
                      ? Colors.red[700]
                      : Colors.black,
                ),
                onPressed: _serverController.isEnrollmentRequired.value
                    ? _serverController.logout
                    : () => Get.back(),
              ),
              SizedBox(width: 8),
              Icon(Icons.security, size: 32, color: Colors.black),
              SizedBox(width: 12),
              Text(
                'Two-Factor Authentication',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.only(left: 64),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _serverController.isEnrollmentRequired.value
                      ? 'Authenticator setup is required to sign in.'
                      : 'Add an extra layer of security to your account',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                if (_serverController.isEnrollmentRequired.value)
                  TextButton.icon(
                    onPressed: _serverController.logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Sign out instead'),
                  ),
              ],
            ),
          ),
          SizedBox(height: 32),

          Center(
            child: Container(
              constraints: BoxConstraints(maxWidth: 600),
              child: Column(
                children: [
                  // Step 1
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.black,
                                child: Text(
                                  '1',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Icon(Icons.smartphone, color: Colors.black),
                              SizedBox(width: 8),
                              Text(
                                'Install an Authenticator App',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Download and install an authenticator app like Google Authenticator, Authy, or Microsoft Authenticator on your mobile device.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  // Step 2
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.black,
                                child: Text(
                                  '2',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Icon(Icons.qr_code, color: Colors.black),
                              SizedBox(width: 8),
                              Text(
                                'Scan QR Code',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          if (_qrCodeData != null) ...[
                            Center(
                              child: Container(
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.black,
                                    width: 2,
                                  ),
                                ),
                                child: QrImageView(
                                  data: _qrCodeData!,
                                  version: QrVersions.auto,
                                  size: 200.0,
                                ),
                              ),
                            ),
                            SizedBox(height: 16),
                            Center(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(text: _qrCodeData!),
                                  );
                                  Get.snackbar(
                                    'Copied',
                                    'QR code data copied to clipboard',
                                    backgroundColor: Colors.green,
                                    colorText: Colors.white,
                                  );
                                },
                                icon: Icon(Icons.copy, size: 18),
                                label: Text('Copy Setup Key'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.black,
                                  side: BorderSide(
                                    color: Colors.black,
                                    width: 1,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                          ] else
                            Center(child: CircularProgressIndicator()),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  // Step 3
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.black,
                                child: Text(
                                  '3',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Icon(Icons.key, color: Colors.black),
                              SizedBox(width: 8),
                              Text(
                                'Enter Verification Code',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Enter the 6-digit code from your authenticator app to complete setup.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                            ),
                          ),
                          SizedBox(height: 20),
                          KiteOtpInput(
                            controller: _codeController,
                            length: 6,
                            autofocus: false,
                            enabled: !_isLoading,
                            onChanged: (_) {},
                            onCompleted: (_) => _verifySetup(),
                            onSubmitted: (_) => _verifySetup(),
                            helper: 'Verification code',
                          ),
                          SizedBox(height: 20),
                          KiteButton(
                            label: 'Complete Setup',
                            leading: const Icon(Icons.verified_user),
                            loading: _isLoading,
                            expand: true,
                            onPressed: _isLoading ? null : _verifySetup,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // (WIP) Builds the success page shown after 2FA setup completion
  Widget _buildSuccessPage() {
    return Center(
      child: Container(
        constraints: BoxConstraints(maxWidth: 400),
        padding: EdgeInsets.all(32),
        child: Card(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.black, width: 1),
          ),
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, size: 64, color: Colors.green),
                SizedBox(height: 24),
                Text(
                  'Setup Complete!',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Text(
                  'Two-factor authentication has been successfully enabled for your account.',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (_serverController.isEnrollmentRequired.value) {
                        await _serverController.complete2FAEnrollment();
                      } else {
                        Get.back();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Continue',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // (WIP) Verifies the 6-digit TOTP code entered by user and completes 2FA setup
  Future<void> _verifySetup() async {
    final code = _codeController.text.trim();

    if (code.length != 6) {
      Get.snackbar(
        'Invalid Code',
        'Please enter a 6-digit code',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final isValid = await _serverController.verify2FASetup(code);

      if (!mounted) return;
      if (isValid) {
        setState(() {
          _isSetupComplete = true;
        });
      } else {
        Get.snackbar(
          'Invalid Code',
          'The verification code is incorrect. Please try again.',
          backgroundColor: Colors.blue,
          colorText: Colors.white,
        );
        _codeController.clear();
      }
    } catch (e) {
      if (mounted) {
        Get.snackbar(
          'Setup Error',
          'An error occurred during setup. Please try again.',
          backgroundColor: Colors.blue,
          colorText: Colors.white,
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
