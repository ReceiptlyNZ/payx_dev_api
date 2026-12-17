import 'package:get/get.dart';

import '../controllers/merchant_accounts_controller.dart';

class MerchantAccountsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MerchantAccountsController>(() => MerchantAccountsController());
  }
}
