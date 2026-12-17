import 'package:get/get.dart';

import '../controllers/terminals_map_page_controller.dart';

class TerminalsMapPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TerminalsMapPageController>(() => TerminalsMapPageController());
  }
}
