import 'package:get/get.dart';
import 'package:anywhereservice/controller.dart';
import '../../launchpad_page/controllers/launchpad_page_controller.dart';
import '../../terminals_page/controllers/terminals_page_controller.dart';

import '../controllers/providerslist_page_controller.dart';

class ProviderslistPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LaunchpadPageController>(() => LaunchpadPageController());
    Get.lazyPut<TerminalsPageController>(() => TerminalsPageController());
    Get.lazyPut<ProviderslistPageController>(
      () => ProviderslistPageController(
        terminals: Get.find<ServerController>().terminals,
      ),
    );
  }
}
