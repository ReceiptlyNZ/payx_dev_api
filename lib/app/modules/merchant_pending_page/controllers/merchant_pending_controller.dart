import 'package:anywhereservice/controller.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:anywhereservice/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MerchantPendingController extends GetxController {
  final ServerController serverController = ServerController.instance;
  RxBool isChecking = false.obs;

  // (WIP) Checks if merchant account has been approved in Firestore and navigates to dashboard if approved
  /// Check if account has been approved
  Future<void> checkApprovalStatus() async {
    try {
      isChecking.value = true;

      // Reload user data from Firestore
      final userId = auth.currentUser?.uid;
      if (userId == null) {
        await signOut();
        return;
      }

      final userDoc = await firebaseFirestore
          .collection('Users')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        final approved = userDoc.data()?['approved'] as bool?;
        final providerId = userDoc.data()?['providerId'] as String?;

        if (approved == true && providerId != null) {
          // Account has been approved! Navigate to dashboard
          Get.snackbar(
            'Account Approved!',
            'Your merchant account has been activated. Welcome!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );

          // Reload the full user data in ServerController
          await serverController.reloadUserData();

          // Navigate to merchant dashboard
          Get.offAllNamed(Routes.MERCHANT_DASHBOARD);
        } else {
          Get.snackbar(
            'Still Pending',
            'Your account is still awaiting approval. Please check back later.',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      }
    } catch (e) {
      logger.e('Error checking approval status: $e');
      Get.snackbar(
        'Error',
        'Failed to check approval status',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isChecking.value = false;
    }
  }

  // (WIP) Signs out user and navigates to login page
  /// Sign out the user
  Future<void> signOut() async {
    await auth.signOut();
    Get.offAllNamed(Routes.LOGIN_PAGE);
  }
}
