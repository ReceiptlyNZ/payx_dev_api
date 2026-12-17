import 'package:get/get.dart';

import '../controllers/merchant_register_controller.dart';

class MerchantRegisterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MerchantRegisterController>(() => MerchantRegisterController());
  }
}
