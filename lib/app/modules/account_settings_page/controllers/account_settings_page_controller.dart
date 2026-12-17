import 'package:anywhereservice/controller.dart';
import 'package:anywhereservice/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AccountSettingsPageController extends GetxController {
  final ServerController serverController = Get.find<ServerController>();

  final TextEditingController passwordController = TextEditingController();

  RxBool isProcessing = false.obs;
  RxBool showPasswordDialog = false.obs;

  // (WIP) Disposes password text controller on close
  @override
  void onClose() {
    passwordController.dispose();
    super.onClose();
  }

  // (WIP) Toggles 2FA on/off - navigates to setup or shows password confirmation dialog
  /// Toggle 2FA - Enable or Disable
  Future<void> toggle2FA(bool enable) async {
    if (enable) {
      // Navigate to 2FA setup page
      Get.toNamed(Routes.TWO_FACTOR_SETUP);
    } else {
      // Show password confirmation dialog before disabling
      showPasswordDialog.value = true;
    }
  }

  // (WIP) Confirms 2FA disable after password validation and calls ServerController.disable2FA
  /// Disable 2FA after password confirmation
  Future<void> confirmDisable2FA() async {
    if (passwordController.text.isEmpty) {
      Get.snackbar(
        'Password Required',
        'Please enter your password to disable 2FA',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    isProcessing.value = true;

    try {
      final success = await serverController.disable2FA(
        passwordController.text,
      );

      if (success) {
        Get.snackbar(
          'Success',
          '2FA has been disabled',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
        showPasswordDialog.value = false;
        passwordController.clear();
      } else {
        Get.snackbar(
          'Failed',
          'Could not disable 2FA. Please check your password.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'An error occurred: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isProcessing.value = false;
    }
  }

  // (WIP) Cancels password dialog and clears password input
  /// Cancel password dialog
  void cancelPasswordDialog() {
    showPasswordDialog.value = false;
    passwordController.clear();
  }
}
