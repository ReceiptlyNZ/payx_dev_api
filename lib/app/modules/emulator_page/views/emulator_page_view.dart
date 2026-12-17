import 'package:anywhereservice/app/modules/launchpad_page/controllers/launchpad_page_controller.dart';
import 'package:anywhereservice/controller.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:anywhereservice/classes/transaction_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:get/get.dart';

import '../controllers/emulator_page_controller.dart';

class EmulatorPageView extends GetView<EmulatorPageController> {
  final LaunchpadPageController launchpadPageController =
      Get.find<LaunchpadPageController>();
  final ServerController serverController = Get.find<ServerController>();

  EmulatorPageView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    return Container(
      height: double.infinity,
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 5,
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: viewport.width < 900
          ? Column(
              children: [
                Expanded(flex: 3, child: _buildMainContent(context)),
                const SizedBox(height: 12),
                Expanded(flex: 2, child: _buildTransactionsList()),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: _buildMainContent(context)),
                const SizedBox(width: 16),
                Expanded(flex: 1, child: _buildTransactionsList()),
              ],
            ),
    );
  }

  Widget _buildConsoleLayout(BuildContext context) {
    final terminal = serverController.terminals.firstWhere(
      (element) => element.id == serverController.emulator.value,
    );
    final terminalRef = firebaseFirestore
        .collection('Terminals')
        .doc(serverController.emulator.value);
    // final isOwner = serverController.userAccount.value.role == 'Owner';
    final role = serverController.userAccount.value.role;

    return Column(
      children: [
        SizedBox(
          height: 40,
          child: Row(
            children: [
              IconButton(
                tooltip: role == 'Provider'
                    ? 'Back to providers'
                    : 'Back to terminals',
                visualDensity: VisualDensity.compact,
                onPressed: () => launchpadPageController.page.value =
                    role == 'Provider' ? 'List' : 'Terminals',
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  terminal.deviceName?.isNotEmpty == true
                      ? terminal.deviceName!
                      : terminal.id ?? 'Terminal',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _consoleIconButton(
                terminal.activate == true
                    ? 'Deactivate terminal'
                    : 'Activate terminal',
                terminal.activate == true
                    ? Icons.power_settings_new
                    : Icons.power,
                terminal.activate == true ? Colors.green : Colors.orange,
                () => terminalRef.update({
                  'activate': !(terminal.activate ?? false),
                }),
              ),
              _consoleIconButton(
                terminal.showMenu == true ? 'Hide menu' : 'Show menu',
                Icons.restaurant_menu,
                terminal.showMenu == true ? Colors.teal : Colors.grey,
                () => terminalRef.update({
                  'showMenu': !(terminal.showMenu ?? false),
                }),
              ),
              _consoleIconButton(
                terminal.backgroundService == true
                    ? 'Disable background service'
                    : 'Enable background service',
                Icons.sync,
                terminal.backgroundService == true ? Colors.teal : Colors.grey,
                () => terminalRef.update({
                  'backgroundService': !(terminal.backgroundService ?? false),
                }),
              ),
              _consoleIconButton(
                terminal.manual == true
                    ? 'Disable manual mode'
                    : 'Enable manual mode',
                Icons.touch_app,
                terminal.manual == true ? Colors.teal : Colors.grey,
                () =>
                    terminalRef.update({'manual': !(terminal.manual ?? false)}),
              ),
              _consoleIconButton(
                terminal.plainReceipt == true
                    ? 'Use HTML receipt'
                    : 'Use plain receipt',
                Icons.receipt_long,
                Colors.blueGrey,
                () => terminalRef.update({
                  'plainReceipt': !(terminal.plainReceipt ?? false),
                }),
              ),
              _consoleIconButton(
                'Delete terminal',
                Icons.delete_outline,
                Colors.red,
                () => Get.defaultDialog(
                  title: 'Delete Terminal',
                  middleText:
                      'Are you sure you want to delete this terminal?\n\nThe record will be marked deleted; its history will remain.',
                  textConfirm: 'Delete',
                  textCancel: 'Cancel',
                  confirmTextColor: Colors.white,
                  buttonColor: Colors.red,
                  onConfirm: () {
                    terminalRef.update({'activate': false, 'deleted': true});
                    launchpadPageController.page.value = role == 'Provider'
                        ? 'List'
                        : 'Terminals';
                    Get.back();
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Column(
            children: [
              Expanded(
                flex: 2,
                child: Obx(() {
                  final currentTerminal = serverController.terminals.firstWhere(
                    (element) => element.id == serverController.emulator.value,
                  );
                  return _consoleDataPanel(
                    'Terminal Data',
                    Icons.terminal,
                    Colors.blue,
                    currentTerminal.data?['data']?.toString() ?? 'No data',
                  );
                }),
              ),
              const SizedBox(height: 8),
              Expanded(
                flex: 3,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          Expanded(
                            flex: 2,
                            child: _consolePanel(
                              'Terminal Configuration',
                              Icons.settings_outlined,
                              Column(
                                children: [
                                  _terminalConfigField(
                                    label: 'Device name',
                                    value: terminal.deviceName ?? '',
                                    firestoreField: 'deviceName',
                                    onChanged: (value) =>
                                        terminal.deviceName = value,
                                    onPush: () => terminalRef.update({
                                      'deviceName': terminal.deviceName,
                                    }),
                                  ),
                                  _terminalConfigField(
                                    label: 'Provider logo URL',
                                    value: terminal.providerLogo ?? '',
                                    firestoreField: 'providerLogo',
                                    onChanged: (value) =>
                                        terminal.providerLogo = value,
                                    onPush: () => terminalRef.update({
                                      'providerLogo': terminal.providerLogo,
                                    }),
                                  ),
                                  _terminalConfigField(
                                    label: 'Web app URL',
                                    value: terminal.providerWebAPP ?? '',
                                    firestoreField: 'providerWebAPP',
                                    onChanged: (value) =>
                                        terminal.providerWebAPP = value,
                                    onPush: () => terminalRef.update({
                                      'providerWebAPP': terminal.providerWebAPP,
                                    }),
                                  ),
                                  _terminalConfigField(
                                    label: 'SoftPOS UID',
                                    controller: controller.softposUID,
                                    onPush: () => terminalRef.update({
                                      'ssUserId': controller.softposUID.text,
                                    }),
                                  ),
                                  _terminalConfigField(
                                    label: 'SoftPOS SID',
                                    controller: controller.softposSID,
                                    onPush: () => terminalRef.update({
                                      'ssDeveloperId':
                                          controller.softposSID.text,
                                    }),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // const SizedBox(height: 8),
                          // SizedBox(
                          //   height: 34,
                          //   child: Row(
                          //     children: [
                          //       const Icon(Icons.info_outline, size: 16),
                          //       const SizedBox(width: 8),
                          //       const Text(
                          //         'Status',
                          //         style: TextStyle(fontWeight: FontWeight.w600),
                          //       ),
                          //       const SizedBox(width: 8),
                          //       Expanded(
                          //         child: AutoSizeText(
                          //           terminal.status ?? 'Unknown',
                          //           maxLines: 1,
                          //           style: const TextStyle(fontSize: 12),
                          //         ),
                          //       ),
                          //       TextButton.icon(
                          //         onPressed: () {
                          //           terminalRef.update({
                          //             'data': '',
                          //             'merchantList': [],
                          //           });
                          //           serverController.terminals.refresh();
                          //         },
                          //         icon: const Icon(
                          //           Icons.cleaning_services,
                          //           size: 14,
                          //         ),
                          //         label: const Text('Clear'),
                          //       ),
                          //     ],
                          //   ),
                          // ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: _consolePanel(
                              'RKI / Login',
                              Icons.vpn_key_outlined,
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _consoleInput(
                                          'RKI ID',
                                          controller.rkiId,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: _consoleInput(
                                          'RKI Pass',
                                          controller.rkiPass,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _consoleAction(
                                          'RKI',
                                          Icons.vpn_key,
                                          Colors.blue,
                                          () => terminalRef.update({
                                            'merchant':
                                                controller.merchantLane.text,
                                            'id': controller.rkiId.text,
                                            'pass': controller.rkiPass.text,
                                            'rki': true,
                                          }),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: _consoleAction(
                                          'Login',
                                          Icons.login,
                                          Colors.blue,
                                          () => terminalRef.update({
                                            'merchant':
                                                controller.merchantLane.text,
                                            'login': true,
                                          }),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 6,
                      child: Column(
                        children: [
                          Expanded(
                            flex: 3,
                            child: _consolePanel(
                              'Transaction Actions',
                              Icons.point_of_sale,
                              Column(
                                children: [
                                  _consoleInput(
                                    'Amount (cents)',
                                    controller.amount,
                                    keyboardType: TextInputType.number,
                                  ),
                                  const SizedBox(height: 6),
                                  _consoleInput(
                                    'Merchant lane',
                                    controller.merchantLane,
                                    keyboardType: TextInputType.number,
                                  ),
                                  const SizedBox(height: 6),
                                  _consoleInput(
                                    'Transaction ID',
                                    controller.transId,
                                  ),
                                  const SizedBox(height: 6),
                                  _consoleInput(
                                    'Surcharge',
                                    controller.surcharge,
                                    keyboardType: TextInputType.number,
                                  ),
                                  const SizedBox(height: 8),
                                  Expanded(
                                    child: GridView.count(
                                      crossAxisCount: 4,
                                      mainAxisSpacing: 5,
                                      crossAxisSpacing: 5,
                                      childAspectRatio: 2.25,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      children: [
                                        _consoleAction(
                                          'Payment',
                                          Icons.point_of_sale,
                                          Colors.blue,
                                          () => terminalRef.update({
                                            'merchant':
                                                controller.merchantLane.text,
                                            'amount': controller.amount.text,
                                            'transId': controller.transId.text,
                                            'surcharge':
                                                controller.surcharge.text,
                                            'payment': true,
                                          }),
                                        ),
                                        _consoleAction(
                                          'MOTO',
                                          Icons.credit_card,
                                          Colors.indigo,
                                          _showMotoDialog,
                                        ),
                                        _consoleAction(
                                          'Refund',
                                          Icons.currency_exchange,
                                          Colors.blue,
                                          () => terminalRef.update({
                                            'merchant':
                                                controller.merchantLane.text,
                                            'amount': controller.amount.text,
                                            'transId': controller.transId.text,
                                            'refund': true,
                                          }),
                                        ),
                                        if (terminal.paymentAPP
                                                ?.toUpperCase()
                                                .contains('PJS') ==
                                            true)
                                          _consoleAction(
                                            'Cash Out',
                                            Icons.payments_outlined,
                                            Colors.teal,
                                            () => terminalRef.update({
                                              'merchant':
                                                  controller.merchantLane.text,
                                              'amount': controller.amount.text,
                                              'transId':
                                                  controller.transId.text,
                                              'audio': controller
                                                  .checkboxAudio
                                                  .value,
                                              'paymentMedia': 'PJS',
                                              'cashOut': true,
                                            }),
                                          ),
                                        _consoleAction(
                                          'Accept Sig',
                                          Icons.draw_outlined,
                                          Colors.blue,
                                          () => terminalRef.update({
                                            'acceptSignature': true,
                                          }),
                                        ),
                                        _consoleAction(
                                          'Cancel',
                                          Icons.cancel_outlined,
                                          Colors.red,
                                          () => terminalRef.update({
                                            'cancel': true,
                                          }),
                                        ),
                                        _consoleAction(
                                          controller.checkboxAudio.value
                                              ? 'Audio on'
                                              : 'Audio off',
                                          Icons.volume_up_outlined,
                                          Colors.blueGrey,
                                          () =>
                                              controller.checkboxAudio.toggle(),
                                        ),
                                        _consoleAction(
                                          'Preauth',
                                          Icons.lock_clock,
                                          Colors.orange,
                                          () => terminalRef.update({
                                            'preauth': true,
                                          }),
                                        ),
                                        _consoleAction(
                                          'Capture',
                                          Icons.lock_open,
                                          Colors.orange,
                                          () => terminalRef.update({
                                            'preauthCapture': true,
                                          }),
                                        ),
                                        _consoleAction(
                                          'Complete',
                                          Icons.check_circle_outline,
                                          Colors.orange,
                                          () => terminalRef.update({
                                            'preauthComplete': true,
                                          }),
                                        ),
                                        _consoleAction(
                                          'Partial',
                                          Icons.pie_chart_outline,
                                          Colors.orange,
                                          () => terminalRef.update({
                                            'preauthPartial': true,
                                          }),
                                        ),
                                        _consoleAction(
                                          'Search',
                                          Icons.search,
                                          Colors.orange,
                                          () => terminalRef.update({
                                            'preauthSearch': true,
                                          }),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 120,
                                        child: _consoleInput(
                                          'STAN',
                                          controller.stan,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      _consoleAction(
                                        'Get list',
                                        Icons.refresh,
                                        Colors.teal,
                                        () => terminalRef.update({
                                          'getMerchants': true,
                                        }),
                                      ),
                                      const SizedBox(width: 6),
                                      _consoleAction(
                                        'Check',
                                        Icons.search,
                                        Colors.blueGrey,
                                        () => terminalRef.update({
                                          'transId': controller.transId.text,
                                          'transactionStatus': true,
                                        }),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                // flex: 2,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Obx(() {
                        final currentTerminal = serverController.terminals
                            .firstWhere(
                              (element) =>
                                  element.id == serverController.emulator.value,
                            );
                        return _consoleDataPanel(
                          'Device Info',
                          Icons.smartphone,
                          Colors.purple,
                          currentTerminal.deviceInfo?.toString() ??
                              'No device info',
                        );
                      }),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Obx(() {
                        final currentTerminal = serverController.terminals
                            .firstWhere(
                              (element) =>
                                  element.id == serverController.emulator.value,
                            );
                        return _consoleDataPanel(
                          'Merchant List (${currentTerminal.merchantList?.length ?? 0})',
                          Icons.store,
                          Colors.teal,
                          currentTerminal.merchantList?.isNotEmpty == true
                              ? currentTerminal.merchantList!
                                    .map((merchant) => merchant.toString())
                                    .join('\n')
                              : 'No merchant list received. Use Get list under Transactions.',
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _consolePanel(String title, IconData icon, Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7F9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFDCE2E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: const Color(0xFF28616B)),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _consoleInput(
    String label,
    TextEditingController textController, {
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: textController,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 12),
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(7)),
      ),
    );
  }

  Widget _terminalConfigField({
    required String label,
    String? value,
    TextEditingController? controller,
    String? firestoreField,
    ValueChanged<String>? onChanged,
    required VoidCallback onPush,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Expanded(
            child: controller == null
                ? TextFormField(
                    key: ValueKey('$firestoreField-$value'),
                    initialValue: value,
                    style: const TextStyle(fontSize: 12),
                    decoration: InputDecoration(
                      labelText: label,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    onChanged: onChanged,
                  )
                : _consoleInput(label, controller),
          ),
          const SizedBox(width: 5),
          IconButton.filledTonal(
            tooltip: 'Push $label',
            visualDensity: VisualDensity.compact,
            onPressed: onPush,
            icon: const Icon(Icons.cloud_upload_outlined, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _consoleDataPanel(
    String title,
    IconData icon,
    Color accent,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF202A30),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent.withOpacity(0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: accent),
              const SizedBox(width: 5),
              Text(
                title,
                style: TextStyle(
                  color: accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Divider(height: 10, color: Color(0xFF46535B)),
          Expanded(
            child: SingleChildScrollView(child: _buildFormattedData(value)),
          ),
        ],
      ),
    );
  }

  Widget _consoleAction(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 15),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      ),
    );
  }

  Widget _consoleIconButton(
    String tooltip,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
      icon: Icon(icon, size: 18, color: color),
    );
  }

  Widget _buildMainContent(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    final selectedTerminal = serverController.terminals.firstWhere(
      (element) => element.id == serverController.emulator.value,
    );
    if (viewport.width >= 700 && viewport.height >= 480) {
      return _buildConsoleLayout(context);
    }

    final windowHeight = MediaQuery.sizeOf(context).height;
    final dataPanelHeight = (windowHeight * 0.2).clamp(120.0, 190.0);

    return Theme(
      data: Theme.of(context).copyWith(
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: const BorderSide(color: Color(0xFFD8E0E8)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: const BorderSide(color: Color(0xFFD8E0E8)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: const BorderSide(color: Color(0xFF167D8D), width: 1.5),
          ),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 700 && constraints.maxHeight >= 480) {
            return _buildConsoleLayout(context);
          }
          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: constraints.maxWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Compact Control Buttons
                  Obx(
                    () => Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _buildCompactButton(
                          serverController.userAccount.value.role == 'Provider'
                              ? 'Back to Providers'
                              : 'Dashboard',
                          Colors.blue,
                          () => launchpadPageController.page.value =
                              serverController.userAccount.value.role ==
                                  'Provider'
                              ? 'List'
                              : 'Terminals',
                        ),
                        _buildCompactButton(
                          serverController.terminals
                                  .where(
                                    (element) =>
                                        element.id ==
                                        serverController.emulator.value,
                                  )
                                  .first
                                  .activate!
                              ? 'Deactivate'
                              : 'Activate',
                          serverController.terminals
                                  .where(
                                    (element) =>
                                        element.id ==
                                        serverController.emulator.value,
                                  )
                                  .first
                                  .activate!
                              ? Colors.green
                              : Colors.orange,
                          () {
                            firebaseFirestore
                                .collection('Terminals')
                                .doc(
                                  serverController.terminals
                                      .where(
                                        (element) =>
                                            element.id ==
                                            serverController.emulator.value,
                                      )
                                      .first
                                      .id!,
                                )
                                .update({
                                  'activate': !serverController.terminals
                                      .where(
                                        (element) =>
                                            element.id ==
                                            serverController.emulator.value,
                                      )
                                      .first
                                      .activate!,
                                });
                          },
                        ),
                        _buildCompactButton(
                          serverController.terminals
                                  .where(
                                    (element) =>
                                        element.id ==
                                        serverController.emulator.value,
                                  )
                                  .first
                                  .showMenu!
                              ? 'Hide Menu'
                              : 'Show Menu',
                          serverController.terminals
                                  .where(
                                    (element) =>
                                        element.id ==
                                        serverController.emulator.value,
                                  )
                                  .first
                                  .showMenu!
                              ? Colors.green
                              : Colors.orange,
                          () {
                            firebaseFirestore
                                .collection('Terminals')
                                .doc(
                                  serverController.terminals
                                      .where(
                                        (element) =>
                                            element.id ==
                                            serverController.emulator.value,
                                      )
                                      .first
                                      .id!,
                                )
                                .update({
                                  'showMenu': !serverController.terminals
                                      .where(
                                        (element) =>
                                            element.id ==
                                            serverController.emulator.value,
                                      )
                                      .first
                                      .showMenu!,
                                });
                          },
                        ),
                        _buildCompactButton(
                          serverController.terminals
                                  .where(
                                    (element) =>
                                        element.id ==
                                        serverController.emulator.value,
                                  )
                                  .first
                                  .backgroundService!
                              ? 'Disable BG Service'
                              : 'Enable BG Service',
                          serverController.terminals
                                  .where(
                                    (element) =>
                                        element.id ==
                                        serverController.emulator.value,
                                  )
                                  .first
                                  .backgroundService!
                              ? Colors.green
                              : Colors.orange,
                          () {
                            firebaseFirestore
                                .collection('Terminals')
                                .doc(
                                  serverController.terminals
                                      .where(
                                        (element) =>
                                            element.id ==
                                            serverController.emulator.value,
                                      )
                                      .first
                                      .id!,
                                )
                                .update({
                                  'backgroundService': !serverController
                                      .terminals
                                      .where(
                                        (element) =>
                                            element.id ==
                                            serverController.emulator.value,
                                      )
                                      .first
                                      .backgroundService!,
                                });
                          },
                        ),
                        _buildCompactButton(
                          serverController.terminals
                                  .where(
                                    (element) =>
                                        element.id ==
                                        serverController.emulator.value,
                                  )
                                  .first
                                  .manual!
                              ? 'Disable Manual'
                              : 'Enable Manual',
                          serverController.terminals
                                  .where(
                                    (element) =>
                                        element.id ==
                                        serverController.emulator.value,
                                  )
                                  .first
                                  .manual!
                              ? Colors.green
                              : Colors.orange,
                          () {
                            firebaseFirestore
                                .collection('Terminals')
                                .doc(
                                  serverController.terminals
                                      .where(
                                        (element) =>
                                            element.id ==
                                            serverController.emulator.value,
                                      )
                                      .first
                                      .id!,
                                )
                                .update({
                                  'manual': !serverController.terminals
                                      .where(
                                        (element) =>
                                            element.id ==
                                            serverController.emulator.value,
                                      )
                                      .first
                                      .manual!,
                                });
                          },
                        ),

                        _buildCompactButton(
                          serverController.terminals
                                  .where(
                                    (element) =>
                                        element.id ==
                                        serverController.emulator.value,
                                  )
                                  .first
                                  .plainReceipt!
                              ? 'Plain Receipt'
                              : 'HTML Receipt',
                          serverController.terminals
                                      .where(
                                        (element) =>
                                            element.id ==
                                            serverController.emulator.value,
                                      )
                                      .first
                                      .plainReceipt !=
                                  null
                              ? Colors.blue
                              : Colors.grey,
                          () {
                            firebaseFirestore
                                .collection('Terminals')
                                .doc(
                                  serverController.terminals
                                      .where(
                                        (element) =>
                                            element.id ==
                                            serverController.emulator.value,
                                      )
                                      .first
                                      .id!,
                                )
                                .update({
                                  'plainReceipt': !serverController.terminals
                                      .where(
                                        (element) =>
                                            element.id ==
                                            serverController.emulator.value,
                                      )
                                      .first
                                      .plainReceipt!,
                                });
                          },
                        ),

                        _buildCompactButton('Delete', Colors.red, () {
                          Get.defaultDialog(
                            title: 'Delete Terminal',
                            middleText:
                                'Are you sure you want to delete this terminal?\n\nNote: This will delete the record but not its history. If you are repurposing a terminal, please contact support.',
                            textConfirm: 'Delete',
                            textCancel: 'Cancel',
                            confirmTextColor: Colors.white,
                            buttonColor: Colors.red,
                            cancelTextColor: Colors.black,
                            onConfirm: () {
                              firebaseFirestore
                                  .collection('Terminals')
                                  .doc(
                                    serverController.terminals
                                        .where(
                                          (element) =>
                                              element.id ==
                                              serverController.emulator.value,
                                        )
                                        .first
                                        .id!,
                                  )
                                  .update({'activate': false, 'deleted': true});
                              launchpadPageController.page.value =
                                  serverController.userAccount.value.role ==
                                      'Provider'
                                  ? 'List'
                                  : 'Terminals';
                              Get.back(); // Close the dialog
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                  SizedBox(height: 6),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isCompact = constraints.maxWidth < 760;
                      return Flex(
                        direction: isCompact ? Axis.vertical : Axis.horizontal,
                        mainAxisSize: isCompact
                            ? MainAxisSize.min
                            : MainAxisSize.max,
                        children: [
                          Flexible(
                            fit: isCompact ? FlexFit.loose : FlexFit.tight,
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      SelectableText(
                                        'Device Name',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      _buildCompactButton(
                                        'Push',
                                        Colors.blue,
                                        () {
                                          firebaseFirestore
                                              .collection('Terminals')
                                              .doc(
                                                serverController.terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .id!,
                                              )
                                              .update({
                                                'deviceName': serverController
                                                    .terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .deviceName,
                                              });
                                        },
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 6),
                                  TextFormField(
                                    initialValue: serverController.terminals
                                        .where(
                                          (element) =>
                                              element.id ==
                                              serverController.emulator.value,
                                        )
                                        .first
                                        .deviceName!,
                                    decoration: InputDecoration(
                                      hintText: 'Terminal Name',
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 8,
                                      ),
                                    ),
                                    onChanged: (value) {
                                      serverController.terminals
                                              .where(
                                                (element) =>
                                                    element.id ==
                                                    serverController
                                                        .emulator
                                                        .value,
                                              )
                                              .first
                                              .deviceName =
                                          value;
                                    },
                                  ),

                                  // SizedBox(height: 10),
                                  Row(
                                    children: [
                                      SelectableText(
                                        'Logo URL',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      _buildCompactButton(
                                        'Push',
                                        Colors.blue,
                                        () {
                                          firebaseFirestore
                                              .collection('Terminals')
                                              .doc(
                                                serverController.terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .id!,
                                              )
                                              .update({
                                                'providerLogo': serverController
                                                    .terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .providerLogo,
                                              });
                                        },
                                      ),
                                    ],
                                  ),
                                  TextFormField(
                                    initialValue: serverController.terminals
                                        .where(
                                          (element) =>
                                              element.id ==
                                              serverController.emulator.value,
                                        )
                                        .first
                                        .providerLogo!,
                                    decoration: InputDecoration(
                                      hintText: 'Logo URL',
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 8,
                                      ),
                                    ),
                                    onChanged: (value) {
                                      serverController.terminals
                                              .where(
                                                (element) =>
                                                    element.id ==
                                                    serverController
                                                        .emulator
                                                        .value,
                                              )
                                              .first
                                              .providerLogo =
                                          value;
                                    },
                                  ),

                                  // Row(
                                  //   children: [
                                  //     SelectableText(
                                  //       'Cover URL',
                                  //       style: TextStyle(
                                  //         fontSize: 14,
                                  //         fontWeight: FontWeight.w600,
                                  //       ),
                                  //     ),
                                  //     SizedBox(width: 8),
                                  //     _buildCompactButton('Push', Colors.blue, () {
                                  //       firebaseFirestore
                                  //           .collection('Terminals')
                                  //           .doc(
                                  //             serverController.terminals
                                  //                 .where(
                                  //                   (element) =>
                                  //                       element.id ==
                                  //                       serverController.emulator.value,
                                  //                 )
                                  //                 .first
                                  //                 .id!,
                                  //           )
                                  //           .update({
                                  //             'coverImage': serverController.terminals
                                  //                 .where(
                                  //                   (element) =>
                                  //                       element.id ==
                                  //                       serverController.emulator.value,
                                  //                 )
                                  //                 .first
                                  //                 .coverImage,
                                  //           });
                                  //     }),
                                  //   ],
                                  // ),
                                  // TextFormField(
                                  //   initialValue: serverController.terminals
                                  //       .where(
                                  //         (element) =>
                                  //             element.id == serverController.emulator.value,
                                  //       )
                                  //       .first
                                  //       .coverImage!,
                                  //   decoration: InputDecoration(
                                  //     hintText: 'Cover URL',
                                  //     isDense: true,
                                  //     contentPadding: EdgeInsets.symmetric(
                                  //       horizontal: 8,
                                  //       vertical: 8,
                                  //     ),
                                  //   ),
                                  //   onChanged: (value) {
                                  //     serverController.terminals
                                  //             .where(
                                  //               (element) =>
                                  //                   element.id ==
                                  //                   serverController.emulator.value,
                                  //             )
                                  //             .first
                                  //             .coverImage =
                                  //         value;
                                  //   },
                                  // ),

                                  // SizedBox(height: 10),
                                  Row(
                                    children: [
                                      SelectableText(
                                        'Web APP URL',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      _buildCompactButton(
                                        'Push',
                                        Colors.blue,
                                        () {
                                          firebaseFirestore
                                              .collection('Terminals')
                                              .doc(
                                                serverController.terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .id!,
                                              )
                                              .update({
                                                'providerWebAPP':
                                                    serverController.terminals
                                                        .where(
                                                          (element) =>
                                                              element.id ==
                                                              serverController
                                                                  .emulator
                                                                  .value,
                                                        )
                                                        .first
                                                        .providerWebAPP,
                                              });

                                          // serverController.terminals.refresh();
                                        },
                                      ),
                                    ],
                                  ),
                                  TextFormField(
                                    initialValue: serverController.terminals
                                        .where(
                                          (element) =>
                                              element.id ==
                                              serverController.emulator.value,
                                        )
                                        .first
                                        .providerWebAPP!,
                                    decoration: InputDecoration(
                                      hintText: 'Web APP URL',
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 8,
                                      ),
                                    ),
                                    onChanged: (value) {
                                      serverController.terminals
                                              .where(
                                                (element) =>
                                                    element.id ==
                                                    serverController
                                                        .emulator
                                                        .value,
                                              )
                                              .first
                                              .providerWebAPP =
                                          value;
                                    },
                                  ),
                                  SizedBox(height: 10),
                                  Row(
                                    children: [
                                      SelectableText(
                                        'SOFTPOS UID',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      _buildCompactButton(
                                        'Push',
                                        Colors.blue,
                                        () {
                                          firebaseFirestore
                                              .collection('Terminals')
                                              .doc(
                                                serverController.terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .id!,
                                              )
                                              .update({
                                                'ssUserId':
                                                    controller.softposUID.text,
                                              });
                                        },
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 6),
                                  TextFormField(
                                    controller: controller.softposUID,
                                    decoration: InputDecoration(
                                      hintText: 'SS User ID',
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 8,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Row(
                                    children: [
                                      SelectableText(
                                        'SOFTPOS SID',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      _buildCompactButton(
                                        'Push',
                                        Colors.blue,
                                        () {
                                          firebaseFirestore
                                              .collection('Terminals')
                                              .doc(
                                                serverController.terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .id!,
                                              )
                                              .update({
                                                'ssDeveloperId':
                                                    controller.softposSID.text,
                                              });
                                        },
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 6),
                                  TextFormField(
                                    controller: controller.softposSID,
                                    decoration: InputDecoration(
                                      hintText: 'SOFTPOS SID',
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 8,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            width: isCompact ? 0 : 12,
                            height: isCompact ? 12 : 0,
                          ),
                          Flexible(
                            fit: isCompact ? FlexFit.loose : FlexFit.tight,
                            flex: 2,
                            child: Container(
                              height: dataPanelHeight,
                              width: double.infinity,
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[900],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.blue[700]!,
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.terminal,
                                        size: 16,
                                        color: Colors.blue[300],
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        'Terminal Data',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.blue[300],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Divider(color: Colors.blue[700], height: 16),
                                  Expanded(
                                    child: Obx(
                                      () => ListView(
                                        children: [
                                          _buildFormattedData(
                                            serverController.terminals
                                                .where(
                                                  (element) =>
                                                      element.id ==
                                                      serverController
                                                          .emulator
                                                          .value,
                                                )
                                                .first
                                                .data!['data']
                                                .toString(),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: 6),

                  // Status Row
                  // Container(
                  //   width: double.infinity,
                  //   padding: EdgeInsets.all(10),
                  //   decoration: BoxDecoration(
                  //     color: Colors.grey[200],
                  //     borderRadius: BorderRadius.circular(8),
                  //   ),
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       Row(
                  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //         children: [
                  //           Row(
                  //             children: [
                  //               Icon(
                  //                 Icons.info_outline,
                  //                 size: 16,
                  //                 color: Colors.blue[700],
                  //               ),
                  //               SizedBox(width: 6),
                  //               Text(
                  //                 'Status',
                  //                 style: TextStyle(
                  //                   fontSize: 13,
                  //                   fontWeight: FontWeight.w600,
                  //                   color: Colors.grey[800],
                  //                 ),
                  //               ),
                  //             ],
                  //           ),
                  //           _buildCompactButton('Clear', Colors.blue, () {
                  //             firebaseFirestore
                  //                 .collection('Terminals')
                  //                 .doc(
                  //                   serverController.terminals
                  //                       .where(
                  //                         (element) =>
                  //                             element.id ==
                  //                             serverController.emulator.value,
                  //                       )
                  //                       .first
                  //                       .id!,
                  //                 )
                  //                 .update({'data': '', 'merchantList': []});

                  //             serverController.terminals.refresh();
                  //           }),
                  //         ],
                  //       ),
                  //       SizedBox(height: 6),
                  //       Obx(
                  //         () => AutoSizeText(
                  //           '${serverController.terminals.where((element) => element.id == serverController.emulator.value).first.status}',
                  //           style: TextStyle(
                  //             fontSize: 13,
                  //             color: Colors.grey[700],
                  //           ),
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  // SizedBox(height: 10),

                  // Device Info Section
                  Container(
                    height: dataPanelHeight,
                    width: double.infinity,
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.purple[700]!, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.smartphone,
                              size: 16,
                              color: Colors.purple[300],
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Device Info',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.purple[300],
                              ),
                            ),
                          ],
                        ),
                        Divider(color: Colors.purple[700], height: 16),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Obx(
                              () => _buildFormattedData(
                                '${serverController.terminals.where((element) => element.id == serverController.emulator.value).first.deviceInfo}',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),

                  // Transaction controls - moved up
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isCompact = constraints.maxWidth < 980;
                      return Flex(
                        direction: isCompact ? Axis.vertical : Axis.horizontal,
                        mainAxisSize: isCompact
                            ? MainAxisSize.min
                            : MainAxisSize.max,
                        children: [
                          Flexible(
                            fit: isCompact ? FlexFit.loose : FlexFit.tight,
                            flex: 2,
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SelectableText(
                                    'Transaction Amount',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  TextFormField(
                                    controller: controller.amount,
                                    decoration: InputDecoration(
                                      hintText: 'Enter Amount (in cents)',
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 8,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  SelectableText(
                                    'Merchant Lane',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  TextFormField(
                                    controller: controller.merchantLane,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      hintText: 'Enter Merchant Lane',
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 8,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  SelectableText(
                                    'Transaction ID',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  TextFormField(
                                    controller: controller.transId,
                                    decoration: InputDecoration(
                                      hintText: 'Enter Transaction ID',
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 8,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      _buildCompactButton(
                                        'Payment',
                                        Colors.blue,
                                        () {
                                          firebaseFirestore
                                              .collection('Terminals')
                                              .doc(
                                                serverController.terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .id!,
                                              )
                                              .update({
                                                'merchant': controller
                                                    .merchantLane
                                                    .text,
                                                'amount':
                                                    controller.amount.text,
                                                'transId':
                                                    controller.transId.text,
                                                'surcharge':
                                                    controller.surcharge.text,
                                                'payment': true,
                                              });
                                        },
                                      ),
                                      _buildCompactButton(
                                        'MOTO',
                                        Colors.indigo,
                                        _showMotoDialog,
                                      ),
                                      _buildCompactButton(
                                        'Refund',
                                        Colors.blue,
                                        () {
                                          firebaseFirestore
                                              .collection('Terminals')
                                              .doc(
                                                serverController.terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .id!,
                                              )
                                              .update({
                                                'merchant': controller
                                                    .merchantLane
                                                    .text,
                                                'amount':
                                                    controller.amount.text,
                                                'transId':
                                                    controller.transId.text,
                                                'refund': true,
                                              });
                                        },
                                      ),
                                      if (selectedTerminal.paymentAPP
                                              ?.toUpperCase()
                                              .contains('PJS') ==
                                          true)
                                        _buildCompactButton(
                                          'Cash Out',
                                          Colors.teal,
                                          () {
                                            firebaseFirestore
                                                .collection('Terminals')
                                                .doc(selectedTerminal.id!)
                                                .update({
                                                  'merchant': controller
                                                      .merchantLane
                                                      .text,
                                                  'amount':
                                                      controller.amount.text,
                                                  'transId':
                                                      controller.transId.text,
                                                  'audio': controller
                                                      .checkboxAudio
                                                      .value,
                                                  'paymentMedia': 'PJS',
                                                  'cashOut': true,
                                                });
                                          },
                                        ),
                                      _buildCompactButton(
                                        'Accept Sig',
                                        Colors.blue,
                                        () {
                                          firebaseFirestore
                                              .collection('Terminals')
                                              .doc(
                                                serverController.terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .id!,
                                              )
                                              .update({
                                                'acceptSignature': true,
                                              });
                                        },
                                      ),
                                      _buildCompactButton(
                                        'Cancel',
                                        Colors.red,
                                        () {
                                          firebaseFirestore
                                              .collection('Terminals')
                                              .doc(
                                                serverController.terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .id!,
                                              )
                                              .update({'cancel': true});
                                        },
                                      ),
                                      _buildCompactButton(
                                        'Audio ${controller.checkboxAudio.value ? 'âœ“' : ''}',
                                        Colors.blue,
                                        () {
                                          controller.checkboxAudio.value =
                                              !controller.checkboxAudio.value;
                                        },
                                      ),
                                      _buildCompactButton(
                                        'Preauth',
                                        Colors.orange,
                                        () {
                                          firebaseFirestore
                                              .collection('Terminals')
                                              .doc(
                                                serverController.terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .id!,
                                              )
                                              .update({'preauth': true});
                                        },
                                      ),
                                      _buildCompactButton(
                                        'Preauth Capture',
                                        Colors.orange,
                                        () {
                                          firebaseFirestore
                                              .collection('Terminals')
                                              .doc(
                                                serverController.terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .id!,
                                              )
                                              .update({'preauthCapture': true});
                                        },
                                      ),
                                      _buildCompactButton(
                                        'Preauth Complete',
                                        Colors.orange,
                                        () {
                                          firebaseFirestore
                                              .collection('Terminals')
                                              .doc(
                                                serverController.terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .id!,
                                              )
                                              .update({
                                                'preauthComplete': true,
                                              });
                                        },
                                      ),
                                      _buildCompactButton(
                                        'Preauth Partial',
                                        Colors.orange,
                                        () {
                                          firebaseFirestore
                                              .collection('Terminals')
                                              .doc(
                                                serverController.terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .id!,
                                              )
                                              .update({'preauthPartial': true});
                                        },
                                      ),
                                      _buildCompactButton(
                                        'Preauth Search',
                                        Colors.orange,
                                        () {
                                          firebaseFirestore
                                              .collection('Terminals')
                                              .doc(
                                                serverController.terminals
                                                    .where(
                                                      (element) =>
                                                          element.id ==
                                                          serverController
                                                              .emulator
                                                              .value,
                                                    )
                                                    .first
                                                    .id!,
                                              )
                                              .update({'preauthSearch': true});
                                        },
                                      ),
                                      _buildCompactButton(
                                        'Get List',
                                        Colors.green,
                                        () => firebaseFirestore
                                            .collection('Terminals')
                                            .doc(
                                              serverController.emulator.value,
                                            )
                                            .update({'getMerchants': true}),
                                      ),
                                      SizedBox(
                                        width: 120,
                                        child: TextFormField(
                                          controller: controller.stan,
                                          decoration: InputDecoration(
                                            hintText: 'STAN',
                                            isDense: true,
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 8,
                                                ),
                                          ),
                                        ),
                                      ),
                                      _buildCompactButton(
                                        'Check',
                                        Colors.blueGrey,
                                        () => firebaseFirestore
                                            .collection('Terminals')
                                            .doc(
                                              serverController.emulator.value,
                                            )
                                            .update({
                                              'transId':
                                                  controller.transId.text,
                                              'transactionStatus': true,
                                            }),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          // RKI Controls - Admin/Owner only
                          if (serverController.userAccount.value.role ==
                                  'admin' ||
                              serverController.userAccount.value.role ==
                                  'Owner')
                            Flexible(
                              fit: isCompact ? FlexFit.loose : FlexFit.tight,
                              flex: 2,
                              child: Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SelectableText(
                                      'RKI ID',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    TextFormField(
                                      controller: controller.rkiId,
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        hintText: 'Enter RKI ID',
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 8,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    SelectableText(
                                      'RKI Pass',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    TextFormField(
                                      controller: controller.rkiPass,
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        hintText: 'Enter RKI Pass',
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 8,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    SelectableText(
                                      'Merchant Lane',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    TextFormField(
                                      controller: controller.merchantLane,
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        hintText: 'Enter Merchant Lane',
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 8,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        _buildCompactButton(
                                          'RKI',
                                          Colors.blue,
                                          () {
                                            print(controller.merchantLane.text);

                                            firebaseFirestore
                                                .collection('Terminals')
                                                .doc(
                                                  serverController.terminals
                                                      .where(
                                                        (element) =>
                                                            element.id ==
                                                            serverController
                                                                .emulator
                                                                .value,
                                                      )
                                                      .first
                                                      .id!,
                                                )
                                                .update({
                                                  'merchant': controller
                                                      .merchantLane
                                                      .text,
                                                  'id': controller.rkiId.text,
                                                  'pass':
                                                      controller.rkiPass.text,
                                                  'rki': true,
                                                });
                                          },
                                        ),
                                        _buildCompactButton(
                                          'Login',
                                          Colors.blue,
                                          () {
                                            firebaseFirestore
                                                .collection('Terminals')
                                                .doc(
                                                  serverController.terminals
                                                      .where(
                                                        (element) =>
                                                            element.id ==
                                                            serverController
                                                                .emulator
                                                                .value,
                                                      )
                                                      .first
                                                      .id!,
                                                )
                                                .update({
                                                  'merchant': controller
                                                      .merchantLane
                                                      .text,
                                                  'login': true,
                                                });
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (serverController.userAccount.value.role ==
                                  'admin' ||
                              serverController.userAccount.value.role ==
                                  'Owner')
                            SizedBox(
                              width: isCompact ? 0 : 12,
                              height: isCompact ? 12 : 0,
                            ),
                          SizedBox(
                            height: 34,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.store,
                                  size: 16,
                                  color: Colors.green[700],
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Merchant List',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Obx(
                                    () => Text(
                                      serverController.terminals
                                              .where(
                                                (terminal) =>
                                                    terminal.id ==
                                                    serverController
                                                        .emulator
                                                        .value,
                                              )
                                              .first
                                              .merchantList
                                              ?.join(', ') ??
                                          'Not loaded',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: 6),
                  // SizedBox(height: 10),
                  // Container(
                  //   width: double.infinity,
                  //   padding: EdgeInsets.all(10),
                  //   decoration: BoxDecoration(
                  //     color: Colors.grey[200],
                  //     borderRadius: BorderRadius.circular(8),
                  //   ),
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       SelectableText(
                  //         'Start PJS APP (Warning: Closes Heartbeat)',
                  //         style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  //       ),
                  //       SizedBox(height: 8),
                  //       _buildCompactButton('Start PAX', Colors.blue, () {
                  //         firebaseFirestore
                  //             .collection('Terminals')
                  //             .doc(
                  //               serverController.terminals
                  //                   .where(
                  //                     (element) =>
                  //                         element.id == serverController.emulator.value,
                  //                   )
                  //                   .first
                  //                   .id!,
                  //             )
                  //             .update({'startPAX': true});
                  //       }),
                  //     ],
                  //   ),
                  // ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTransactionsList() {
    final currentTerminalId = serverController.terminals
        .where((element) => element.id == serverController.emulator.value)
        .first
        .id!;

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long, size: 20, color: Colors.teal[700]),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Receipt Search',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ),
              Obx(
                () => Text(
                  '${controller.receiptPageIndex.value + 1}',
                  style: TextStyle(
                    fontFeatures: [FontFeature.tabularFigures()],
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          TextField(
            controller: controller.receiptSearch,
            onChanged: (value) {
              controller.receiptSearchQuery.value = value;
              controller.receiptPageIndex.value = 0;
              if (controller.receiptPageController.hasClients) {
                controller.receiptPageController.jumpToPage(0);
              }
            },
            decoration: InputDecoration(
              hintText: 'Search amount, card, type, or receipt ID',
              prefixIcon: Icon(Icons.search, size: 18),
              suffixIcon: Obx(
                () => controller.receiptSearchQuery.value.isEmpty
                    ? SizedBox.shrink()
                    : IconButton(
                        tooltip: 'Clear receipt search',
                        icon: Icon(Icons.close, size: 18),
                        onPressed: () {
                          controller.receiptSearch.clear();
                          controller.receiptSearchQuery.value = '';
                          controller.receiptPageIndex.value = 0;
                          if (controller.receiptPageController.hasClients) {
                            controller.receiptPageController.jumpToPage(0);
                          }
                        },
                      ),
              ),
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
            ),
          ),
          SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firebaseFirestore
                  .collection('Terminals')
                  .doc(currentTerminalId)
                  .collection('Transactions')
                  .orderBy('dateTime', descending: true)
                  .limit(50)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.blue,
                          ),
                        ),
                        SizedBox(height: 8),
                        SelectableText(
                          'Loading transactions...',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, color: Colors.blue, size: 24),
                        SizedBox(height: 8),
                        SelectableText(
                          'Error loading transactions',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_outlined,
                          color: Colors.grey[400],
                          size: 48,
                        ),
                        SizedBox(height: 16),
                        SelectableText(
                          'No transactions yet',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 4),
                        SelectableText(
                          'Process a payment to see\ntransaction history here',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final transactions = snapshot.data!.docs
                    .map(TransactionModel.fromFirestore)
                    .toList();

                return Obx(
                  () {
                    final query = controller.receiptSearchQuery.value
                        .trim()
                        .toLowerCase();
                    final filteredTransactions = transactions.where((
                      transaction,
                    ) {
                      if (query.isEmpty) return true;
                      final searchableText = [
                        transaction.id,
                        transaction.formattedAmount,
                        transaction.maskedCardNumber,
                        transaction.cardType,
                        transaction.status,
                        transaction.statusText,
                        transaction.txnType,
                        transaction.transactionType,
                        transaction.lszApprovalCode,
                        transaction.lszSTAN,
                        transaction.dateTime?.toString(),
                      ].whereType<String>().join(' ').toLowerCase();
                      return searchableText.contains(query);
                    }).toList();

                    if (filteredTransactions.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              color: Colors.grey[400],
                              size: 36,
                            ),
                            SizedBox(height: 8),
                            Text(
                              query.isEmpty
                                  ? 'No receipts yet'
                                  : 'No matching receipts',
                              style: TextStyle(
                                color: Colors.grey[700],
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Column(
                      children: [
                        Expanded(
                          child: PageView.builder(
                            controller: controller.receiptPageController,
                            itemCount: filteredTransactions.length,
                            onPageChanged: (index) =>
                                controller.receiptPageIndex.value = index,
                            itemBuilder: (context, index) {
                              return AnimatedBuilder(
                                animation: controller.receiptPageController,
                                builder: (context, child) {
                                  final page =
                                      controller
                                          .receiptPageController
                                          .hasClients
                                      ? controller.receiptPageController.page ??
                                            index.toDouble()
                                      : index.toDouble();
                                  final distance = (page - index)
                                      .abs()
                                      .clamp(0.0, 1.0)
                                      .toDouble();
                                  return Transform.translate(
                                    offset: Offset(10 * distance, 0),
                                    child: Opacity(
                                      opacity: 1 - (distance * 0.22),
                                      child: Transform.scale(
                                        scale: 1 - (distance * 0.045),
                                        child: child,
                                      ),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 4,
                                  ),
                                  child: _buildTransactionCard(
                                    filteredTransactions[index],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              tooltip: 'Previous receipt',
                              visualDensity: VisualDensity.compact,
                              onPressed: controller.receiptPageIndex.value > 0
                                  ? () => controller.receiptPageController
                                        .previousPage(
                                          duration: Duration(milliseconds: 260),
                                          curve: Curves.easeOutCubic,
                                        )
                                  : null,
                              icon: Icon(Icons.arrow_back_ios_new, size: 16),
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    '${controller.receiptPageIndex.value + 1} / ${filteredTransactions.length}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      minHeight: 3,
                                      value:
                                          (controller.receiptPageIndex.value +
                                              1) /
                                          filteredTransactions.length,
                                      color: Colors.teal[600],
                                      backgroundColor: Colors.grey[300],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Next receipt',
                              visualDensity: VisualDensity.compact,
                              onPressed:
                                  controller.receiptPageIndex.value <
                                      filteredTransactions.length - 1
                                  ? () => controller.receiptPageController
                                        .nextPage(
                                          duration: Duration(milliseconds: 260),
                                          curve: Curves.easeOutCubic,
                                        )
                                  : null,
                              icon: Icon(Icons.arrow_forward_ios, size: 16),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                  // );
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(TransactionModel transaction) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row with amount and status
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          SelectableText(
            transaction.formattedAmount,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),

          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getStatusColor(transaction.statusColor),
              borderRadius: BorderRadius.circular(12),
            ),
            child: SelectableText(
              _getStatusText(transaction.status),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          //   ],
          // ),
          SizedBox(height: 8),

          // Transaction details
          if (transaction.txnType != null && transaction.txnType != 'Unknown')
            _buildDetailRow('Transaction Type', transaction.txnType!),

          if (transaction.lszApprovalCode != null &&
              transaction.lszApprovalCode != 'Unknown')
            _buildDetailRow('PreAuth Code', transaction.lszApprovalCode!),

          if (transaction.lszSTAN != null && transaction.lszSTAN != 'Unknown')
            _buildDetailRow('PreAuth STAN', transaction.lszSTAN!),

          if (transaction.authorizationExpiryDate != null &&
              transaction.authorizationExpiryDate != 'Unknown')
            _buildDetailRow(
              'PreAuth Expiry Date',
              transaction.authorizationExpiryDate!,
            ),

          if (transaction.cardType != null && transaction.cardType != 'Unknown')
            if (transaction.maskedCardNumber != 'Unknown')
              _buildDetailRow('Card', transaction.maskedCardNumber),

          if (transaction.transactionType != null &&
              transaction.transactionType != 'Unknown')
            _buildDetailRow('Type', transaction.transactionType!),

          // Date/Time
          if (transaction.dateTime != null)
            _buildDetailRow(
              'Time',
              DateFormat('MMM dd, HH:mm').format(transaction.dateTime!),
            ),

          // Transaction ID
          if (transaction.id != null) _buildDetailRow('ID', transaction.id!),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SelectableText(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
          Flexible(
            child: SelectableText(
              value,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.grey[800],
              ),
              textAlign: TextAlign.right,
              // overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String statusColor) {
    switch (statusColor) {
      case 'success':
        return Colors.green;
      case 'error':
        return Colors.blue;
      case 'warning':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String? status) {
    if (status == '1' ||
        status?.toLowerCase() == 'approved' ||
        status?.toLowerCase() == 'success') {
      return 'APPROVED';
    } else if (status == '0' || status?.toLowerCase() == 'declined') {
      return 'DECLINED';
    } else {
      return 'PENDING';
    }
  }

  void _showMotoDialog() {
    final formKey = GlobalKey<FormState>();
    final cardController = TextEditingController();
    final expiryController = TextEditingController();
    final cvvController = TextEditingController();

    showDialog<void>(
      context: Get.context!,
      builder: (dialogContext) => AlertDialog(
        title: const Text('MOTO Payment'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: cardController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Card number',
                    prefixIcon: Icon(Icons.credit_card),
                  ),
                  validator: (value) {
                    final digits = (value ?? '').replaceAll(RegExp(r'\s'), '');
                    if (!RegExp(r'^\d{12,19}$').hasMatch(digits)) {
                      return 'Enter a valid card number';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: expiryController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Expiry (MMYY)',
                    prefixIcon: Icon(Icons.calendar_month),
                  ),
                  validator: (value) {
                    if (!RegExp(
                      r'^(0[1-9]|1[0-2])\d{2}$',
                    ).hasMatch(value ?? '')) {
                      return 'Enter expiry as MMYY';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: cvvController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'CVV',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  validator: (value) {
                    if (!RegExp(r'^\d{3,4}$').hasMatch(value ?? '')) {
                      return 'Enter a valid CVV';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (!(formKey.currentState?.validate() ?? false)) return;

              final amount = int.tryParse(controller.amount.text.trim());
              final terminalId = serverController.emulator.value;
              if (amount == null ||
                  amount <= 0 ||
                  controller.transId.text.trim().isEmpty ||
                  terminalId.isEmpty) {
                Get.snackbar(
                  'Missing transaction details',
                  'Enter a valid amount and transaction ID, then select a terminal.',
                );
                return;
              }

              try {
                await firebaseFirestore
                    .collection('Terminals')
                    .doc(terminalId)
                    .update({
                      'merchant': controller.merchantLane.text.trim(),
                      'amount': amount.toString(),
                      'transId': controller.transId.text.trim(),
                      'surcharge': controller.surcharge.text.trim(),
                      'card': cardController.text.replaceAll(RegExp(r'\s'), ''),
                      'expiry': expiryController.text.trim(),
                      'cvv': cvvController.text.trim(),
                      'payment': false,
                      'moto': true,
                    });
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              } catch (error) {
                Get.snackbar('MOTO request failed', error.toString());
              }
            },
            child: const Text('Start MOTO'),
          ),
        ],
      ),
    ).whenComplete(() {
      cardController.dispose();
      expiryController.dispose();
      cvvController.dispose();
    });
  }

  Widget _buildCompactButton(
    String label,
    Color color,
    VoidCallback onPressed,
  ) {
    final normalizedLabel = label.toLowerCase();
    final icon = switch (true) {
      _ when normalizedLabel.contains('delete') => Icons.delete_outline,
      _ when normalizedLabel.contains('payment') => Icons.point_of_sale,
      _ when normalizedLabel.contains('moto') => Icons.credit_card,
      _ when normalizedLabel.contains('refund') => Icons.currency_exchange,
      _ when normalizedLabel.contains('preauth') => Icons.lock_clock,
      _ when normalizedLabel.contains('signature') => Icons.draw_outlined,
      _ when normalizedLabel.contains('cancel') => Icons.cancel_outlined,
      _ when normalizedLabel.contains('audio') => Icons.volume_up_outlined,
      _ when normalizedLabel.contains('receipt') => Icons.receipt_long,
      _ when normalizedLabel.contains('activate') => Icons.power_settings_new,
      _ when normalizedLabel.contains('menu') => Icons.restaurant_menu,
      _ when normalizedLabel.contains('service') => Icons.sync,
      _ when normalizedLabel.contains('manual') => Icons.touch_app,
      _ when normalizedLabel.contains('back') => Icons.arrow_back,
      _ when normalizedLabel.contains('dashboard') => Icons.dashboard_outlined,
      _ when normalizedLabel.contains('push') => Icons.cloud_upload_outlined,
      _ when normalizedLabel.contains('login') => Icons.login,
      _ when normalizedLabel.contains('rki') => Icons.vpn_key_outlined,
      _ when normalizedLabel.contains('list') => Icons.storefront_outlined,
      _ when normalizedLabel.contains('clear') => Icons.cleaning_services,
      _ when normalizedLabel.contains('check') => Icons.search,
      _ => Icons.tune,
    };

    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(104, 38),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
    );
  }

  Widget _buildFormattedData(String data) {
    if (data.isEmpty || data == 'null') {
      return SelectableText(
        'No data available',
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[500],
          fontStyle: FontStyle.italic,
        ),
      );
    }

    // Parse and format the entire string with syntax highlighting and line breaks
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SelectableText.rich(
        _buildSyntaxHighlightedText(data),
        style: TextStyle(fontSize: 12, fontFamily: 'Courier'),
      ),
    );
  }

  TextSpan _buildSyntaxHighlightedText(String text) {
    final List<TextSpan> spans = [];
    final buffer = StringBuffer();
    int i = 0;
    int indentLevel = 0;

    void flushBuffer(Color color) {
      if (buffer.isNotEmpty) {
        spans.add(
          TextSpan(
            text: buffer.toString(),
            style: TextStyle(color: color, fontFamily: 'Courier'),
          ),
        );
        buffer.clear();
      }
    }

    void addIndent() {
      spans.add(
        TextSpan(
          text: '  ' * indentLevel,
          style: TextStyle(color: Colors.grey[700], fontFamily: 'Courier'),
        ),
      );
    }

    while (i < text.length) {
      final char = text[i];

      // Handle opening braces and brackets
      if (char == '{' || char == '[') {
        flushBuffer(Colors.grey[300]!);
        spans.add(
          TextSpan(
            text: char,
            style: TextStyle(
              color: Colors.purple[300],
              fontWeight: FontWeight.bold,
              fontFamily: 'Courier',
            ),
          ),
        );
        indentLevel++;
        i++;
        // Add line break after opening brace/bracket
        if (i < text.length && text[i] != '}' && text[i] != ']') {
          spans.add(TextSpan(text: '\n'));
          addIndent();
        }
        continue;
      }

      // Handle closing braces and brackets
      if (char == '}' || char == ']') {
        flushBuffer(Colors.grey[300]!);
        indentLevel--;
        spans.add(TextSpan(text: '\n'));
        addIndent();
        spans.add(
          TextSpan(
            text: char,
            style: TextStyle(
              color: Colors.purple[300],
              fontWeight: FontWeight.bold,
              fontFamily: 'Courier',
            ),
          ),
        );
        i++;
        continue;
      }

      // Handle commas
      if (char == ',') {
        flushBuffer(Colors.grey[300]!);
        spans.add(
          TextSpan(
            text: ',',
            style: TextStyle(color: Colors.grey[500], fontFamily: 'Courier'),
          ),
        );
        i++;
        // Add line break after comma
        spans.add(TextSpan(text: '\n'));
        addIndent();
        // Skip any following whitespace
        while (i < text.length && text[i] == ' ') {
          i++;
        }
        continue;
      }

      // Handle colons (key-value separator)
      if (char == ':') {
        final key = buffer.toString().trim();
        flushBuffer(Colors.cyan[300]!); // Color the key cyan
        spans.add(
          TextSpan(
            text: ': ',
            style: TextStyle(color: Colors.grey[400], fontFamily: 'Courier'),
          ),
        );
        i++;

        // Skip spaces after colon
        while (i < text.length && text[i] == ' ') {
          i++;
        }

        // Check if next char is opening brace/bracket (nested structure)
        if (i < text.length && (text[i] == '{' || text[i] == '[')) {
          continue; // Let the brace/bracket handler take care of it
        }

        final valueStart = i;
        // Find the end of the value (comma, closing brace, or end of string)
        while (i < text.length &&
            text[i] != ',' &&
            text[i] != '}' &&
            text[i] != ']' &&
            text[i] != '\n') {
          i++;
        }

        final value = text.substring(valueStart, i).trim();
        if (value.isNotEmpty) {
          spans.add(
            TextSpan(
              text: value,
              style: TextStyle(
                color: _getValueColor(value),
                fontFamily: 'Courier',
              ),
            ),
          );
        }
        continue;
      }

      // Skip existing newlines and spaces in original text
      if (char == '\n' || (char == ' ' && buffer.isEmpty)) {
        i++;
        continue;
      }

      // Regular character
      buffer.write(char);
      i++;
    }

    // Flush any remaining buffer
    flushBuffer(Colors.grey[300]!);

    return TextSpan(children: spans);
  }

  Widget _buildDataLine(String line) {
    if (line.isEmpty) {
      return SizedBox(height: 4);
    }

    // Detect key-value pairs (key: value or key = value)
    if (line.contains(':') || line.contains('=')) {
      final parts = line.split(RegExp('[:|=]'));
      if (parts.length >= 2) {
        return Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: SelectableText.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${parts[0].trim()}: ',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.cyan[300],
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Courier',
                  ),
                ),
                TextSpan(
                  text: parts.sublist(1).join(':').trim(),
                  style: TextStyle(
                    fontSize: 12,
                    color: _getValueColor(parts.sublist(1).join(':').trim()),
                    fontFamily: 'Courier',
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }

    // Default formatting for other lines
    return Padding(
      padding: EdgeInsets.only(bottom: 4),
      child: SelectableText(
        line,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[300],
          fontFamily: 'Courier',
        ),
      ),
    );
  }

  Color _getValueColor(String value) {
    final trimmed = value.trim();

    // Numbers - orange
    if (RegExp(r'^-?\d+\.?\d*$').hasMatch(trimmed)) {
      return Colors.orange[300]!;
    }

    // Boolean values - green/red
    if (trimmed == '1' ||
        trimmed.toLowerCase() == 'true' ||
        trimmed.toLowerCase() == 'success') {
      return Colors.green[300]!;
    }
    if (trimmed == '0' ||
        trimmed.toLowerCase() == 'false' ||
        trimmed.toLowerCase() == 'error' ||
        trimmed.toLowerCase() == 'failed') {
      return Colors.red[300]!;
    }

    // Empty strings
    if (trimmed.isEmpty) {
      return Colors.grey[600]!;
    }

    // Strings/default - light yellow
    return Colors.yellow[200]!;
  }
}
