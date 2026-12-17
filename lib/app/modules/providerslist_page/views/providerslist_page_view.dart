import 'package:anywhereservice/app/modules/launchpad_page/controllers/launchpad_page_controller.dart';
import 'package:anywhereservice/app/modules/terminals_page/controllers/terminals_page_controller.dart';
import 'package:anywhereservice/app/modules/terminals_page/views/terminal_details_tile.dart';
import 'package:anywhereservice/classes/eftposterminal.dart';
import 'package:anywhereservice/classes/provider.dart';
import 'package:anywhereservice/controller.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/providerslist_page_controller.dart';

class ProviderslistPageView extends GetView<ProviderslistPageController> {
  final LaunchpadPageController launchpadPageController =
      Get.find<LaunchpadPageController>();
  final ServerController serverController = Get.find<ServerController>();
  final TerminalsPageController terminalsController =
      Get.find<TerminalsPageController>();

  ProviderslistPageView({super.key});
  @override
  Widget build(BuildContext context) {
    final isProvider = serverController.userAccount.value.role == 'Provider';
    final providerQuery = firebaseFirestore.collection('Providers');
    final providerIds = serverController.userAccount.value.providers ?? [];
    if (isProvider && providerIds.isEmpty) {
      return Center(child: Text('No providers assigned to this account.'));
    }
    return StreamBuilder<QuerySnapshot>(
      stream:
          (isProvider
                  ? providerQuery.where(
                      FieldPath.documentId,
                      whereIn: providerIds,
                    )
                  : providerQuery)
              .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final allProviders =
            snapshot.data?.docs.map((doc) {
              return ProviderModel.fromFirestore(doc);
            }).toList() ??
            [];

        return Column(
          children: [
            // Search Box
            Container(
              padding: EdgeInsets.all(16),
              color: Colors.grey[50],
              child: Column(
                children: [
                  // Search Mode Toggle
                  Obx(
                    () => Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.business,
                                  size: 16,
                                  color:
                                      controller.searchMode.value == 'provider'
                                      ? Colors.white
                                      : Colors.grey[700],
                                ),
                                SizedBox(width: 4),
                                Text('By Provider'),
                              ],
                            ),
                            selected: controller.searchMode.value == 'provider',
                            onSelected: (selected) {
                              if (selected) {
                                controller.searchMode.value = 'provider';
                              }
                            },
                            selectedColor: Colors.blue,
                            labelStyle: TextStyle(
                              color: controller.searchMode.value == 'provider'
                                  ? Colors.white
                                  : Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.devices,
                                  size: 16,
                                  color:
                                      controller.searchMode.value == 'terminal'
                                      ? Colors.white
                                      : Colors.grey[700],
                                ),
                                SizedBox(width: 4),
                                Text('By Terminal'),
                              ],
                            ),
                            selected: controller.searchMode.value == 'terminal',
                            onSelected: (selected) {
                              if (selected) {
                                controller.searchMode.value = 'terminal';
                              }
                            },
                            selectedColor: Colors.blue,
                            labelStyle: TextStyle(
                              color: controller.searchMode.value == 'terminal'
                                  ? Colors.white
                                  : Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12),
                  // Search TextField
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Obx(
                        () => TextField(
                          controller: controller.searchController,
                          decoration: InputDecoration(
                            hintText: controller.searchMode.value == 'provider'
                                ? 'Search provider names...'
                                : 'Search terminals (name, ID, serial)...',
                            prefixIcon: Icon(
                              Icons.search,
                              color: Colors.grey[600],
                            ),
                            suffixIcon: controller.searchQuery.value.isNotEmpty
                                ? IconButton(
                                    icon: Icon(
                                      Icons.clear,
                                      color: Colors.grey[600],
                                    ),
                                    onPressed: controller.clearSearch,
                                  )
                                : null,
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Providers List with Expansion
            Expanded(
              child: Obx(() {
                final filteredProviders = controller.getFilteredProviders(
                  allProviders,
                );

                if (filteredProviders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No providers found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[700],
                          ),
                        ),
                        if (controller.searchQuery.value.isNotEmpty) ...[
                          SizedBox(height: 8),
                          Text(
                            'Try a different search term',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredProviders.length,
                  itemBuilder: (context, index) {
                    final provider = filteredProviders[index];
                    return Card(
                      color: Colors.white,
                      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      elevation: 3,
                      child: Obx(() {
                        final allTerminals = controller.getTerminalsForProvider(
                          provider,
                        );
                        final filteredTerminals = controller
                            .getFilteredTerminalsForProvider(provider);
                        return ExpansionTile(
                          key: Key(provider.id ?? ''),
                          initiallyExpanded: controller.expandedProviders
                              .contains(provider.id),
                          onExpansionChanged: (expanded) {
                            controller.toggleProviderExpansion(
                              provider.id ?? '',
                            );
                          },
                          leading: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ElevatedButton(
                                style: ButtonStyle(
                                  backgroundColor: WidgetStateProperty.all(
                                    provider.active!
                                        ? Colors.green
                                        : Colors.blue,
                                  ),
                                  padding: WidgetStateProperty.all(
                                    EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                                onPressed: () {
                                  firebaseFirestore
                                      .collection('Providers')
                                      .doc(provider.id!)
                                      .update({'active': !provider.active!});
                                },
                                child: Text(
                                  provider.active! ? 'Active' : 'InActive',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              SizedBox(width: 5),
                              ElevatedButton(
                                style: ButtonStyle(
                                  backgroundColor: WidgetStateProperty.all(
                                    provider.hasRKI!
                                        ? Colors.green
                                        : Colors.blue,
                                  ),
                                  padding: WidgetStateProperty.all(
                                    EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                                onPressed: () {
                                  firebaseFirestore
                                      .collection('Providers')
                                      .doc(provider.id!)
                                      .update({'hasRKI': !provider.hasRKI!});
                                },
                                child: Text(
                                  provider.hasRKI! ? 'RKI ON' : 'RKI OFF',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          title: Text(
                            provider.companyName!,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "🔌 RKI: ${provider.hasRKI}  •  "
                            "⏳ Keys: ${provider.keys?.join(', ') ?? 'None'}  •  "
                            "📍 Terminals: ${allTerminals.length}",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (allTerminals.isEmpty)
                                ElevatedButton(
                                  style: ButtonStyle(
                                    backgroundColor: WidgetStateProperty.all(
                                      Colors.blue,
                                    ),
                                  ),
                                  onPressed: () {
                                    showDialog(
                                      context: Get.context!,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: Text('Delete Provider'),
                                          content: Text(
                                            'Are you sure you want to delete this provider?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                              },
                                              child: Text('Cancel'),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                                firebaseFirestore
                                                    .collection('Providers')
                                                    .doc(provider.id!)
                                                    .delete();
                                              },
                                              child: Text('Delete'),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                  child: Text(
                                    'Delete',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              SizedBox(width: 10),
                              Icon(
                                controller.expandedProviders.contains(
                                      provider.id,
                                    )
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                size: 24,
                              ),
                            ],
                          ),
                          children: [
                            // Terminal List
                            _buildTerminalList(filteredTerminals),
                          ],
                        );
                      }),
                    );
                  },
                );
              }),
            ),
          ],
        );
      },
    );
  }

  /// Build terminal list widget for a provider
  Widget _buildTerminalList(List<EftposTerminal> terminals) {
    if (terminals.isEmpty) {
      return Container(
        padding: EdgeInsets.all(16),
        child: Center(
          child: Text(
            'No terminals assigned to this provider',
            style: TextStyle(
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              'Terminals (${terminals.length})',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
          ),
          ...terminals.map((terminal) {
            return Container(
              margin: EdgeInsets.only(bottom: 8),
              child: Material(
                color: Colors.grey[50],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey[200]!),
                ),
                clipBehavior: Clip.antiAlias,
                child: Obx(
                  () => TerminalDetailsTile(
                    terminal: terminal,
                    merchantNames: terminalsController.getMerchantNames(
                      terminal,
                    ),
                    onTap: terminal.id == null
                        ? null
                        : () {
                            serverController.emulator.value = terminal.id!;
                            launchpadPageController.page.value = 'Emulator';
                          },
                    onAssignMerchant:
                        serverController.userAccount.value.role == 'Owner' &&
                            terminal.id != null
                        ? () => terminalsController.showAssignMerchantDialog(
                            terminal.id!,
                            terminal.merchantIds,
                          )
                        : null,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
