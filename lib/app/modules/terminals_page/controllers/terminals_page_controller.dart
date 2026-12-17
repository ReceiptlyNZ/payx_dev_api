import 'package:anywhereservice/classes/user.dart';
import 'package:anywhereservice/classes/eftposterminal.dart';
import 'package:anywhereservice/controller.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TerminalsPageController extends GetxController {
  final ServerController serverController = ServerController.instance;

  // Merchants list
  RxList<UserModel> merchants = <UserModel>[].obs;
  RxBool isLoadingMerchants = false.obs;

  // Provider filter
  Rx<String?> selectedProviderId = Rx<String?>(null);

  // (WIP) Initializes controller and loads merchants list on startup
  @override
  void onInit() {
    super.onInit();
    loadMerchants();
  }

  // (WIP) Returns filtered terminal list based on selected provider ID or all terminals if no provider selected
  /// Get filtered terminals based on selected provider
  List<EftposTerminal> getFilteredTerminals() {
    if (selectedProviderId.value == null) {
      // Show all terminals (filtered by providerKey as before)
      return serverController.terminals
          .where(
            (terminal) => serverController.providerKey.contains(terminal.key),
          )
          .toList();
    }

    // Find the selected provider and its keys
    final provider = serverController.providers.firstWhereOrNull(
      (p) => p.id == selectedProviderId.value,
    );

    if (provider == null || provider.keys == null) {
      return [];
    }

    // Filter terminals by the selected provider's keys
    return serverController.terminals
        .where((terminal) => provider.keys!.contains(terminal.key))
        .toList();
  }

  /// Load all merchant users from Firestore
  Future<void> loadMerchants() async {
    try {
      isLoadingMerchants.value = true;
      final snapshot = await firebaseFirestore
          .collection('Users')
          .where('role', isEqualTo: 'Merchant')
          .get();

      merchants.value = snapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();

      logger.d('Loaded ${merchants.length} merchants');
    } catch (e) {
      logger.e('Error loading merchants: $e');
      Get.snackbar(
        'Error',
        'Failed to load merchants',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingMerchants.value = false;
    }
  }

  // (WIP) Assigns list of merchant IDs to a terminal in Firestore
  /// Assign a merchant to a terminal
  /// Assign merchants to terminal (supports multiple merchants)
  Future<void> assignMerchants(
    String terminalId,
    List<String> merchantIds,
  ) async {
    try {
      await firebaseFirestore.collection('Terminals').doc(terminalId).update({
        'merchantIds': merchantIds,
      });

      logger.d(
        'Assigned ${merchantIds.length} merchant(s) to terminal $terminalId',
      );

      Get.snackbar(
        'Success',
        merchantIds.isEmpty
            ? 'All merchants unassigned from terminal'
            : '${merchantIds.length} merchant(s) assigned to terminal',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      logger.e('Error assigning merchants: $e');
      Get.snackbar(
        'Error',
        'Failed to assign merchants',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // (WIP) Shows dialog with checkbox list for assigning multiple merchants to a terminal
  /// Show dialog to assign merchant to terminal
  void showAssignMerchantDialog(
    String terminalId,
    List<String>? currentMerchantIds,
  ) {
    // Track selected merchants with checkboxes
    RxList<String> selectedMerchantIds = RxList<String>(
      currentMerchantIds ?? [],
    );

    Get.dialog(
      AlertDialog(
        title: Text('Assign Merchants to Terminal'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Terminal ID: $terminalId'),
              SizedBox(height: 16),
              Text(
                'Select Merchants (multiple allowed):',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Obx(() {
                if (isLoadingMerchants.value) {
                  return Center(child: CircularProgressIndicator());
                }

                if (merchants.isEmpty) {
                  return Text('No merchants found');
                }

                return Container(
                  constraints: BoxConstraints(maxHeight: 300),
                  child: SingleChildScrollView(
                    child: Column(
                      children: merchants.map((merchant) {
                        return Obx(
                          () => CheckboxListTile(
                            value: selectedMerchantIds.contains(merchant.id),
                            title: Text(merchant.displayName ?? 'Unknown'),
                            subtitle: Text(merchant.email ?? ''),
                            onChanged: (bool? checked) {
                              if (checked == true) {
                                selectedMerchantIds.add(merchant.id!);
                              } else {
                                selectedMerchantIds.remove(merchant.id);
                              }
                            },
                            dense: true,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              assignMerchants(terminalId, selectedMerchantIds.toList());
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: Text('Assign'),
          ),
        ],
      ),
    );
  }

  // (WIP) Returns merchant display name by ID from merchants list
  /// Get merchant name by ID
  List<String> getMerchantNames(EftposTerminal terminal) {
    final names = {
      for (final merchant in merchants) merchant.id: merchant.displayName,
    };
    return [
      for (final id in terminal.merchantIds ?? <String>[]) names[id] ?? id,
    ];
  }

  String? getMerchantName(String? merchantId) {
    if (merchantId == null) return null;
    final merchant = merchants.firstWhereOrNull((m) => m.id == merchantId);
    return merchant?.displayName;
  }
}
