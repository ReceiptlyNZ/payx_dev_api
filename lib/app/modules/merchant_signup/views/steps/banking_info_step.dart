import 'package:anywhereservice/app/modules/merchant_signup/controllers/merchant_signup_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BankingInfoStep extends GetView<MerchantSignupController> {
  const BankingInfoStep({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Banking Information',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Please provide your banking details for payment settlements.',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          SizedBox(height: 32),

          // Security Notice
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.security, color: Colors.blue),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Secure Banking Information',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.blue[700],
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Your banking information is stored securely and encrypted. This information is required for payment settlements.',
                        style: TextStyle(color: Colors.blue[600], fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 32),

          _buildTextField(
            label: 'Bank Name *',
            hint: 'Enter your bank name',
            controller: controller.textControllers['bankName']!,
            icon: Icons.account_balance,
          ),

          _buildTextField(
            label: 'Account Name *',
            hint: 'Enter account holder name',
            controller: controller.textControllers['accountName']!,
            icon: Icons.person_outline,
          ),

          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: 'BSB *',
                  hint: 'Branch code',
                  controller: controller.textControllers['bsb']!,
                  icon: Icons.location_on_outlined,
                  keyboardType: TextInputType.number,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: _buildTextField(
                  label: 'Account Number *',
                  hint: 'Account number',
                  controller: controller.textControllers['accountNumber']!,
                  icon: Icons.numbers,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),

          _buildTextField(
            label: 'SWIFT Code',
            hint: 'International bank code (if applicable)',
            controller: controller.textControllers['swiftCode']!,
            icon: Icons.language,
          ),

          SizedBox(height: 32),

          // Business Details Section
          _buildSectionHeader('Business Details', Icons.business_center),

          _buildTextField(
            label: 'Business Description',
            hint: 'Describe what your business does',
            controller: controller.textControllers['businessDescription']!,
            icon: Icons.description_outlined,
            maxLines: 3,
          ),

          _buildDropdownField(
            label: 'Industry Type',
            hint: 'Select your industry',
            value: controller.merchantData.value.industryType,
            items: [
              'Retail',
              'Hospitality',
              'Healthcare',
              'Professional Services',
              'Education',
              'Technology',
              'Manufacturing',
              'Construction',
              'Agriculture',
              'Finance',
              'Real Estate',
              'Transportation',
              'Entertainment',
              'Other',
            ],
            onChanged: (value) {
              controller.merchantData.value.industryType = value;
              controller.merchantData.refresh();
            },
            icon: Icons.category_outlined,
          ),

          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: 'Average Transaction Amount',
                  hint: 'e.g., 50.00',
                  controller:
                      controller.textControllers['averageTransactionAmount']!,
                  icon: Icons.attach_money,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  label: 'Expected Monthly Transactions',
                  hint: 'e.g., 100',
                  controller: controller
                      .textControllers['expectedMonthlyTransactions']!,
                  icon: Icons.trending_up,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),

          // Payment Methods Section
          SizedBox(height: 32),
          _buildSectionHeader('Payment Methods', Icons.payment),

          Text(
            'Select the payment methods you want to accept:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 16),

          Obx(
            () => Column(
              children: [
                _buildPaymentMethodTile('Credit Card', Icons.credit_card),
                _buildPaymentMethodTile('Debit Card', Icons.payment),
                _buildPaymentMethodTile('PayPal', Icons.account_balance_wallet),
                _buildPaymentMethodTile('Apple Pay', Icons.phone_iphone),
                _buildPaymentMethodTile('Google Pay', Icons.android),
                _buildPaymentMethodTile('Bank Transfer', Icons.account_balance),
              ],
            ),
          ),

          SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.blue),
          ),
          SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: Colors.blue),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.blue, width: 2),
              ),
              filled: true,
              fillColor: Colors.grey[50],
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String hint,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    required IconData icon,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: value,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: Colors.blue),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.blue, width: 2),
              ),
              filled: true,
              fillColor: Colors.grey[50],
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
            items: items.map((String item) {
              return DropdownMenuItem<String>(value: item, child: Text(item));
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodTile(String method, IconData icon) {
    final methods = controller.merchantData.value.paymentMethods ?? [];
    final isSelected = methods.contains(method);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      child: CheckboxListTile(
        value: isSelected,
        onChanged: (value) {
          final currentMethods = List<String>.from(
            controller.merchantData.value.paymentMethods ?? [],
          );

          if (value == true) {
            if (!currentMethods.contains(method)) {
              currentMethods.add(method);
            }
          } else {
            currentMethods.remove(method);
          }

          controller.merchantData.value.paymentMethods = currentMethods;
          controller.merchantData.refresh();
        },
        title: Text(method),
        secondary: Icon(icon, color: Colors.blue),
        activeColor: Colors.blue,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        tileColor: Colors.grey[50],
      ),
    );
  }
}
