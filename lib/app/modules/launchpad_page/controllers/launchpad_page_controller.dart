import 'package:anywhereservice/classes/eftposterminal.dart';
import 'package:anywhereservice/classes/provider.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class LaunchpadPageController extends GetxService {
  RxString page = 'Dashboard'.obs;

  // Terminal Checker
  RxBool showTerminalChecker = false.obs;
  RxString terminalSearchQuery = ''.obs;
  Rx<EftposTerminal?> foundTerminal = Rx<EftposTerminal?>(null);
  RxBool isSearching = false.obs;
  final TextEditingController searchController = TextEditingController();

  // QR Generator for Terminal Provisioning
  RxBool showQRGenerator = false.obs;
  Rx<ProviderModel?> selectedProvider = Rx<ProviderModel?>(null);
  RxString generatedQRData = ''.obs;
  final TextEditingController serialNumberController = TextEditingController();
  final TextEditingController providerSearchController =
      TextEditingController();

  // (WIP) Searches Firestore for terminal by serial number, device name, or ID (includes deleted terminals)
  /// Search for terminal by serial number, device name, or ID (includes deleted terminals)
  Future<void> searchTerminalBySerial(String query) async {
    terminalSearchQuery.value = query;

    if (query.isEmpty) {
      foundTerminal.value = null;
      isSearching.value = false;
      return;
    }

    isSearching.value = true;

    try {
      // Query Firebase directly to include deleted terminals
      final snapshot = await firebaseFirestore.collection('Terminals').get();

      final allTerminals = snapshot.docs
          .map((doc) => EftposTerminal.fromFirestore(doc))
          .toList();

      // Search through all terminals (including deleted ones)
      final terminal = allTerminals.firstWhere((terminal) {
        // Search by ID (exact match)
        if (terminal.id?.toLowerCase() == query.toLowerCase()) return true;

        // Search by deviceName (contains)
        if (terminal.deviceName?.toLowerCase().contains(query.toLowerCase()) ==
            true)
          return true;

        // Search in deviceInfo for serial number
        if (terminal.deviceInfo != null) {
          final deviceInfo = terminal.deviceInfo!;
          // Check various possible serial number fields
          final serialFields = [
            'serial',
            'serialNumber',
            'device_serial',
            'deviceSerial',
          ];
          for (String field in serialFields) {
            final value = deviceInfo[field]?.toString();
            if (value?.toLowerCase().contains(query.toLowerCase()) == true)
              return true;
          }
        }

        return false;
      });

      foundTerminal.value = terminal;
    } catch (e) {
      // Terminal not found or error occurred
      foundTerminal.value = null;
      logger.e('Error searching for terminal: $e');
    } finally {
      isSearching.value = false;
    }
  }

  // (WIP) Opens terminal checker dialog and resets search state
  /// Open Terminal Checker dialog
  void openTerminalChecker() {
    searchController.clear();
    foundTerminal.value = null;
    terminalSearchQuery.value = '';
    isSearching.value = false;
    showTerminalChecker.value = true;
  }

  // (WIP) Closes terminal checker dialog and clears search state
  /// Close Terminal Checker dialog
  void closeTerminalChecker() {
    showTerminalChecker.value = false;
    searchController.clear();
    foundTerminal.value = null;
    terminalSearchQuery.value = '';
    isSearching.value = false;
  }

  // (WIP) Opens QR generator dialog and resets form fields
  /// Open QR Generator dialog
  void openQRGenerator() {
    serialNumberController.clear();
    providerSearchController.clear();
    selectedProvider.value = null;
    generatedQRData.value = '';
    showQRGenerator.value = true;
  }

  // (WIP) Closes QR generator dialog and clears form fields
  /// Close QR Generator dialog
  void closeQRGenerator() {
    showQRGenerator.value = false;
    serialNumberController.clear();
    providerSearchController.clear();
    selectedProvider.value = null;
    generatedQRData.value = '';
  }

  // (WIP) Disposes text controllers on close
  @override
  void onClose() {
    searchController.dispose();
    serialNumberController.dispose();
    providerSearchController.dispose();
    super.onClose();
  }
  // RxList allProviderKey = [].obs;
  // RxList<EftposTerminal> terminals = <EftposTerminal>[].obs;
  // // RxList<EftposTerminal> filteredTerminals = <EftposTerminal>[].obs;
  // RxList providerKey = [].obs;

  // static const int _inactivityTimeout = 10 * 60; // 10 minutes in seconds
  // DateTime? _lastActivityTime;
  // Timer? _inactivityTimer;

  // Rx<UserModel> userAccount = UserModel().obs;
  // RxList<ProviderModel> providers = <ProviderModel>[].obs;

  // RxString emulator = ''.obs;

  // @override
  // Future<void> onInit() async {
  //   super.onInit();

  //   await firebaseInitialization;
  //   // .then((value) {
  //   //     Get.put(LaunchpadPageController());
  //   //   });

  //   _activeUserCheck(); // Check if the user is still active

  //   await firebaseFirestore
  //       .collection('Providers')
  //       .where('staff', arrayContains: auth.currentUser!.uid)
  //       .get()
  //       .then((value) {
  //     allProviderKey.value = value.docs.map((doc) {
  //       return doc.id;
  //     }).toList();
  //   });

  //   logger.f('providerKey: $allProviderKey');

  //   firebaseFirestore
  //       .collection('Terminals')
  //       // .where(
  //       //   'key',
  //       //   isEqualTo: providerKey,
  //       // )
  //       .snapshots()
  //       .listen((value) {
  //     List<EftposTerminal> temp = value.docs.map((doc) {
  //       return EftposTerminal.fromFirestore(doc);
  //     }).toList();

  //     terminals.value = temp;
  //   });
  // }

  // void _listenForProviders() {
  //   firebaseFirestore.collection('Providers').snapshots().listen((event) {
  //     providers.value = event.docs.map((doc) {
  //       return ProviderModel.fromFirestore(doc);
  //     }).toList();
  //   });
  // }

  // void _activeUserCheck() {
  //   auth.authStateChanges().listen((user) {
  //     print(Get.currentRoute);
  //     if (user == null) {
  //       // Get.offAllNamed(Routes.ONBOARDING_PAGE);
  //       // return;

  //       Get.currentRoute != '/login-page'
  //           ? Get.offAllNamed(Routes.LOGIN_PAGE)
  //           : null;

  //       // Get.offAllNamed(Routes.LOGIN_PAGE);
  //     } else {
  //       firebaseFirestore
  //           .collection('Users')
  //           .doc(user.uid)
  //           .snapshots()
  //           .listen((event) {
  //         userAccount.value = UserModel.fromFirestore(event);
  //       });

  //       _listenForProviders();
  //       _resetInactivityTimer(); // Start tracking user activity
  //       _listenForUserActivity(); // Listen for user activity

  //       // Future.delayed(const Duration(seconds: 2), () {
  //       Get.currentRoute != '/launchpad-page'
  //           ? Get.offAllNamed(Routes.LAUNCHPAD_PAGE)
  //           : null;
  //       // });
  //     }
  //   });
  // }

  // // Reset the timer when the user is active
  // void _resetInactivityTimer() {
  //   _lastActivityTime = DateTime.now();
  //   _inactivityTimer?.cancel();
  //   _inactivityTimer =
  //       Timer.periodic(Duration(seconds: _inactivityTimeout), _checkInactivity);
  // }

  // // Check if the user has been inactive for too long
  // void _checkInactivity(Timer timer) {
  //   if (_lastActivityTime != null &&
  //       DateTime.now().difference(_lastActivityTime!).inSeconds >=
  //           _inactivityTimeout) {
  //     // Logout if the user has been inactive for more than 10 minutes
  //     _logout();
  //   }
  // }

  // // Method to handle user logout
  // Future<void> _logout() async {
  //   await auth.signOut();
  //   html.window.location.reload();
  //   // Get.snackbar('Logged out', 'You have been logged out due to inactivity.');
  //   // You can navigate to the login screen if necessary
  //   // Get.offAll(() => LoginPage());
  // }

  // // Update the last activity time whenever there is any user interaction
  // void _listenForUserActivity() {
  //   // Track touches, mouse movements, or any other user actions that indicate activity
  //   // Example: Adding event listeners to your app's UI.
  //   html.document.onMouseMove.listen((event) {
  //     // logger.d('Mouse moved');
  //     _resetInactivityTimer();
  //   });
  //   html.document.onKeyPress.listen((event) {
  //     _resetInactivityTimer();
  //   });
  // }

  // // This can be called manually to reset inactivity timer whenever there's activity.
  // void onUserActivity() {
  //   _resetInactivityTimer();
  // }

  // @override
  // void onClose() {
  //   _inactivityTimer?.cancel();
  //   super.onClose();
  // }
}
