import 'package:anywhereservice/classes/background.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:kite/kite_ui.dart';

import '../controllers/login_page_controller.dart';

class LoginPageView extends GetView<LoginPageController> {
  const LoginPageView({super.key});

  void _submit() {
    TextInput.finishAutofillContext(shouldSave: true);
    if (controller.formKey.currentState?.validate() ?? false) {
      controller.signInWithEmailPassword();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Background(),
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(context.space.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 120,
                      height: 120,
                      child: PulsingLogo(),
                    ),
                    SizedBox(height: context.space.sm),
                    Text(
                      'Welcome to PayX',
                      style: context.typography.display.copyWith(
                        color: context.colors.textPrimary,
                      ),
                    ),
                    SizedBox(height: context.space.lg),
                    Obx(
                      () => KiteCard(
                        variant: KiteCardVariant.elevated,
                        padding: EdgeInsets.all(context.space.lg),
                        child: controller.isLoading.value
                            ? const SizedBox(
                                height: 220,
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            : Form(
                                key: controller.formKey,
                                child: AutofillGroup(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      KiteInput(
                                        controller: controller.emailController,
                                        type: KiteInputType.email,
                                        label: 'Email',
                                        hint: 'name@example.com',
                                        prefixIcon: const Icon(Icons.email_outlined),
                                        textInputAction: TextInputAction.next,
                                        validator: controller.validateEmail,
                                      ),
                                      SizedBox(height: context.space.md),
                                      KiteInput(
                                        controller:
                                            controller.passwordController,
                                        type: KiteInputType.password,
                                        label: 'Password',
                                        hint: 'Enter your password',
                                        prefixIcon: const Icon(Icons.lock_outline),
                                        textInputAction: TextInputAction.done,
                                        onSubmitted: (_) => _submit(),
                                        validator: controller.validatePassword,
                                      ),
                                      SizedBox(height: context.space.lg),
                                      KiteButton(
                                        label: 'Login',
                                        leading: const Icon(Icons.login),
                                        expand: true,
                                        onPressed: _submit,
                                      ),
                                      SizedBox(height: context.space.sm),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: KiteButton(
                                          label: 'Forgot Password?',
                                          variant: KiteButtonVariant.link,
                                          onPressed: controller.resetPassword,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
