import 'package:get/get.dart';

import '../controllers/providers_page_controller.dart';

class ProvidersPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProvidersPageController>(
      () => ProvidersPageController(),
    );
  }
}
