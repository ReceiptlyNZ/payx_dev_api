import 'package:get/get.dart';

import '../controllers/account_settings_page_controller.dart';

class AccountSettingsPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AccountSettingsPageController>(
      () => AccountSettingsPageController(),
    );
  }
}
