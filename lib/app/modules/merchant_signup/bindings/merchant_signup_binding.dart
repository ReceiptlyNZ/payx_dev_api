import 'package:anywhereservice/app/modules/merchant_signup/controllers/merchant_signup_controller.dart';
import 'package:anywhereservice/services/merchant_signup_storage_service.dart';
import 'package:get/get.dart';

class MerchantSignupBinding extends Bindings {
  @override
  void dependencies() {
    // Register storage service first
    Get.put<MerchantSignupStorageService>(
      MerchantSignupStorageService(),
      permanent: true,
    );

    // Register controller
    Get.lazyPut<MerchantSignupController>(
      () => MerchantSignupController(),
    );
  }
}
