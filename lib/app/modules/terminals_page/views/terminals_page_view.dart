import 'package:anywhereservice/app/modules/launchpad_page/controllers/launchpad_page_controller.dart';
import 'package:anywhereservice/app/modules/providerslist_page/views/providerslist_page_view.dart';
import 'package:anywhereservice/controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/terminals_page_controller.dart';
import 'terminal_details_tile.dart';

class TerminalsPageView extends GetView<TerminalsPageController> {
  final LaunchpadPageController launchpadPageController = Get.put(
    LaunchpadPageController(),
  );
  final ServerController serverController = Get.find<ServerController>();

  TerminalsPageView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final role = serverController.userAccount.value.role;
      if (role == 'Owner' || role == 'Provider') {
        return ProviderslistPageView();
      }

      final terminals = controller.getFilteredTerminals();
      if (terminals.isEmpty) {
        return const Center(child: Text('No terminals found'));
      }

      return ListView.builder(
        itemCount: terminals.length,
        itemBuilder: (context, index) {
          final terminal = terminals[index];
          return Card(
            color: Colors.white,
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            elevation: 3,
            child: Obx(
              () => TerminalDetailsTile(
                terminal: terminal,
                merchantNames: controller.getMerchantNames(terminal),
                onTap: terminal.id == null
                    ? null
                    : () {
                        serverController.emulator.value = terminal.id!;
                        launchpadPageController.page.value = 'Emulator';
                      },
              ),
            ),
          );
        },
      );
    });
  }
}
