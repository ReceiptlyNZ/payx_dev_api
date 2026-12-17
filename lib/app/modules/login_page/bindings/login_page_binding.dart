import 'package:get/get.dart';

import '../controllers/login_page_controller.dart';

class LoginPageBinding extends Bindings {
  @override
  void dependencies() {
    // Always create a fresh login controller
    if (Get.isRegistered<LoginPageController>()) {
      Get.delete<LoginPageController>();
    }

    Get.put<LoginPageController>(
      LoginPageController(),
      permanent: false,
    );
  }
}
