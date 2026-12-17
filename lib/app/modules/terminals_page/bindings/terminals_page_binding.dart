import 'package:get/get.dart';
import 'package:anywhereservice/controller.dart';
import '../../providerslist_page/controllers/providerslist_page_controller.dart';

import '../controllers/terminals_page_controller.dart';

class TerminalsPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProviderslistPageController>(
      () => ProviderslistPageController(
        terminals: Get.find<ServerController>().terminals,
      ),
    );
    Get.lazyPut<TerminalsPageController>(() => TerminalsPageController());
  }
}
