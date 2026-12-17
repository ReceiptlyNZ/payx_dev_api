import 'package:anywhereservice/classes/provider.dart';
import 'package:anywhereservice/classes/user.dart';
import 'package:anywhereservice/controller.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MerchantAccountsController extends GetxController {
  final ServerController serverController = ServerController.instance;

  // Merchants and providers lists
  RxList<UserModel> merchants = <UserModel>[].obs;
  RxList<ProviderModel> providers = <ProviderModel>[].obs;

  // Loading state
  RxBool isLoading = true.obs;

  // Search/filter
  RxString searchQuery = ''.obs;
  RxString selectedProviderFilter = ''.obs;

  // (WIP) Initializes controller and loads merchants/providers data on startup
  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  // (WIP) Loads all merchants and providers from Firestore
  /// Load all merchants and providers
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

      merchants.value = merchantsSnapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();

      logger.d(
        'Loaded ${merchants.length} merchants and ${providers.length} providers',
      );
    } catch (e) {
      logger.e('Error loading merchant accounts data: $e');
      Get.snackbar(
        'Error',
        'Failed to load merchant accounts',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // (WIP) Returns filtered merchant list based on search query and provider filter
  /// Filtered merchants based on search and provider filter
  List<UserModel> get filteredMerchants {
    var filtered = merchants.toList();

    // Filter by search query
    if (searchQuery.value.isNotEmpty) {
      filtered = filtered.where((merchant) {
        final name = merchant.displayName?.toLowerCase() ?? '';
        final email = merchant.email?.toLowerCase() ?? '';
        final query = searchQuery.value.toLowerCase();
        return name.contains(query) || email.contains(query);
      }).toList();
    }

    // Filter by provider
    if (selectedProviderFilter.value.isNotEmpty) {
      filtered = filtered.where((merchant) {
        return merchant.providerId == selectedProviderFilter.value;
      }).toList();
    }

    return filtered;
  }

  // (WIP) Shows dialog with form to create new merchant account (currently commented/disabled)
  /// Show dialog to create a new merchant
  void c() {
    final businessNameController = TextEditingController();
    final emailController = TextEditingController();
    String? selectedProviderId;
    final formKey = GlobalKey<FormState>();

    Get.dialog(
      AlertDialog(
        title: Text('Create Merchant Account'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: businessNameController,
                  decoration: InputDecoration(
                    labelText: 'Merchant Name *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Merchant name is required';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email is required';
                    }
                    if (!GetUtils.isEmail(value.trim())) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                Text(
                  'Assign to Provider *',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                if (providers.isEmpty)
                  Text(
                    'No providers available. Create a provider first.',
                    style: TextStyle(color: Colors.red),
                  ),
                if (providers.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: selectedProviderId,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    hint: Text('Select Provider'),
                    items: providers.map((provider) {
                      return DropdownMenuItem<String>(
                        value: provider.id,
                        child: Text(provider.companyName ?? 'Unknown Provider'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      selectedProviderId = value;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Provider selection is required';
                      }
                      return null;
                    },
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                if (selectedProviderId == null) {
                  Get.snackbar(
                    'Error',
                    'Please select a provider',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red,
                    colorText: Colors.white,
                  );
                  return;
                }

                Get.back(); // Close dialog
                await createMerchant(
                  businessNameController.text.trim(),
                  emailController.text.trim(),
                  selectedProviderId!,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: Text('Create & Send Invite'),
          ),
        ],
      ),
    );
  }

  // (WIP) Creates new merchant account in Firestore with Firebase Auth (currently commented/disabled)
  /// Create a new merchant account
  Future<void> createMerchant(
    String businessName,
    String email,
    String providerId,
  ) async {
    try {
      // Create Firebase Auth user with temporary password
      // final userCredential = await auth.createUserWithEmailAndPassword(
      //   email: email,
      //   password: _generateTemporaryPassword(),
      // );

      // final uid = userCredential.user!.uid;

      // Create Firestore user document
      // final newMerchant = UserModel(
      //   uid: uid,
      //   displayName: businessName,
      //   email: email,
      //   role: 'Merchant',
      //   approved: true, // Auto-approved since created by Owner
      //   providerId: providerId,
      //   createdAt: Timestamp.now(),
      //   providers: null,
      // );

      // await firebaseFirestore
      //     .collection('Users')
      //     .doc(uid)
      //     .set(newMerchant.toFirestore());

      // logger.d('Created merchant account: $uid ($businessName)');

      // Send password reset email (invite)
      // await sendPasswordInvite(email);

      // Get.snackbar(
      //   'Success',
      //   'Merchant account created and invite sent to $email',
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.green,
      //   colorText: Colors.white,
      //   duration: Duration(seconds: 4),
      // );

      // Reload data
      // await loadData();
    } catch (e) {
      logger.e('Error creating merchant: $e');
      Get.snackbar(
        'Error',
        'Failed to create merchant account: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 5),
      );
    }
  }

  // (WIP) Generates temporary random password for merchant account creation
  /// Generate a temporary random password (will be reset via email invite)
  String _generateTemporaryPassword() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        (DateTime.now().microsecond * 997).toString();
  }

  // (WIP) Sends Firebase password reset email to merchant as invitation
  /// Send password reset email invite
  Future<void> sendPasswordInvite(String email) async {
    try {
      await auth.sendPasswordResetEmail(email: email);
      logger.d('Password reset email sent to $email');
    } catch (e) {
      logger.e('Error sending password reset email: $e');
      rethrow;
    }
  }

  // (WIP) Shows dialog with form to edit merchant name, email, and provider assignment
  /// Show dialog to edit merchant
  void showEditMerchantDialog(UserModel merchant) {
    final businessNameController = TextEditingController(
      text: merchant.displayName,
    );
    final emailController = TextEditingController(text: merchant.email);
    String? selectedProviderId = merchant.providerId;
    final formKey = GlobalKey<FormState>();

    Get.dialog(
      AlertDialog(
        title: Text('Edit Merchant Account'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: businessNameController,
                  decoration: InputDecoration(
                    labelText: 'Merchant Name *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Merchant name is required';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email is required';
                    }
                    if (!GetUtils.isEmail(value.trim())) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                Text(
                  'Assign to Provider *',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedProviderId,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  hint: Text('Select Provider'),
                  items: providers.map((provider) {
                    return DropdownMenuItem<String>(
                      value: provider.id,
                      child: Text(provider.companyName ?? 'Unknown Provider'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    selectedProviderId = value;
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Provider selection is required';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                Get.back(); // Close dialog
                await editMerchant(
                  merchant.id!,
                  businessNameController.text.trim(),
                  emailController.text.trim(),
                  selectedProviderId!,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  // (WIP) Updates merchant account fields in Firestore (displayName, email, providerId)
  /// Edit merchant account
  Future<void> editMerchant(
    String merchantId,
    String businessName,
    String email,
    String providerId,
  ) async {
    try {
      // Update Firestore document
      await firebaseFirestore.collection('Users').doc(merchantId).update({
        'displayName': businessName,
        'email': email,
        'providerId': providerId,
      });

      // Note: Firebase Auth email update requires re-authentication
      // For now, we only update Firestore. Email change in Auth would need
      // the user to verify the new email or use Admin SDK

      logger.d('Updated merchant account: $merchantId');

      Get.snackbar(
        'Success',
        'Merchant account updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Reload data
      await loadData();
    } catch (e) {
      logger.e('Error editing merchant: $e');
      Get.snackbar(
        'Error',
        'Failed to update merchant account: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // (WIP) Shows confirmation dialog before deleting merchant account
  /// Show confirmation dialog and delete merchant
  void showDeleteMerchantDialog(UserModel merchant) {
    Get.dialog(
      AlertDialog(
        title: Text('Delete Merchant Account'),
        content: Text(
          'Are you sure you want to delete ${merchant.displayName}?\n\n'
          'This will permanently remove the account and all associated data. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Get.back(); // Close dialog
              await deleteMerchant(merchant);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  // (WIP) Deletes merchant account from Firestore after role validation, then reloads data
  /// Delete merchant account with role validation
  Future<void> deleteMerchant(UserModel merchant) async {
    try {
      // Validate that we're only deleting merchant accounts
      if (merchant.role != 'Merchant') {
        Get.snackbar(
          'Error',
          'Cannot delete ${merchant.role} accounts. Only Merchant accounts can be deleted.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: Duration(seconds: 4),
        );
        return;
      }

      // Delete Firestore document
      await firebaseFirestore.collection('Users').doc(merchant.id).delete();

      logger.d(
        'Deleted merchant account: ${merchant.id} (${merchant.displayName})',
      );

      Get.snackbar(
        'Success',
        'Merchant account deleted',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );

      // Reload data
      await loadData();

      // Note: Firebase Auth user deletion requires Admin SDK or user re-authentication
      // For full cleanup, consider using Firebase Admin SDK on backend
    } catch (e) {
      logger.e('Error deleting merchant: $e');
      Get.snackbar(
        'Error',
        'Failed to delete merchant account: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // (WIP) Resends password reset email invitation to merchant
  /// Resend password invite to merchant
  Future<void> resendPasswordInvite(UserModel merchant) async {
    try {
      await sendPasswordInvite(merchant.email!);

      Get.snackbar(
        'Success',
        'Password reset email sent to ${merchant.email}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      logger.e('Error resending password invite: $e');
      Get.snackbar(
        'Error',
        'Failed to send password reset email',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // (WIP) Returns provider company name by ID or 'No Provider'/'Unknown Provider' if not found
  /// Get provider name by ID
  String getProviderName(String? providerId) {
    if (providerId == null) return 'No Provider';
    final provider = providers.firstWhereOrNull((p) => p.id == providerId);
    return provider?.companyName ?? 'Unknown Provider';
  }
}
