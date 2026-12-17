import 'package:anywhereservice/classes/provider.dart';
import 'package:anywhereservice/classes/user.dart';
import 'package:anywhereservice/controller.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MerchantApprovalController extends GetxController {
  final ServerController serverController = ServerController.instance;

  // Merchants lists
  RxList<UserModel> pendingMerchants = <UserModel>[].obs;
  RxList<UserModel> approvedMerchants = <UserModel>[].obs;
  RxList<ProviderModel> providers = <ProviderModel>[].obs;

  // Loading state
  RxBool isLoading = true.obs;

  // (WIP) Initializes controller and loads merchants/providers data on startup
  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  // (WIP) Loads pending/approved merchants and providers from Firestore and separates by approval status
  /// Load pending and approved merchants, and providers
  Future<void> loadData() async {
    try {
      isLoading.value = true;

      // Load providers
      final providersSnapshot = await firebaseFirestore
          .collection('Providers')
          .get();
      providers.value = providersSnapshot.docs
          .map((doc) => ProviderModel.fromFirestore(doc))
          .toList();

      // Load all merchants
      final merchantsSnapshot = await firebaseFirestore
          .collection('Users')
          .where('role', isEqualTo: 'Merchant')
          .get();

      final allMerchants = merchantsSnapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();

      // Separate pending and approved
      pendingMerchants.value = allMerchants
          .where((m) => m.approved != true)
          .toList();
      approvedMerchants.value = allMerchants
          .where((m) => m.approved == true)
          .toList();

      logger.d(
        'Loaded ${pendingMerchants.length} pending and ${approvedMerchants.length} approved merchants',
      );
    } catch (e) {
      logger.e('Error loading merchant approval data: $e');
      Get.snackbar(
        'Error',
        'Failed to load merchants',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // (WIP) Shows dialog to approve merchant and assign to a provider from dropdown list
  /// Show dialog to approve merchant and assign to provider
  void showApprovalDialog(UserModel merchant) {
    String? selectedProviderId;

    Get.dialog(
      AlertDialog(
        title: Text('Approve Merchant'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Merchant Name: ${merchant.displayName}',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Text('Email: ${merchant.email}'),
            SizedBox(height: 16),
            Text(
              'Assign to Provider:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            if (providers.isEmpty)
              Text(
                'No providers available. Create a provider first.',
                style: TextStyle(color: Colors.red),
              ),
            if (providers.isNotEmpty)
              DropdownButton<String>(
                value: selectedProviderId,
                hint: Text('Select Provider'),
                isExpanded: true,
                items: providers.map((provider) {
                  return DropdownMenuItem<String>(
                    value: provider.id,
                    child: Text(
                      provider.companyName ?? provider.id ?? 'Unknown',
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  selectedProviderId = value;
                },
              ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Cancel')),
          ElevatedButton(
            onPressed: providers.isEmpty
                ? null
                : () {
                    if (selectedProviderId == null) {
                      Get.snackbar(
                        'Error',
                        'Please select a provider',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                      return;
                    }
                    approveMerchant(merchant.id!, selectedProviderId!);
                    Get.back();
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: Text('Approve'),
          ),
        ],
      ),
    );
  }

  // (WIP) Approves merchant in Firestore by setting approved=true and providerId, then reloads data
  /// Approve merchant and assign to provider
  Future<void> approveMerchant(String merchantId, String providerId) async {
    try {
      await firebaseFirestore.collection('Users').doc(merchantId).update({
        'approved': true,
        'providerId': providerId,
      });

      logger.d('Approved merchant $merchantId for provider $providerId');

      Get.snackbar(
        'Success',
        'Merchant approved and assigned to provider',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Reload data
      await loadData();
    } catch (e) {
      logger.e('Error approving merchant: $e');
      Get.snackbar(
        'Error',
        'Failed to approve merchant',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // (WIP) Shows confirmation dialog and deletes rejected merchant from Firestore, then reloads data
  /// Reject/Delete merchant registration
  Future<void> rejectMerchant(String merchantId) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Reject Merchant'),
        content: Text(
          'Are you sure you want to reject this merchant registration? This will delete the account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text('Reject'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      // Delete the user document
      await firebaseFirestore.collection('Users').doc(merchantId).delete();

      logger.d('Rejected/deleted merchant $merchantId');

      Get.snackbar(
        'Success',
        'Merchant registration rejected',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );

      // Reload data
      await loadData();
    } catch (e) {
      logger.e('Error rejecting merchant: $e');
      Get.snackbar(
        'Error',
        'Failed to reject merchant',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // (WIP) Returns provider company name by ID or 'Not Assigned'/'Unknown' if not found
  /// Get provider name by ID
  String getProviderName(String? providerId) {
    if (providerId == null) return 'Not Assigned';
    final provider = providers.firstWhereOrNull((p) => p.id == providerId);
    return provider?.companyName ?? provider?.id ?? 'Unknown';
  }

  // (WIP) Shows dialog to change provider assignment for approved merchant with dropdown selection
  /// Change provider assignment for approved merchant
  void showChangeProviderDialog(UserModel merchant) {
    String? selectedProviderId = merchant.providerId;

    Get.dialog(
      AlertDialog(
        title: Text('Change Provider'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Merchant Name: ${merchant.displayName}',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Text('Current Provider: ${getProviderName(merchant.providerId)}'),
            SizedBox(height: 16),
            Text(
              'Assign to Provider:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            DropdownButton<String>(
              value: selectedProviderId,
              isExpanded: true,
              items: providers.map((provider) {
                return DropdownMenuItem<String>(
                  value: provider.id,
                  child: Text(provider.companyName ?? provider.id ?? 'Unknown'),
                );
              }).toList(),
              onChanged: (value) {
                selectedProviderId = value;
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (selectedProviderId == null) {
                Get.snackbar(
                  'Error',
                  'Please select a provider',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              changeProvider(merchant.id!, selectedProviderId!);
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: Text('Update'),
          ),
        ],
      ),
    );
  }

  // (WIP) Updates merchant's providerId in Firestore and reloads data
  /// Change provider assignment
  Future<void> changeProvider(String merchantId, String providerId) async {
    try {
      await firebaseFirestore.collection('Users').doc(merchantId).update({
        'providerId': providerId,
      });

      logger.d('Changed provider for merchant $merchantId to $providerId');

      Get.snackbar(
        'Success',
        'Provider assignment updated',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Reload data
      await loadData();
    } catch (e) {
      logger.e('Error changing provider: $e');
      Get.snackbar(
        'Error',
        'Failed to update provider',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
