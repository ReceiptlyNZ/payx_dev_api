import 'package:anywhereservice/app/modules/merchant_signup/controllers/merchant_signup_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ContactInfoStep extends GetView<MerchantSignupController> {
  const ContactInfoStep({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contact Information',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Please provide your contact details.',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          SizedBox(height: 32),

          // Primary Contact Section
          _buildSectionHeader('Primary Contact', Icons.person),

          _buildTextField(
            label: 'Full Name *',
            hint: 'Enter primary contact full name',
            controller: controller.textControllers['primaryContactName']!,
            icon: Icons.person_outline,
          ),

          _buildTextField(
            label: 'Email Address *',
            hint: 'Enter email address',
            controller: controller.textControllers['primaryContactEmail']!,
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),

          _buildTextField(
            label: 'Phone Number *',
            hint: 'Enter phone number',
            controller: controller.textControllers['primaryContactPhone']!,
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),

          SizedBox(height: 32),

          // Business Contact Section
          _buildSectionHeader('Business Contact', Icons.business),

          _buildTextField(
            label: 'Business Phone',
            hint: 'Enter business phone number',
            controller: controller.textControllers['businessPhone']!,
            icon: Icons.business_outlined,
            keyboardType: TextInputType.phone,
          ),

          _buildTextField(
            label: 'Business Email',
            hint: 'Enter business email address',
            controller: controller.textControllers['businessEmail']!,
            icon: Icons.alternate_email,
            keyboardType: TextInputType.emailAddress,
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
}
