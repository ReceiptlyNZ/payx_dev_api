import 'package:get/get.dart';
import 'package:flutter/widgets.dart';
import 'package:anywhereservice/controller.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:anywhereservice/two_factor_verification_page.dart';
import 'package:anywhereservice/two_factor_setup_page.dart';

import '../modules/account_settings_page/bindings/account_settings_page_binding.dart';
import '../modules/account_settings_page/views/account_settings_page_view.dart';
import '../modules/dashboard_page/bindings/dashboard_page_binding.dart';
import '../modules/dashboard_page/views/dashboard_page_view.dart';
import '../modules/emulator_page/bindings/emulator_page_binding.dart';
import '../modules/emulator_page/views/emulator_page_view.dart';
import '../modules/launchpad_page/bindings/launchpad_page_binding.dart';
import '../modules/launchpad_page/views/launchpad_page_view.dart';
import '../modules/login_page/bindings/login_page_binding.dart';
import '../modules/login_page/views/login_page_view.dart';
import '../modules/password_reset_page/bindings/password_reset_page_binding.dart';
import '../modules/password_reset_page/views/password_reset_page_view.dart';
import '../modules/merchant_dashboard_page/bindings/merchant_dashboard_binding.dart';
import '../modules/merchant_dashboard_page/views/merchant_dashboard_view.dart';
// Disabled signup imports - merchants are now created by Owners
// import '../modules/merchant_register_page/bindings/merchant_register_binding.dart';
// import '../modules/merchant_register_page/views/merchant_register_view.dart';
// Removed merchant_pending_page - no longer needed with Owner-managed merchant creation
// import '../modules/merchant_pending_page/bindings/merchant_pending_binding.dart';
// import '../modules/merchant_pending_page/views/merchant_pending_view.dart';
import '../modules/merchant_accounts_page/bindings/merchant_accounts_binding.dart';
import '../modules/merchant_accounts_page/views/merchant_accounts_view.dart';
// import '../modules/merchant_signup/bindings/merchant_signup_binding.dart';
// import '../modules/merchant_signup/views/merchant_signup_view.dart';
import '../modules/providers_page/bindings/providers_page_binding.dart';
import '../modules/providers_page/views/providers_page_view.dart';
import '../modules/providerslist_page/bindings/providerslist_page_binding.dart';
import '../modules/providerslist_page/views/providerslist_page_view.dart';
import '../modules/terminals_page/bindings/terminals_page_binding.dart';
import '../modules/terminals_page/views/terminals_page_view.dart';
import '../modules/terminals_map_page/bindings/terminals_map_page_binding.dart';
import '../modules/terminals_map_page/views/terminals_map_page_view.dart';

part 'app_routes.dart';

class TotpEnforcementMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final path = route ?? '';
    if (auth.currentUser == null) {
      return const RouteSettings(name: Routes.LOGIN_PAGE);
    }
    if (!Get.isRegistered<ServerController>()) {
      return const RouteSettings(name: Routes.LOGIN_PAGE);
    }

    final controller = Get.find<ServerController>();
    if (!controller.isAuthSecurityReady.value) {
      return const RouteSettings(name: Routes.LOGIN_PAGE);
    }
    if (!controller.is2FAEnabled.value) {
      return path == Routes.TWO_FACTOR_SETUP
          ? null
          : const RouteSettings(name: Routes.TWO_FACTOR_SETUP);
    }
    if (!controller.is2FAVerified.value) {
      return path == Routes.TWO_FACTOR_VERIFICATION
          ? null
          : const RouteSettings(name: Routes.TWO_FACTOR_VERIFICATION);
    }
    return null;
  }
}

class AppPages {
  AppPages._();

  static const INITIAL = Routes.LOGIN_PAGE;

  static final routes = [
    GetPage(
      name: _Paths.LAUNCHPAD_PAGE,
      page: () => LaunchpadPageView(),
      binding: LaunchpadPageBinding(),
      middlewares: [TotpEnforcementMiddleware()],
    ),
    GetPage(
      name: _Paths.LOGIN_PAGE,
      page: () => const LoginPageView(),
      binding: LoginPageBinding(),
    ),
    GetPage(
      name: _Paths.PASSWORD_RESET_PAGE,
      page: () => const PasswordResetPageView(),
      binding: PasswordResetPageBinding(),
    ),
    GetPage(
      name: _Paths.PROVIDERS_PAGE,
      page: () => const ProvidersPageView(),
      binding: ProvidersPageBinding(),
      middlewares: [TotpEnforcementMiddleware()],
    ),
    GetPage(
      name: _Paths.PROVIDERSLIST_PAGE,
      page: () => ProviderslistPageView(),
      binding: ProviderslistPageBinding(),
      middlewares: [TotpEnforcementMiddleware()],
    ),
    GetPage(
      name: _Paths.EMULATOR_PAGE,
      page: () => EmulatorPageView(),
      binding: EmulatorPageBinding(),
      middlewares: [TotpEnforcementMiddleware()],
    ),
    GetPage(
      name: _Paths.TERMINALS_PAGE,
      page: () => TerminalsPageView(),
      binding: TerminalsPageBinding(),
      middlewares: [TotpEnforcementMiddleware()],
    ),
    GetPage(
      name: _Paths.TERMINALS_MAP_PAGE,
      page: () => const TerminalsMapPageView(),
      binding: TerminalsMapPageBinding(),
      middlewares: [TotpEnforcementMiddleware()],
    ),
    GetPage(
      name: _Paths.DASHBOARD_PAGE,
      page: () => DashboardPageView(),
      binding: DashboardPageBinding(),
      middlewares: [TotpEnforcementMiddleware()],
    ),
    // GetPage(
    //   name: _Paths.ONBOARDING_PAGE,
    //   page: () => const OnboardingPageView(),
    //   binding: OnboardingPageBinding(),
    // ),
    GetPage(
      name: _Paths.TWO_FACTOR_VERIFICATION,
      page: () => TwoFactorVerificationPage(),
      middlewares: [TotpEnforcementMiddleware()],
    ),
    GetPage(
      name: _Paths.TWO_FACTOR_SETUP,
      page: () => TwoFactorSetupPage(),
      middlewares: [TotpEnforcementMiddleware()],
    ),
    GetPage(
      name: _Paths.ACCOUNT_SETTINGS,
      page: () => AccountSettingsPageView(),
      binding: AccountSettingsPageBinding(),
      middlewares: [TotpEnforcementMiddleware()],
    ),
    // Signup routes disabled - merchants are now created by Owners
    // GetPage(
    //   name: _Paths.MERCHANT_SIGNUP,
    //   page: () => const MerchantSignupView(),
    //   binding: MerchantSignupBinding(),
    // ),
    GetPage(
      name: _Paths.MERCHANT_DASHBOARD,
      page: () => MerchantDashboardView(),
      binding: MerchantDashboardBinding(),
      middlewares: [TotpEnforcementMiddleware()],
    ),
    // GetPage(
    //   name: _Paths.MERCHANT_REGISTER,
    //   page: () => const MerchantRegisterView(),
    //   binding: MerchantRegisterBinding(),
    // ),
    GetPage(
      name: _Paths.MERCHANT_ACCOUNTS,
      page: () => const MerchantAccountsView(),
      binding: MerchantAccountsBinding(),
      middlewares: [TotpEnforcementMiddleware()],
    ),
    // Merchant approval page removed - merchants created by Owners, no approval needed
    // GetPage(
    //   name: _Paths.MERCHANT_APPROVAL,
    //   page: () => const MerchantApprovalView(),
    //   binding: MerchantApprovalBinding(),
    // ),
    // Merchant pending page removed - no longer needed
    // GetPage(
    //   name: _Paths.MERCHANT_PENDING,
    //   page: () => const MerchantPendingView(),
    //   binding: MerchantPendingBinding(),
    // ),
  ];
}
