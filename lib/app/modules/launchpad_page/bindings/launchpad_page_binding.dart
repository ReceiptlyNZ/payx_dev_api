import 'package:anywhereservice/app/modules/account_settings_page/controllers/account_settings_page_controller.dart';
import 'package:anywhereservice/app/modules/dashboard_page/controllers/dashboard_page_controller.dart';
import 'package:anywhereservice/app/modules/emulator_page/controllers/emulator_page_controller.dart';
// import 'package:anywhereservice/app/modules/merchant_approval_page/controllers/merchant_approval_controller.dart'; // Removed
import 'package:anywhereservice/app/modules/merchant_accounts_page/controllers/merchant_accounts_controller.dart';
import 'package:anywhereservice/app/modules/onboarding_page/controllers/onboarding_page_controller.dart';
import 'package:anywhereservice/app/modules/providers_page/controllers/providers_page_controller.dart';
import 'package:anywhereservice/app/modules/providerslist_page/controllers/providerslist_page_controller.dart';
import 'package:anywhereservice/app/modules/terminals_map_page/controllers/terminals_map_page_controller.dart';
import 'package:anywhereservice/app/modules/terminals_page/controllers/terminals_page_controller.dart';
import 'package:get/get.dart';
import 'package:anywhereservice/controller.dart';

import '../controllers/launchpad_page_controller.dart';

class LaunchpadPageBinding extends Bindings {
  @override
  void dependencies() {
    // Get.lazyPut<ServerController>(
    //   () => ServerController(),
    // );

    Get.lazyPut<LaunchpadPageController>(() => LaunchpadPageController());

    Get.lazyPut<DashboardPageController>(() => DashboardPageController());

    Get.lazyPut<ProvidersPageController>(() => ProvidersPageController());
    Get.lazyPut<ProviderslistPageController>(
      () => ProviderslistPageController(
        terminals: Get.find<ServerController>().terminals,
      ),
    );

    Get.lazyPut<EmulatorPageController>(() => EmulatorPageController());

    Get.lazyPut<TerminalsPageController>(() => TerminalsPageController());

    Get.lazyPut<OnboardingPageController>(() => OnboardingPageController());

    // Get.lazyPut<MerchantApprovalController>(() => MerchantApprovalController()); // Removed

    Get.lazyPut<MerchantAccountsController>(() => MerchantAccountsController());

    Get.lazyPut<TerminalsMapPageController>(() => TerminalsMapPageController());

    Get.lazyPut<AccountSettingsPageController>(
      () => AccountSettingsPageController(),
    );
  }
}
