import 'package:anywhereservice/app/modules/launchpad_page/controllers/launchpad_page_controller.dart';
import 'package:anywhereservice/app/modules/account_settings_page/views/account_settings_page_view.dart';
import 'package:anywhereservice/app/modules/dashboard_page/views/dashboard_page_view.dart';
import 'package:anywhereservice/app/modules/emulator_page/views/emulator_page_view.dart';
// import 'package:anywhereservice/app/modules/merchant_approval_page/views/merchant_approval_view.dart'; // Removed - no approval workflow
import 'package:anywhereservice/app/modules/merchant_accounts_page/views/merchant_accounts_view.dart';
import 'package:anywhereservice/app/modules/providers_page/views/providers_page_view.dart';
import 'package:anywhereservice/app/modules/providerslist_page/views/providerslist_page_view.dart';
import 'package:anywhereservice/app/modules/reports_page/views/reports_page_view.dart';
import 'package:anywhereservice/app/modules/terminals_page/views/terminals_page_view.dart';
import 'package:anywhereservice/app/modules/terminals_map_page/views/terminals_map_page_view.dart';
import 'package:anywhereservice/app/routes/app_pages.dart';
import 'package:anywhereservice/classes/background.dart';
import 'package:anywhereservice/classes/eftposterminal.dart';
import 'package:anywhereservice/classes/provider.dart';
import 'package:anywhereservice/controller.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:anywhereservice/howtopage.dart';
import 'package:anywhereservice/services/qr_generator_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:menu_bar/menu_bar.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:kite/kite_ui.dart';

class LaunchpadPageView extends GetView<LaunchpadPageController> {
  final ServerController serverController = Get.find<ServerController>();

  LaunchpadPageView({super.key});
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: context.colors.background,
        body: Obx(
          () => serverController.isUserLoggedIn.value
              ? MenuBarWidget(
                  menuButtonStyle: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(Colors.white),
                  ),
                  barStyle: MenuStyle(
                    backgroundColor: WidgetStateProperty.all(Colors.white),
                  ),
                  barButtons: [
                    BarButton(
                      text: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(width: 30, height: 30, child: PulsingLogo()),
                          SizedBox(width: 8),
                          Text(
                            "PayX",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      submenu: SubMenu(menuItems: []),
                    ),
                    BarButton(
                      text: Text(
                        'Dashboard',
                        style: TextStyle(fontSize: 14, color: Colors.black),
                      ),
                      submenu: SubMenu(
                        menuItems: [
                          custMenuButton('Dashboard', '', Icons.home, () {
                            controller.page.value = 'Dashboard';
                          }, true),
                          // custMenuButton('Rest API', '', Icons.api, () {
                          //   controller.page.value = 'API';
                          // }, true),
                        ],
                      ),
                    ),
                    if (serverController.userAccount.value.role == 'Owner' ||
                        serverController.userAccount.value.role == 'Provider')
                      BarButton(
                        text: Text(
                          'Providers',
                          style: TextStyle(fontSize: 14, color: Colors.black),
                        ),
                        submenu: SubMenu(
                          menuItems: [
                            custMenuButton(
                              'Terminals by Provider',
                              '',
                              Icons.account_balance,
                              () {
                                controller.page.value = 'List';
                              },
                              true,
                            ),
                            custMenuButton(
                              'Create',
                              '',
                              Icons.account_balance,
                              () {
                                controller.page.value = 'Create';
                              },
                              true,
                            ),
                          ],
                        ),
                      ),
                    if (serverController.userAccount.value.role == 'Owner' ||
                        serverController.userAccount.value.role == 'Provider')
                      BarButton(
                        text: Text(
                          'Tools',
                          style: TextStyle(fontSize: 14, color: Colors.black),
                        ),
                        submenu: SubMenu(
                          menuItems: [
                            custMenuButton(
                              'QR Generator',
                              '',
                              Icons.qr_code,
                              () {
                                controller.openQRGenerator();
                              },
                              true,
                            ),
                          ],
                        ),
                      ),
                    if (serverController.userAccount.value.role == 'Owner')
                      BarButton(
                        text: Text(
                          'Map',
                          style: TextStyle(fontSize: 14, color: Colors.black),
                        ),
                        submenu: SubMenu(
                          menuItems: [
                            custMenuButton(
                              'Terminal Locations',
                              '',
                              Icons.map,
                              () {
                                controller.page.value = 'TerminalsMap';
                              },
                              true,
                            ),
                          ],
                        ),
                      ),

                    if (serverController.userAccount.value.role == 'Owner')
                      BarButton(
                        text: Text(
                          'Reports',
                          style: TextStyle(fontSize: 14, color: Colors.black),
                        ),
                        submenu: SubMenu(
                          menuItems: [
                            custMenuButton(
                              'Terminal Services Report',
                              '',
                              Icons.assessment,
                              () {
                                controller.page.value = 'Reports';
                              },
                              true,
                            ),
                          ],
                        ),
                      ),
                    if (serverController.userAccount.value.role == 'Owner')
                      BarButton(
                        text: Text(
                          'Merchants',
                          style: TextStyle(fontSize: 14, color: Colors.black),
                        ),
                        submenu: SubMenu(
                          menuItems: [
                            custMenuButton(
                              'Manage Accounts',
                              '',
                              Icons.people,
                              () {
                                controller.page.value = 'MerchantAccounts';
                              },
                              true,
                            ),
                            // Pending Approvals removed - merchants created directly by Owners
                            // custMenuButton(
                            //   'Pending Approvals',
                            //   '',
                            //   Icons.people_outline,
                            //   () {
                            //     controller.page.value = 'MerchantApproval';
                            //   },
                            //   true,
                            // ),
                          ],
                        ),
                      ),
                    // if (serverController.userAccount.value.role == 'Owner')
                    //   BarButton(
                    //     text: Text(
                    //       'MID Requests',
                    //       style: TextStyle(fontSize: 14, color: Colors.black),
                    //     ),
                    //     submenu: SubMenu(menuItems: [
                    //       custMenuButton('Pending', '', Icons.account_balance,
                    //           () {}, true),
                    //       custMenuButton('Create', '', Icons.account_balance,
                    //           () {
                    //         controller.page.value = 'onboarding';
                    //       }, true),
                    //     ]),
                    //   ),
                    if (serverController.userAccount.value.role == 'Provider')
                      BarButton(
                        text: Text(
                          'Terminals',
                          style: TextStyle(fontSize: 14, color: Colors.black),
                        ),
                        submenu: SubMenu(
                          menuItems: [
                            custMenuButton('Checker', '', Icons.search, () {
                              controller.openTerminalChecker();
                            }, true),

                            custMenuButton('Map View', '', Icons.map, () {
                              controller.page.value = 'TerminalsMap';
                            }, true),
                          ],
                        ),
                      ),
                    BarButton(
                      text: Text(
                        'Welcome, ${serverController.userAccount.value.displayName ?? 'User'}',
                        style: TextStyle(fontSize: 14, color: Colors.black),
                      ),
                      submenu: SubMenu(
                        menuItems: [
                          custMenuButton(
                            'Account Settings',
                            '',
                            Icons.settings,
                            () {
                              controller.page.value = 'AccountSettings';
                            },
                            true,
                          ),
                          custMenuButton('Logout', '', Icons.logout, () {
                            auth.signOut();
                            Get.offAllNamed(Routes.LOGIN_PAGE);
                          }, true),
                        ],
                      ),
                    ),
                  ],
                  child: Obx(
                    () => Stack(
                      fit: StackFit.expand,
                      children: [
                        const Background(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: controller.page.value == 'Terminals'
                                    ? TerminalsPageView()
                                    : controller.page.value == 'TerminalsMap'
                                    ? TerminalsMapPageView()
                                    : controller.page.value ==
                                          'MerchantAccounts'
                                    ? MerchantAccountsView()
                                    // : controller.page.value ==
                                    //       'MerchantApproval'
                                    // ? MerchantApprovalView()
                                    : controller.page.value == 'Create'
                                    ? ProvidersPageView()
                                    : controller.page.value == 'List'
                                    ? ProviderslistPageView()
                                    : controller.page.value == 'Reports'
                                    ? ReportsPageView()
                                    : controller.page.value == 'Emulator'
                                    ? EmulatorPageView()
                                    : controller.page.value == 'API'
                                    ? WebSocketHowToPage()
                                    : controller.page.value == 'AccountSettings'
                                    ? AccountSettingsPageView()
                                    // : controller.page.value ==
                                    //         'onboarding'
                                    //     ? OnboardingPageView()
                                    : DashboardPageView(),
                              ),
                            ),
                          ],
                        ),

                        // Terminal Checker Dialog Overlay
                        Obx(
                          () => controller.showTerminalChecker.value
                              ? _buildTerminalCheckerDialog(context)
                              : SizedBox.shrink(),
                        ),

                        // QR Generator Dialog Overlay
                        Obx(
                          () => controller.showQRGenerator.value
                              ? _buildQRGeneratorDialog(context)
                              : SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                )
              : Container(
                  child: Center(
                    child: SpinKitDancingSquare(color: Colors.blue, size: 50.0),
                  ),
                ),
        ),
      ),
    );
  }

  MenuButton custMenuButton(
    String text,
    String hotkey,
    IconData icon,
    VoidCallback? onTap,
    bool? enabled,
  ) {
    return MenuButton(
      text: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 11,
                color: enabled == false
                    ? Colors.grey
                    : controller.page.value == text
                    ? Colors.amber
                    : null,
              ),
              SizedBox(width: 5),
              Text(
                text,
                style: TextStyle(
                  fontSize: 11,
                  color: enabled == false
                      ? Colors.grey
                      : controller.page.value == text
                      ? Colors.amber
                      : null,
                ),
              ),
            ],
          ),
          SizedBox(width: 6),
          Text(
            hotkey,
            style: TextStyle(
              fontSize: 8,
              color: enabled == false ? Colors.grey : null,
            ),
          ),
        ],
      ),
      onTap: onTap,
    );
  }

  /// Build Terminal Checker Dialog
  Widget _buildTerminalCheckerDialog(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Card(
          child: Container(
            width: 500,
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Icon(Icons.search, size: 24, color: Colors.blue[600]),
                    SizedBox(width: 8),
                    Text(
                      'Terminal Checker',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => controller.closeTerminalChecker(),
                    ),
                  ],
                ),
                Divider(height: 20),

                // Search Field
                Text(
                  'Enter Serial Number, Device Name, or Terminal ID (searches ALL terminals including deleted):',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: controller.searchController,
                  decoration: InputDecoration(
                    hintText: 'e.g., TERMINAL001 or Device Name',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    suffixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) =>
                      controller.searchTerminalBySerial(value),
                ),
                SizedBox(height: 20),

                // Results
                Obx(
                  () => controller.isSearching.value
                      ? Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue[200]!),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Searching all terminals (including deleted)...',
                                style: TextStyle(color: Colors.blue[700]),
                              ),
                            ],
                          ),
                        )
                      : controller.terminalSearchQuery.value.isEmpty
                      ? Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.grey[600]),
                              SizedBox(width: 8),
                              Text(
                                'Enter a search term to find terminal information',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        )
                      : controller.foundTerminal.value == null
                      ? Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red[200]!),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, color: Colors.red[600]),
                              SizedBox(width: 8),
                              Text(
                                'No terminal found matching "${controller.terminalSearchQuery.value}"',
                                style: TextStyle(color: Colors.red[700]),
                              ),
                            ],
                          ),
                        )
                      : _buildTerminalInfo(controller.foundTerminal.value!),
                ),

                SizedBox(height: 20),

                // Close Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => controller.closeTerminalChecker(),
                      child: Text('Close'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build Terminal Information Display
  Widget _buildTerminalInfo(EftposTerminal terminal) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: terminal.deleted == true
            ? Colors.red[50]
            : terminal.activate == true
            ? Colors.green[50]
            : Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: terminal.deleted == true
              ? Colors.red[300]!
              : terminal.activate == true
              ? Colors.green[200]!
              : Colors.orange[200]!,
          width: terminal.deleted == true ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(
                terminal.activate == true ? Icons.check_circle : Icons.cancel,
                color: terminal.activate == true ? Colors.green : Colors.red,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                terminal.deviceName ?? 'Unknown Device',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              Spacer(),
              if (terminal.deleted == true)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'DELETED',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12),

          // Info Grid
          _buildInfoRow('Terminal ID:', terminal.id ?? 'N/A'),
          _buildInfoRow('Status:', terminal.status ?? 'Unknown'),
          _buildInfoRow('Active:', terminal.activate == true ? 'Yes' : 'No'),
          _buildInfoRow('Deleted:', terminal.deleted == true ? 'Yes' : 'No'),
          _buildInfoRow('Activated Date:', _getActivatedDate(terminal)),
          _buildInfoRow(
            'Last Seen:',
            terminal.lastSeen != null
                ? '${terminal.lastSeen!.day}/${terminal.lastSeen!.month}/${terminal.lastSeen!.year} ${terminal.lastSeen!.hour}:${terminal.lastSeen!.minute.toString().padLeft(2, '0')}'
                : 'Never',
          ),
          _buildInfoRow(
            'Last Transaction:',
            terminal.lastTransactionTime ?? 'No transactions',
          ),
          _buildInfoRow('Location:', terminal.location ?? 'Not set'),
          _buildInfoRow('Connection:', terminal.connectionType ?? 'Unknown'),
          _buildInfoRow('Payment App:', terminal.paymentAPP ?? 'Not set'),
          if (terminal.ip?.isNotEmpty == true)
            _buildInfoRow('IP Address:', terminal.ip!),
          if (terminal.deviceInfo != null && terminal.deviceInfo!.isNotEmpty)
            _buildInfoRow('Device Info:', terminal.deviceInfo.toString()),
        ],
      ),
    );
  }

  /// Build information row
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 13, color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }

  /// Extract activated/created date from terminal data
  String _getActivatedDate(EftposTerminal terminal) {
    if (terminal.data == null) return 'Not available';

    final data = terminal.data!;

    // Check for various possible date field names
    final List<String> dateFields = [
      'activatedAt',
      'createdAt',
      'created',
      'dateCreated',
      'activatedDate',
      'createdDate',
      'timestamp',
    ];

    for (String field in dateFields) {
      final value = data[field];
      if (value != null) {
        try {
          DateTime? dateTime;

          if (value is Timestamp) {
            dateTime = value.toDate();
          } else if (value is DateTime) {
            dateTime = value;
          } else if (value is String) {
            dateTime = DateTime.tryParse(value);
          } else if (value is int) {
            // Unix timestamp (milliseconds)
            dateTime = DateTime.fromMillisecondsSinceEpoch(value);
          }

          if (dateTime != null) {
            return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
          }
        } catch (e) {
          // Continue to next field if parsing fails
          continue;
        }
      }
    }

    return 'Not available';
  }

  /// Build QR Generator Dialog
  Widget _buildQRGeneratorDialog(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Card(
          child: Container(
            width: 700,
            padding: EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Icon(Icons.qr_code, size: 24, color: Colors.blue[600]),
                    SizedBox(width: 8),
                    Text(
                      'QR Code Generator - Terminal Provisioning',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => controller.closeQRGenerator(),
                    ),
                  ],
                ),
                Divider(height: 24),

                // Provider Selection (Searchable)
                Text(
                  'Select Provider:',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                Obx(() {
                  // Filter providers based on user role
                  final userRole = serverController.userAccount.value.role;

                  List<ProviderModel> activeProviders;

                  if (userRole == 'Owner') {
                    // Owners see all active providers
                    activeProviders = serverController.providers
                        .where((p) => p.active == true)
                        .toList();
                  } else if (userRole == 'Provider') {
                    // Provider records are already scoped by Users.providers.
                    activeProviders = serverController.providers
                        .where((p) => p.active == true)
                        .toList();
                  } else {
                    // Default: no providers
                    activeProviders = [];
                  }

                  if (activeProviders.isEmpty) {
                    return Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        border: Border.all(color: Colors.orange[200]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning, color: Colors.orange[700]),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'No active providers available',
                              style: TextStyle(color: Colors.orange[900]),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Autocomplete<String>(
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return activeProviders
                            .map((p) => p.companyName ?? '')
                            .toList();
                      }
                      return activeProviders
                          .where(
                            (provider) => provider.companyName!
                                .toLowerCase()
                                .contains(textEditingValue.text.toLowerCase()),
                          )
                          .map((p) => p.companyName ?? '')
                          .toList();
                    },
                    onSelected: (String selection) {
                      final provider = activeProviders.firstWhere(
                        (p) => p.companyName == selection,
                      );
                      controller.selectedProvider.value = provider;
                      // Clear QR code when provider changes
                      controller.generatedQRData.value = '';
                    },
                    fieldViewBuilder:
                        (
                          BuildContext context,
                          TextEditingController textEditingController,
                          FocusNode focusNode,
                          VoidCallback onFieldSubmitted,
                        ) {
                          return TextFormField(
                            controller: textEditingController,
                            focusNode: focusNode,
                            decoration: InputDecoration(
                              hintText: 'Search providers...',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              suffixIcon: Icon(Icons.search),
                              prefixIcon:
                                  controller.selectedProvider.value != null
                                  ? Icon(Icons.business, color: Colors.green)
                                  : null,
                            ),
                          );
                        },
                  );
                }),
                SizedBox(height: 8),
                // Display selected provider info
                // Obx(() {
                //   if (controller.selectedProvider.value != null) {
                //     final provider = controller.selectedProvider.value!;
                //     return Container(
                //       padding: EdgeInsets.all(12),
                //       decoration: BoxDecoration(
                //         color: Colors.green[50],
                //         border: Border.all(color: Colors.green[200]!),
                //         borderRadius: BorderRadius.circular(8),
                //       ),
                //       child: Column(
                //         crossAxisAlignment: CrossAxisAlignment.start,
                //         children: [
                //           Row(
                //             children: [
                //               Icon(
                //                 Icons.check_circle,
                //                 color: Colors.green[700],
                //                 size: 18,
                //               ),
                //               SizedBox(width: 8),
                //               Text(
                //                 'Selected: ${provider.companyName}',
                //                 style: TextStyle(
                //                   fontWeight: FontWeight.w600,
                //                   color: Colors.green[900],
                //                 ),
                //               ),
                //             ],
                //           ),
                //           SizedBox(height: 4),
                //           SelectableText(
                //             'API Key: ${provider.keys?.isNotEmpty == true ? provider.keys![0].substring(0, 20) + "..." : "N/A"}',
                //             style: TextStyle(
                //               fontSize: 12,
                //               color: Colors.green[800],
                //             ),
                //           ),
                //         ],
                //       ),
                //     );
                //   }
                //   return SizedBox.shrink();
                // }),
                // SizedBox(height: 16),

                // Serial Number Input
                Text(
                  'Terminal Serial Number:',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: controller.serialNumberController,
                  decoration: InputDecoration(
                    hintText: 'e.g., NTF211NH3449F0153',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (value) {
                    // Clear QR code if input changes
                    if (controller.generatedQRData.value.isNotEmpty) {
                      controller.generatedQRData.value = '';
                    }
                  },
                ),
                SizedBox(height: 24),

                // Generate Button
                Center(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final serial = controller.serialNumberController.text
                          .trim();
                      final provider = controller.selectedProvider.value;

                      if (serial.isEmpty) {
                        Get.snackbar(
                          'Validation Error',
                          'Please enter terminal serial number',
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.red[100],
                          colorText: Colors.red[900],
                        );
                        return;
                      }

                      if (provider == null) {
                        Get.snackbar(
                          'Validation Error',
                          'Please select a provider',
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.red[100],
                          colorText: Colors.red[900],
                        );
                        return;
                      }

                      if (provider.keys?.isEmpty ?? true) {
                        Get.snackbar(
                          'Validation Error',
                          'Selected provider has no API keys',
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.red[100],
                          colorText: Colors.red[900],
                        );
                        return;
                      }

                      try {
                        // Generate encrypted QR data using provider's API key
                        final encryptedData =
                            QRGeneratorService.generateEncryptedParams(
                              serial,
                              provider
                                  .keys![0], // Use first API key from provider
                              provider.companyName ??
                                  'Unknown', // Use company name
                            );
                        controller.generatedQRData.value = encryptedData;

                        Get.snackbar(
                          'Success',
                          'QR code generated successfully!',
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.green[100],
                          colorText: Colors.green[900],
                        );
                      } catch (e) {
                        Get.snackbar(
                          'Generation Error',
                          'Failed to generate QR code: $e',
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.red[100],
                          colorText: Colors.red[900],
                        );
                      }
                    },
                    icon: Icon(Icons.qr_code_2),
                    label: Text('Generate QR Code'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 24),

                // QR Code Display
                Obx(() {
                  if (controller.generatedQRData.value.isEmpty) {
                    return Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.qr_code_scanner,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            SizedBox(height: 8),
                            Text(
                              'QR Code will appear here after generation',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green[300]!, width: 2),
                    ),
                    child: Row(
                      children: [
                        // QR Code
                        Container(
                          padding: EdgeInsets.all(16),
                          color: Colors.white,
                          child: QrImageView(
                            data: controller.generatedQRData.value,
                            version: QrVersions.auto,
                            size: 250.0,
                            backgroundColor: Colors.white,
                          ),
                        ),
                        // SizedBox(width: 16),

                        // Instructions
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    size: 18,
                                    color: Colors.blue[700],
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Instructions:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blue[900],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              Text(
                                '1. Scan this QR code with your PayX CloudLink app\n'
                                '2. The app will automatically decrypt the parameters\n'
                                '3. Terminal will be provisioned with the configuration',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue[800],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                SizedBox(height: 20),

                // Close Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => controller.closeQRGenerator(),
                      child: Text('Close'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
