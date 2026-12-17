import 'package:anywhereservice/classes/eftposterminal.dart';
import 'package:anywhereservice/classes/provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProviderslistPageController extends GetxController {
  ProviderslistPageController({required this.terminals});

  final RxList<EftposTerminal> terminals;

  // Search functionality
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxString searchMode = 'provider'.obs; // 'provider' or 'terminal'

  // Expansion state tracking
  final RxSet<String> expandedProviders = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    // Listen to search controller
    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  /// Get filtered providers based on search query
  List<ProviderModel> getFilteredProviders(List<ProviderModel> allProviders) {
    if (searchQuery.value.isEmpty) {
      return allProviders;
    }

    final query = searchQuery.value.toLowerCase();

    // Search by provider mode - only filter by provider name
    if (searchMode.value == 'provider') {
      return allProviders.where((provider) {
        return provider.companyName?.toLowerCase().contains(query) == true;
      }).toList();
    }

    return allProviders
        .where(
          (provider) => getFilteredTerminalsForProvider(provider).isNotEmpty,
        )
        .toList();
  }

  /// Include every key belonging to the provider, not just its primary key.
  List<EftposTerminal> getTerminalsForProvider(ProviderModel provider) {
    final keys = provider.keys ?? const <String>[];
    return terminals.where((terminal) => keys.contains(terminal.key)).toList();
  }

  /// Get filtered terminals for a provider based on search query.
  List<EftposTerminal> getFilteredTerminalsForProvider(ProviderModel provider) {
    final terminals = getTerminalsForProvider(provider);

    // If no search query or searching by provider, return all terminals
    if (searchQuery.value.isEmpty || searchMode.value == 'provider') {
      return terminals;
    }

    // Only filter terminals when in terminal search mode
    final query = searchQuery.value.toLowerCase();

    return terminals.where((terminal) {
      // Search by terminal device name
      if (terminal.deviceName?.toLowerCase().contains(query) == true) {
        return true;
      }

      // Search by terminal ID
      if (terminal.id?.toLowerCase().contains(query) == true) {
        return true;
      }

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
          if (value?.toLowerCase().contains(query) == true) {
            return true;
          }
        }
      }

      return false;
    }).toList();
  }

  /// Toggle provider expansion state
  void toggleProviderExpansion(String providerId) {
    if (expandedProviders.contains(providerId)) {
      expandedProviders.remove(providerId);
    } else {
      expandedProviders.add(providerId);
    }
  }

  /// Clear search query
  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }
}
