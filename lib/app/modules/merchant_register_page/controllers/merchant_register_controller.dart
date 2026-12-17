import 'package:anywhereservice/app/routes/app_pages.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MerchantRegisterController extends GetxController {
  final formKey = GlobalKey<FormState>();

  // Form fields
  final businessNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // State
  RxBool isLoading = false.obs;
  RxBool obscurePassword = true.obs;
  RxBool obscureConfirmPassword = true.obs;

  // (WIP) Disposes text controllers on close
  @override
  void onClose() {
    businessNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  // (WIP) Creates Firebase Auth account and Firestore user document for new merchant (requires approval)
  /// Validate and register merchant
  Future<void> registerMerchant() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    try {
      isLoading.value = true;

      // Create Firebase Auth account
      final userCredential = await auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      // Create User document in Firestore with Merchant role
      await firebaseFirestore
          .collection('Users')
          .doc(userCredential.user!.uid)
          .set({
            'displayName': businessNameController.text.trim(),
            'email': emailController.text.trim(),
            'role': 'Merchant',
            'providers': [],
            'createdAt': FieldValue.serverTimestamp(),
            'is2FAEnabled': false,
            'approved': false, // Requires admin approval
            'providerId': null, // Assigned by admin
          });

      logger.d('Merchant account created: ${userCredential.user!.uid}');

      Get.snackbar(
        'Success',
        'Registration submitted! Your account will be activated once approved by an administrator.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: Duration(seconds: 5),
      );

      // Navigate to login page
      Get.offAllNamed(Routes.LOGIN_PAGE);
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Registration failed';

      switch (e.code) {
        case 'email-already-in-use':
          errorMessage = 'This email is already registered';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address';
          break;
        case 'weak-password':
          errorMessage = 'Password is too weak (minimum 6 characters)';
          break;
        default:
          errorMessage = e.message ?? 'An error occurred';
      }

      Get.snackbar(
        'Registration Error',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

      logger.e('Registration error: ${e.code} - ${e.message}');
    } catch (e) {
      Get.snackbar(
        'Error',
        'An unexpected error occurred. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

      logger.e('Unexpected registration error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // (WIP) Validates business name field - checks not empty and min 2 characters
  /// Validate business name
  String? validateBusinessName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Business name is required';
    }
    if (value.length < 2) {
      return 'Business name must be at least 2 characters';
    }
    return null;
  }

  // (WIP) Validates email field using regex pattern
  /// Validate email
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  // (WIP) Validates password field - checks not empty and min 6 characters
  /// Validate password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  /// Validate confirm password
  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }
}
