import 'package:anywhereservice/controller.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginPageController extends GetxController {
  final TextEditingController emailController = TextEditingController(text: '');
  final TextEditingController passwordController = TextEditingController(
    text: '',
  );
  final ServerController serverController = Get.find<ServerController>();

  RxBool isLoading = false.obs;
  RxBool isDisposed = false.obs;
  late final GlobalKey<FormState> formKey;

  // Safe getters for text values
  String get emailText => isDisposed.value ? '' : emailController.text;
  String get passwordText => isDisposed.value ? '' : passwordController.text;

  // (WIP) Initializes controller and creates form key
  @override
  void onInit() {
    super.onInit();
    formKey = GlobalKey<FormState>();
  }

  // (WIP) Handles email/password sign-in with Firebase Auth, validates form, and manages loading/error states
  Future<void> signInWithEmailPassword() async {
    if (isDisposed.value) return;
    if (!formKey.currentState!.validate()) return;
    if (isDisposed.value) return;

    isLoading.value = true;

    try {
      if (isDisposed.value) return;

      UserCredential userCredential = await auth.signInWithEmailAndPassword(
        email: emailText.trim(),
        password: passwordText,
      );

      if (isDisposed.value) return;

      logger.d("User signed in: ${userCredential.user?.email}");

      // Auth state listener in ServerController will handle navigation automatically
      // Keep loading state active until navigation completes
    } on FirebaseAuthException catch (e) {
      // Only stop loading on error
      if (!isDisposed.value) {
        isLoading.value = false;
      }

      logger.e("FirebaseAuth Error: ${e.code} - ${e.message}");

      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No user found with this email address.';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password.';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address.';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled.';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many failed attempts. Please try again later.';
          break;
        default:
          errorMessage = e.message ?? 'An error occurred during sign in.';
      }

      if (!isDisposed.value) {
        Get.snackbar(
          'Sign In Failed',
          errorMessage,
          backgroundColor: Colors.blue,
          colorText: Colors.white,
          duration: Duration(seconds: 4),
        );
      }
    } catch (e) {
      // Only stop loading on error
      if (!isDisposed.value) {
        isLoading.value = false;
      }

      logger.e("Unexpected error during sign in: $e");
      if (!isDisposed.value) {
        Get.snackbar(
          'Error',
          'An unexpected error occurred. Please try again.',
          backgroundColor: Colors.blue,
          colorText: Colors.white,
        );
      }
    }
  }

  String? validateEmail(String? value) {
    if (isDisposed.value) return null;
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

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

  /// Send password reset email using custom Firebase function
  Future<void> resetPassword() async {
    if (isDisposed.value) return;

    final email = emailController.text.trim();

    // Validate email
    if (email.isEmpty) {
      Get.snackbar(
        'Email Required',
        'Please enter your email address',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    if (!GetUtils.isEmail(email)) {
      Get.snackbar(
        'Invalid Email',
        'Please enter a valid email address',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    try {
      // Call custom Firebase Cloud Function
      final HttpsCallable callable = firebaseFunctions.httpsCallable(
        'sendCustomPasswordReset',
      );

      final result = await callable.call(<String, dynamic>{'email': email});

      if (!isDisposed.value && result.data['success'] == true) {
        Get.snackbar(
          'Password Reset Email Sent',
          'Check your email for instructions to reset your password',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 5),
        );
      }
    } on FirebaseFunctionsException catch (e) {
      logger.e("Password reset error: ${e.code} - ${e.message}");

      String errorMessage;
      switch (e.code) {
        case 'invalid-argument':
          errorMessage = 'Invalid email address provided.';
          break;
        case 'not-found':
          errorMessage = 'No account found with this email address.';
          break;
        case 'unauthenticated':
          errorMessage = 'Authentication required.';
          break;
        case 'deadline-exceeded':
          errorMessage = 'Request timed out. Please try again.';
          break;
        default:
          errorMessage = e.message ?? 'Failed to send reset email.';
      }

      if (!isDisposed.value) {
        Get.snackbar(
          'Reset Failed',
          errorMessage,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      logger.e("Unexpected error during password reset: $e");
      if (!isDisposed.value) {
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
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
