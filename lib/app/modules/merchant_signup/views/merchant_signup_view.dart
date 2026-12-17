import 'package:anywhereservice/app/modules/merchant_signup/controllers/merchant_signup_controller.dart';
import 'package:anywhereservice/app/modules/merchant_signup/views/steps/address_info_step.dart';
import 'package:anywhereservice/app/modules/merchant_signup/views/steps/banking_info_step.dart';
import 'package:anywhereservice/app/modules/merchant_signup/views/steps/business_info_step.dart';
import 'package:anywhereservice/app/modules/merchant_signup/views/steps/contact_info_step.dart';
import 'package:anywhereservice/app/modules/merchant_signup/views/steps/documents_step.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MerchantSignupView extends GetView<MerchantSignupController> {
  const MerchantSignupView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Merchant Registration'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.clear_all),
            onPressed: () => _showClearDataDialog(context),
            tooltip: 'Clear All Data',
          ),
          SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // Progress indicator
          _buildProgressHeader(),

          // Form content
          Expanded(
            child: Obx(
              () => IndexedStack(
                index: controller.currentStep.value,
                children: [
                  BusinessInfoStep(),
                  ContactInfoStep(),
                  AddressInfoStep(),
                  BankingInfoStep(),
                  DocumentsStep(),
                ],
              ),
            ),
          ),

          // Navigation buttons
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildProgressHeader() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Overall progress bar
          Obx(() {
            final progress = controller.getOverallProgress() / 100;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Overall Progress',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    Text(
                      '${controller.getOverallProgress().toInt()}%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                  minHeight: 8,
                ),
              ],
            );
          }),

          SizedBox(height: 24),

          // Step indicators
          Obx(
            () => Row(
              children: List.generate(controller.stepTitles.length, (index) {
                final isActive = controller.currentStep.value == index;
                final isCompleted = controller.isStepCompleted(index);

                return Expanded(
                  child: GestureDetector(
                    onTap: () => controller.goToStep(index),
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isCompleted
                                  ? Colors.green
                                  : isActive
                                  ? Colors.blue
                                  : Colors.grey[300],
                            ),
                            child: Center(
                              child: isCompleted
                                  ? Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 20,
                                    )
                                  : Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        color: isActive
                                            ? Colors.white
                                            : Colors.grey[600],
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            controller.stepTitles[index],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isActive
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: isActive ? Colors.blue : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Obx(() {
        final isFirstStep = controller.currentStep.value == 0;
        final isLastStep =
            controller.currentStep.value == controller.stepTitles.length - 1;

        return Row(
          children: [
            // Previous button
            if (!isFirstStep)
              Expanded(
                child: OutlinedButton(
                  onPressed: controller.previousStep,
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Colors.blue),
                  ),
                  child: Text(
                    'Previous',
                    style: TextStyle(color: Colors.blue, fontSize: 16),
                  ),
                ),
              ),

            if (!isFirstStep) SizedBox(width: 16),

            // Next/Submit button
            Expanded(
              flex: isFirstStep ? 1 : 1,
              child: ElevatedButton(
                onPressed: controller.isSubmitting.value
                    ? null
                    : isLastStep
                    ? controller.submitForm
                    : controller.nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  elevation: 0,
                ),
                child: controller.isSubmitting.value
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Text(
                        isLastStep ? 'Submit Application' : 'Next',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        );
      }),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: Text('Clear All Data'),
        content: Text(
          'Are you sure you want to clear all saved form data and uploaded documents? This action cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.clearAllData();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: Text('Clear All', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
