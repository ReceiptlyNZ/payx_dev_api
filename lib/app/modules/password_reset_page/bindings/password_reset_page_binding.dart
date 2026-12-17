import 'package:get/get.dart';

import '../controllers/password_reset_page_controller.dart';

class PasswordResetPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PasswordResetPageController>(
      () => PasswordResetPageController(),
    );
  }
}
