import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PasswordResetPageController extends GetxController {
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  RxBool isLoading = false.obs;
  RxBool showPassword = false.obs;
  RxBool showConfirmPassword = false.obs;
  RxBool isDisposed = false.obs;
  RxString errorMessage = ''.obs;
  RxString token = ''.obs;

  // (WIP) Initializes controller and extracts reset token from URL parameters
  @override
  void onInit() {
    super.onInit();
    // Get token from URL parameters
    token.value = Get.parameters['token'] ?? '';

    if (token.value.isEmpty) {
      errorMessage.value = 'Invalid or missing reset token';
    }
  }

  // (WIP) Validates password field - checks not empty and min 6 characters
  String? validatePassword(String? value) {
    if (isDisposed.value) return null;
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  // (WIP) Validates confirm password field - checks match with password field
  String? validateConfirmPassword(String? value) {
    if (isDisposed.value) return null;
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != newPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // (WIP) Calls Firebase Cloud Function to verify token and reset password, then navigates to login on success
  Future<void> resetPassword() async {
    if (isDisposed.value) return;

    if (!formKey.currentState!.validate()) return;

    if (token.value.isEmpty) {
      Get.snackbar(
        'Invalid Token',
        'Reset token is missing or invalid',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      // Call custom Firebase Cloud Function
      final HttpsCallable callable = firebaseFunctions.httpsCallable(
        'verifyPasswordResetToken',
      );

      final result = await callable.call(<String, dynamic>{
        'token': token.value,
        'newPassword': newPasswordController.text,
      });

      if (!isDisposed.value) {
        isLoading.value = false;

        if (result.data['success'] == true) {
          Get.snackbar(
            'Success',
            'Your password has been reset successfully',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: Duration(seconds: 3),
          );

          // Navigate to login page after 2 seconds
          await Future.delayed(Duration(seconds: 2));
          Get.offAllNamed('/login-page');
        }
      }
    } on FirebaseFunctionsException catch (e) {
      if (!isDisposed.value) {
        isLoading.value = false;

        logger.e("Password reset error: ${e.code} - ${e.message}");

        String message;
        switch (e.code) {
          case 'invalid-argument':
            message = 'Invalid password provided.';
            break;
          case 'not-found':
            message = 'Invalid or expired reset token.';
            break;
          case 'deadline-exceeded':
            message = 'Reset token has expired. Please request a new one.';
            break;
          case 'failed-precondition':
            message = 'This reset token has already been used.';
            break;
          default:
            message = e.message ?? 'Failed to reset password.';
        }

        errorMessage.value = message;

        Get.snackbar(
          'Reset Failed',
          message,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: Duration(seconds: 5),
        );
      }
    } catch (e) {
      if (!isDisposed.value) {
        isLoading.value = false;

        logger.e("Unexpected error during password reset: $e");

        errorMessage.value = 'An unexpected error occurred. Please try again.';

        Get.snackbar(
          'Error',
          'An unexpected error occurred. Please try again.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  @override
  void onClose() {
    isDisposed.value = true;
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
