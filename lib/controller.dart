import 'dart:async';

import 'package:anywhereservice/app/routes/app_pages.dart';
import 'package:anywhereservice/classes/eftposterminal.dart';
import 'package:anywhereservice/classes/provider.dart';
import 'package:anywhereservice/classes/user.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart' hide Response;

class ServerController extends GetxService {
  static ServerController instance = Get.find();

  // Authentication & User Management
  Rx<UserModel> userAccount = UserModel().obs;
  RxBool isUserLoggedIn = false.obs;
  RxBool isAuthSecurityReady = false.obs;
  RxBool is2FAEnabled = false.obs;
  RxBool is2FAVerified = false.obs;
  RxBool isEnrollmentRequired = false.obs;

  // Business Data
  RxList<EftposTerminal> terminals = <EftposTerminal>[].obs;
  RxList<ProviderModel> providers = <ProviderModel>[].obs;
  RxList<UserModel> merchants = <UserModel>[].obs;
  RxList providerKey = [].obs;
  final List<StreamSubscription<dynamic>> _businessSubscriptions = [];

  // Emulator
  RxString emulator = ''.obs;

  // (WIP) Initializes the controller and sets up Firebase authentication listener
  @override
  Future<void> onInit() async {
    super.onInit();
    await firebaseInitialization;
    _setupAuthListener();
  }

  // (WIP) Sets up Firebase auth state listener to handle login/logout and navigation based on user role
  /// Simple auth state listener - handles all authentication flow
  void _setupAuthListener() {
    auth.authStateChanges().listen((user) async {
      logger.d('Auth state changed: ${user?.uid}');
      await _cancelRealtimeListeners();

      if (user == null) {
        // User logged out - clear everything and go to login
        _clearAllData();
        if (Get.currentRoute != Routes.LOGIN_PAGE) {
          Get.offAllNamed(Routes.LOGIN_PAGE);
        }
      } else {
        // Do not load portal data until authenticator enrollment or verification.
        isUserLoggedIn.value = true;
        isAuthSecurityReady.value = false;
        is2FAEnabled.value = false;
        is2FAVerified.value = false;
        isEnrollmentRequired.value = false;
        final userDataLoaded = await _loadUserData(user);
        if (!userDataLoaded) {
          await logout();
          return;
        }

        isAuthSecurityReady.value = true;
        if (!is2FAEnabled.value) {
          isEnrollmentRequired.value = true;
          Get.offAllNamed(Routes.TWO_FACTOR_SETUP);
        } else {
          Get.offAllNamed(Routes.TWO_FACTOR_VERIFICATION);
        }
      }
      // }
    });
  }

  // (WIP) Loads user data from Firestore Users collection based on authenticated user UID
  /// Load user data from Firestore
  Future<bool> _loadUserData(User user) async {
    try {
      final userDoc = await firebaseFirestore
          .collection('Users')
          .doc(user.uid)
          .get();
      if (userDoc.exists) {
        userAccount.value = UserModel.fromFirestore(userDoc);
        is2FAEnabled.value = userDoc.data()?['is2FAEnabled'] ?? false;
        logger.d(
          'User data loaded: ${userAccount.value.displayName}, Role: ${userAccount.value.role}',
        );
        return true;
      }
      logger.e('User profile not found for authenticated user: ${user.uid}');
    } catch (e) {
      logger.e('Error loading user data: $e');
    }
    return false;
  }

  // (WIP) Public method to reload user data and business data from Firestore
  /// Public method to reload user data
  Future<void> reloadUserData() async {
    final user = auth.currentUser;
    if (user != null) {
      if (await _loadUserData(user) && isFullyAuthenticated) {
        await _loadBusinessData();
      }
    }
  }

  // (WIP) Loads business data (providers, terminals, merchants) from Firestore based on user role
  /// Load business data (providers and terminals)
  Future<void> _loadBusinessData() async {
    try {
      logger.d('Loading business data for role: ${userAccount.value.role}...');

      if (userAccount.value.role == 'Merchant') {
        // MERCHANT: Load terminals initially, then real-time listener takes over
        logger.d('Merchant role - loading assigned terminals');

        final merchantUid = auth.currentUser?.uid;
        final terminalsSnapshot = await firebaseFirestore
            .collection('Terminals')
            .get();

        terminals.value = terminalsSnapshot.docs
            .map((doc) => EftposTerminal.fromFirestore(doc))
            .where((terminal) {
              // Check if terminal is not deleted
              if (terminal.deleted == true) return false;

              // Check if merchant is assigned (supports both old and new format)
              final merchantIds = terminal.merchantIds ?? [];
              return merchantUid != null && merchantIds.contains(merchantUid);
            })
            .toList();

        // Populate providerKey with terminal keys for UI filtering
        providerKey.value = terminals
            .where((t) => t.key != null)
            .map((t) => t.key!)
            .toList();

        logger.d(
          'Merchant loaded: ${terminals.length} terminals, ${providerKey.length} keys',
        );
      } else if (userAccount.value.role == 'Provider') {
        // PROVIDER: Load only their assigned providers, merchants, and terminals
        final userProviderIds = userAccount.value.providers ?? [];
        logger.d(
          'Provider user has ${userProviderIds.length} provider IDs: $userProviderIds',
        );

        final providerSnapshots = await Future.wait(
          userProviderIds.map(
            (providerId) =>
                firebaseFirestore.collection('Providers').doc(providerId).get(),
          ),
        );
        providers.value = providerSnapshots
            .where((snapshot) => snapshot.exists)
            .map((snapshot) => ProviderModel.fromFirestore(snapshot))
            .toList();
        logger.d('Loaded ${providers.length} assigned providers');

        // Skip merchants - not needed for Provider role
        merchants.value = [];

        // Get all keys from assigned providers for terminal filtering
        final List<String> providerKeys = [];
        for (var provider in providers) {
          logger.d(
            'Provider ${provider.id} (${provider.companyName}) has keys: ${provider.keys}',
          );
          if (provider.keys != null) {
            providerKeys.addAll(provider.keys!);
          }
        }
        logger.d(
          'Total provider keys collected: ${providerKeys.length} - $providerKeys',
        );

        // Populate providerKey for UI filtering
        providerKey.value = providerKeys;
        logger.d(
          'providerKey list populated for terminals page: ${providerKey.length} keys',
        );

        // Load terminals that match provider keys
        logger.d('Fetching all terminals from Firestore...');
        final terminalsSnapshot = await firebaseFirestore
            .collection('Terminals')
            .get();
        logger.d(
          'Found ${terminalsSnapshot.docs.length} total terminals in Firestore',
        );

        int deletedCount = 0;
        int noKeyCount = 0;
        int matchedCount = 0;

        terminals.value = terminalsSnapshot.docs
            .map((doc) => EftposTerminal.fromFirestore(doc))
            .where((terminal) {
              if (terminal.deleted == true) {
                deletedCount++;
                return false;
              }
              if (terminal.key == null) {
                noKeyCount++;
                logger.d('Terminal ${terminal.id} has no key');
                return false;
              }
              final matches = providerKeys.contains(terminal.key);
              if (matches) {
                matchedCount++;
                logger.d(
                  '✓ Terminal ${terminal.id} (${terminal.deviceName}) key "${terminal.key}" matched!',
                );
              } else {
                logger.d(
                  '✗ Terminal ${terminal.id} (${terminal.deviceName}) key "${terminal.key}" not in provider keys',
                );
              }
              return matches;
            })
            .toList();

        logger.d('Terminal filtering results:');
        logger.d('  - Deleted: $deletedCount');
        logger.d('  - No key: $noKeyCount');
        logger.d('  - Matched: $matchedCount');
        logger.d(
          'Provider loaded: ${providers.length} providers, ${merchants.length} merchants, ${terminals.length} terminals',
        );
      } else {
        // OWNER: Load all providers, merchants, and terminals
        logger.d('Owner role - loading all data...');

        logger.d('Fetching all terminals for Owner...');
        try {
          final terminalsSnapshot = await firebaseFirestore
              .collection('Terminals')
              .get();
          logger.d(
            'Found ${terminalsSnapshot.docs.length} total terminals in Firestore',
          );

          terminals.value = terminalsSnapshot.docs
              .map((doc) => EftposTerminal.fromFirestore(doc))
              .where((terminal) => terminal.deleted != true)
              .toList();
        } catch (e) {
          logger.e('Owner terminal read blocked: $e');
          terminals.value = [];
        }

        try {
          final providersSnapshot = await firebaseFirestore
              .collection('Providers')
              .get();
          providers.value = providersSnapshot.docs
              .map((doc) => ProviderModel.fromFirestore(doc))
              .toList();
          logger.d('Owner loaded ${providers.length} providers');
        } catch (e) {
          logger.e('Owner provider read blocked: $e');
          providers.value = [];
        }

        // Collect all provider keys for UI filtering
        final List<String> allProviderKeys = [];
        for (var provider in providers) {
          if (provider.keys != null) {
            allProviderKeys.addAll(provider.keys!);
          }
        }
        providerKey.value = allProviderKeys;
        logger.d('Owner provider keys populated: ${providerKey.length} keys');

        // SKIP MERCHANTS FOR NOW - Testing terminals access
        try {
          final merchantsSnapshot = await firebaseFirestore
              .collection('Users')
              .where('role', isEqualTo: 'Merchant')
              .get();
          merchants.value = merchantsSnapshot.docs
              .map((doc) => UserModel.fromFirestore(doc))
              .toList();
          merchants.value = []; // Empty for now
          logger.d('Owner merchants: ${merchants.length} (skipped)');
        } catch (e) {
          logger.e('Owner merchant read blocked: $e');
          merchants.value = [];
        }

        logger.d(
          'Owner loaded: ${providers.length} providers, ${merchants.length} merchants, ${terminals.length} terminals',
        );
      }
    } catch (e) {
      logger.e('Error loading business data: $e');
    } finally {
      try {
        await _setupRealtimeListeners();
      } catch (e) {
        logger.e('Error setting up real-time listeners: $e');
      }
    }
  }

  // (WIP) Sets up Firestore real-time listeners for providers, terminals, and merchants based on user role
  /// Setup real-time Firestore listeners
  Future<void> _setupRealtimeListeners() async {
    await _cancelRealtimeListeners();
    logger.d(
      'Setting up real-time listeners for role: ${userAccount.value.role}',
    );

    if (userAccount.value.role == 'Merchant') {
      // MERCHANT: Listen to all terminals and filter client-side
      // This handles both old merchantId (string) and new merchantIds (array) formats
      _businessSubscriptions.add(
        firebaseFirestore
            .collection('Terminals')
            .snapshots()
            .listen(
              (snapshot) {
                final merchantUid = auth.currentUser?.uid;
                terminals.value = snapshot.docs
                    .map((doc) => EftposTerminal.fromFirestore(doc))
                    .where((terminal) {
                      // Check if terminal is not deleted
                      if (terminal.deleted == true) return false;

                      // Check if merchant is assigned (supports both old and new format)
                      final merchantIds = terminal.merchantIds ?? [];
                      return merchantUid != null &&
                          merchantIds.contains(merchantUid);
                    })
                    .toList();

                // Update providerKey with terminal keys for UI filtering
                providerKey.value = terminals
                    .where((t) => t.key != null)
                    .map((t) => t.key!)
                    .toList();

                logger.d(
                  'Merchant terminals updated: ${terminals.length} terminals, ${providerKey.length} keys',
                );
              },
              onError: (error) {
                logger.e('Error loading merchant terminals: $error');
                // Set empty list on error to prevent hanging UI
                terminals.value = [];
              },
            ),
      );
    } else if (userAccount.value.role == 'Provider') {
      // PROVIDER: Listen to assigned providers and terminals (using provider keys)
      logger.d('🔧 Setting up Provider real-time listeners');

      final userProviderIds = userAccount.value.providers ?? [];
      if (userProviderIds.isEmpty) {
        providers.clear();
        providerKey.clear();
      } else {
        _businessSubscriptions.add(
          firebaseFirestore
              .collection('Providers')
              .where(FieldPath.documentId, whereIn: userProviderIds)
              .snapshots()
              .listen(
                (snapshot) {
                  providers.value = snapshot.docs
                      .map((doc) => ProviderModel.fromFirestore(doc))
                      .toList();
                  logger.d(
                    'Provider providers updated: ${providers.length} providers',
                  );

                  // Recalculate provider keys and update terminals
                  final List<String> providerKeys = [];
                  for (var provider in providers) {
                    if (provider.keys != null) {
                      providerKeys.addAll(provider.keys!);
                    }
                  }
                  // Update providerKey for UI filtering
                  providerKey.value = providerKeys;
                  logger.d(
                    'Provider keys updated: ${providerKeys.length} keys - $providerKeys',
                  );
                },
                onError: (error) {
                  logger.e('Error in Provider providers listener: $error');
                  providers.value = [];
                },
              ),
        );
      }

      // Listen to terminal changes (filter by provider keys)
      _businessSubscriptions.add(
        firebaseFirestore
            .collection('Terminals')
            .snapshots()
            .listen(
              (snapshot) {
                // Get current provider keys
                final List<String> providerKeys = [];
                for (var provider in providers) {
                  if (provider.keys != null) {
                    providerKeys.addAll(provider.keys!);
                  }
                }

                logger.d(
                  'Real-time terminals update: ${snapshot.docs.length} total terminals, checking against ${providerKeys.length} provider keys',
                );

                terminals.value = snapshot.docs
                    .map((doc) => EftposTerminal.fromFirestore(doc))
                    .where(
                      (terminal) =>
                          terminal.deleted != true &&
                          terminal.key != null &&
                          providerKeys.contains(terminal.key),
                    )
                    .toList();
                logger.d(
                  'Provider terminals updated: ${terminals.length} terminals matched',
                );
              },
              onError: (error) {
                logger.e('Error in Provider terminals listener: $error');
                terminals.value = [];
              },
            ),
      );
    } else {
      // OWNER: Listen to all providers, merchants, and terminals
      logger.d('🔧 Setting up Owner real-time listeners');

      _businessSubscriptions.add(
        firebaseFirestore
            .collection('Providers')
            .snapshots()
            .listen(
              (snapshot) {
                providers.value = snapshot.docs
                    .map((doc) => ProviderModel.fromFirestore(doc))
                    .toList();
                logger.d(
                  'Owner providers updated: ${providers.length} providers',
                );

                final List<String> allProviderKeys = [];
                for (var provider in providers) {
                  if (provider.keys != null) {
                    allProviderKeys.addAll(provider.keys!);
                  }
                }
                providerKey.value = allProviderKeys;
                logger.d(
                  'Owner provider keys updated: ${providerKey.length} keys',
                );
              },
              onError: (error) {
                logger.e('Owner provider listener blocked: $error');
                providers.value = [];
              },
            ),
      );

      // SKIP MERCHANTS LISTENER - Testing terminals access
      _businessSubscriptions.add(
        firebaseFirestore
            .collection('Users')
            .where('role', isEqualTo: 'Merchant')
            .snapshots()
            .listen(
              (snapshot) {
                merchants.value = snapshot.docs
                    .map((doc) => UserModel.fromFirestore(doc))
                    .toList();
                logger.d(
                  'Owner merchants updated: ${merchants.length} merchants',
                );
              },
              onError: (error) {
                logger.e('Owner merchant listener blocked: $error');
                merchants.value = [];
              },
            ),
      );

      _businessSubscriptions.add(
        firebaseFirestore
            .collection('Terminals')
            .snapshots()
            .listen(
              (snapshot) {
                terminals.value = snapshot.docs
                    .map((doc) => EftposTerminal.fromFirestore(doc))
                    .where((terminal) => terminal.deleted != true)
                    .toList();
                logger.d(
                  'Owner terminals updated: ${terminals.length} terminals',
                );
              },
              onError: (error) {
                logger.e('Owner terminal listener blocked: $error');
              },
            ),
      );
    }

    logger.d(
      '✓ Real-time listeners setup complete for ${userAccount.value.role}',
    );
  }

  // (WIP) Clears all user data and business data when user logs out
  /// Clear all data when user logs out
  void _clearAllData() {
    isUserLoggedIn.value = false;
    isAuthSecurityReady.value = false;
    is2FAEnabled.value = false;
    is2FAVerified.value = false;
    isEnrollmentRequired.value = false;
    userAccount.value = UserModel();
    providers.clear();
    merchants.clear();
    terminals.clear();
    providerKey.clear();
    logger.d('All data cleared');
  }

  Future<void> _cancelRealtimeListeners() async {
    final subscriptions = List<StreamSubscription<dynamic>>.from(
      _businessSubscriptions,
    );
    _businessSubscriptions.clear();
    await Future.wait(
      subscriptions.map((subscription) => subscription.cancel()),
    );
  }

  // (WIP) Signs out the current user from Firebase Auth
  /// Manual logout
  Future<void> logout() async {
    try {
      await auth.signOut();
      // Auth state listener will handle the rest
    } catch (e) {
      logger.e('Error during logout: $e');
    }
  }

  // ====================
  // 2FA FUNCTIONALITY
  // ====================

  /// Start authenticator-app setup through the server.
  Future<String> setup2FA() async {
    try {
      final user = auth.currentUser;
      if (user == null) throw Exception('No user logged in');

      final callable = firebaseFunctions.httpsCallable('setupTotp');
      final result = await callable.call();
      final uri = result.data['otpauthUri'];
      if (uri is! String || uri.isEmpty) {
        throw Exception('The server did not return setup data');
      }
      return uri;
    } catch (e) {
      logger.e('Error setting up 2FA: $e');
      rethrow;
    }
  }

  /// Verify authenticator setup and enable 2FA.
  Future<bool> verify2FASetup(String totpCode) async {
    try {
      final user = auth.currentUser;
      if (user == null) throw Exception('No user logged in');

      final callable = firebaseFunctions.httpsCallable('verifyTotpSetup');
      final result = await callable.call(<String, dynamic>{'code': totpCode});
      if (result.data['success'] == true) {
        is2FAEnabled.value = true;
        is2FAVerified.value = true;
        return true;
      }
      return false;
    } catch (e) {
      logger.e('Error verifying 2FA setup: $e');
      return false;
    }
  }

  /// Verify authenticator code for login.
  Future<bool> verify2FALogin(String totpCode) async {
    try {
      final user = auth.currentUser;
      if (user == null) throw Exception('No user logged in');

      final callable = firebaseFunctions.httpsCallable('verifyTotpLogin');
      final result = await callable.call(<String, dynamic>{'code': totpCode});
      if (result.data['success'] == true) {
        is2FAVerified.value = true;
        await _loadBusinessData();
        _navigateToAuthenticatedHome();
        return true;
      }

      return false;
    } catch (e) {
      logger.e('Error verifying 2FA login: $e');
      return false;
    }
  }

  /// Complete mandatory enrollment before loading protected portal data.
  Future<void> complete2FAEnrollment() async {
    if (auth.currentUser == null ||
        !isAuthSecurityReady.value ||
        !is2FAEnabled.value ||
        !is2FAVerified.value) {
      await logout();
      return;
    }

    isEnrollmentRequired.value = false;
    await _loadBusinessData();
    _navigateToAuthenticatedHome();
  }

  void _navigateToAuthenticatedHome() {
    if (userAccount.value.role == 'Merchant') {
      Get.offAllNamed(Routes.MERCHANT_DASHBOARD);
    } else {
      Get.offAllNamed(Routes.LAUNCHPAD_PAGE);
    }
  }

  /// Disable 2FA for the current user
  Future<bool> disable2FA(String password) async {
    try {
      final user = auth.currentUser;
      if (user == null) throw Exception('No user logged in');

      // Re-authenticate user before disabling 2FA
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);

      final callable = firebaseFunctions.httpsCallable('disableTotp');
      final result = await callable.call();
      if (result.data['success'] != true) return false;

      is2FAEnabled.value = false;
      is2FAVerified.value = false;

      return true;
    } catch (e) {
      logger.e('Error disabling 2FA: $e');
      return false;
    }
  }

  // (WIP) Cleanup method called when controller is disposed
  @override
  void onClose() {
    unawaited(_cancelRealtimeListeners());
    super.onClose();
  }

  // ====================
  // UTILITY METHODS
  // ====================

  /// Check if user has completed 2FA verification
  bool get isFullyAuthenticated =>
      isUserLoggedIn.value &&
      isAuthSecurityReady.value &&
      is2FAEnabled.value &&
      is2FAVerified.value;

  /// Get user display name
  String get userDisplayName =>
      userAccount.value.displayName ??
      auth.currentUser?.email ??
      'Unknown User';

  /// Check if user has admin privileges
  bool get isAdmin => userAccount.value.role == 'admin';

  /// Manually reload terminal data (for debugging)
  Future<void> reloadTerminalData() async {
    try {
      logger.d('Manually reloading terminal data...');

      // Ensure Firebase is initialized
      await firebaseInitialization;

      // Get fresh terminal data
      final snapshot = await firebaseFirestore.collection('Terminals').get();
      logger.d('Found ${snapshot.docs.length} terminals in Firestore');

      List<EftposTerminal> temp = [];

      for (var doc in snapshot.docs) {
        try {
          final terminal = EftposTerminal.fromFirestore(doc);
          temp.add(terminal);
          logger.d('Loaded terminal: ${terminal.id} - ${terminal.deviceName}');
        } catch (e) {
          logger.e('Error parsing terminal ${doc.id}: $e');
          logger.e('Terminal data: ${doc.data()}');
        }
      }

      terminals.value = temp;
      logger.d('Successfully reloaded ${temp.length} terminals');
    } catch (e) {
      logger.e('Error reloading terminal data: $e');
    }
  }

  /// Get data status for debugging
  Map<String, dynamic> getDataStatus() {
    return {
      'isUserLoggedIn': isUserLoggedIn.value,
      'terminalsCount': terminals.length,
      'providersCount': providers.length,
      'userRole': userAccount.value.role,
      'is2FAEnabled': is2FAEnabled.value,
      'is2FAVerified': is2FAVerified.value,
    };
  }
}
