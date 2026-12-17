import 'package:get/get.dart';

import '../controllers/merchant_pending_controller.dart';

class MerchantPendingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MerchantPendingController>(() => MerchantPendingController());
  }
}
