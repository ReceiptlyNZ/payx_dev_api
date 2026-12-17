import 'package:get/get.dart';

import '../controllers/merchant_approval_controller.dart';

class MerchantApprovalBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MerchantApprovalController>(() => MerchantApprovalController());
  }
}
