import 'package:anywhereservice/controller.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kite/kite_ui.dart';

import '../controllers/account_settings_page_controller.dart';

class AccountSettingsPageView extends GetView<AccountSettingsPageController> {
  final ServerController serverController = Get.find<ServerController>();

  AccountSettingsPageView({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Page Title
              Row(
                children: [
                  Icon(Icons.settings, size: 32, color: Colors.black),
                  SizedBox(width: 12),
                  Text(
                    'Account Settings',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text(
                'Manage your account security and preferences',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              SizedBox(height: 32),

              // User Information Card
              KiteCard(
                variant: KiteCardVariant.surface,
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person, color: Colors.black),
                          SizedBox(width: 12),
                          Text(
                            'User Information',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      _buildInfoRow(
                        'Display Name',
                        serverController.userAccount.value.displayName ??
                            'Not set',
                      ),
                      SizedBox(height: 12),
                      _buildInfoRow('Email', auth.currentUser?.email ?? 'N/A'),
                      SizedBox(height: 12),
                      _buildInfoRow(
                        'Role',
                        serverController.userAccount.value.role ?? 'N/A',
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 24),

              // Security Settings Card
              KiteCard(
                variant: KiteCardVariant.surface,
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.security, color: Colors.black),
                          SizedBox(width: 12),
                          Text(
                            'Security',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),

                      // 2FA Toggle
                      Obx(
                        () => Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Two-Factor Authentication (2FA)',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    serverController.is2FAEnabled.value
                                        ? 'Your account is protected with 2FA'
                                        : 'Add an extra layer of security to your account',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 16),
                            KiteSwitch(
                              value: serverController.is2FAEnabled.value,
                              onChanged: (value) {
                                controller.toggle2FA(value);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Password Confirmation Dialog
        Obx(
          () => controller.showPasswordDialog.value
              ? _buildPasswordDialog(context)
              : SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            '$label:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordDialog(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: KiteCard(
          variant: KiteCardVariant.elevated,
          child: Container(
            width: 400,
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_amber, color: Colors.orange),
                    SizedBox(width: 12),
                    Text(
                      'Disable 2FA',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Text(
                  'Enter your password to confirm disabling Two-Factor Authentication.',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
                SizedBox(height: 24),
                KiteInput(
                  controller: controller.passwordController,
                  type: KiteInputType.password,
                  label: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  onSubmitted: (_) => controller.confirmDisable2FA(),
                ),
                SizedBox(height: 24),
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      KiteButton(
                        label: 'Cancel',
                        variant: KiteButtonVariant.ghost,
                        onPressed: controller.isProcessing.value
                            ? null
                            : controller.cancelPasswordDialog,
                      ),
                      SizedBox(width: 12),
                      KiteButton(
                        label: 'Disable 2FA',
                        variant: KiteButtonVariant.destructive,
                        loading: controller.isProcessing.value,
                        onPressed: controller.isProcessing.value
                            ? null
                            : controller.confirmDisable2FA,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
