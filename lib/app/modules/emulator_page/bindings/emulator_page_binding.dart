import 'package:get/get.dart';

import '../controllers/emulator_page_controller.dart';

class EmulatorPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EmulatorPageController>(
      () => EmulatorPageController(),
    );
  }
}
