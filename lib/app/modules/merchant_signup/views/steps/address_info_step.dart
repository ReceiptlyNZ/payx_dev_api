import 'package:anywhereservice/app/modules/merchant_signup/controllers/merchant_signup_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddressInfoStep extends GetView<MerchantSignupController> {
  const AddressInfoStep({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Address Information',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Please provide your business and mailing addresses.',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          SizedBox(height: 32),

          // Business Address Section
          _buildSectionHeader('Business Address', Icons.business),

          _buildTextField(
            label: 'Street Address *',
            hint: 'Enter street address',
            controller: controller.textControllers['businessAddress']!,
            icon: Icons.location_on_outlined,
          ),

          Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildTextField(
                  label: 'Suburb *',
                  hint: 'Enter suburb',
                  controller: controller.textControllers['businessSuburb']!,
                  icon: Icons.location_city_outlined,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildDropdownField(
                  label: 'State *',
                  hint: 'State',
                  value: controller.merchantData.value.businessState,
                  items: ['NSW', 'VIC', 'QLD', 'WA', 'SA', 'TAS', 'ACT', 'NT'],
                  onChanged: (value) {
                    controller.merchantData.value.businessState = value;
                    controller.merchantData.refresh();
                  },
                  icon: Icons.map_outlined,
                ),
              ),
            ],
          ),

          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: 'Postcode *',
                  hint: 'Enter postcode',
                  controller: controller.textControllers['businessPostcode']!,
                  icon: Icons.local_post_office_outlined,
                  keyboardType: TextInputType.number,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  label: 'Country',
                  hint: 'New Zealand',
                  controller: controller.textControllers['businessCountry']!,
                  icon: Icons.public_outlined,
                ),
              ),
            ],
          ),

          SizedBox(height: 32),

          // Mailing Address Section
          _buildSectionHeader('Mailing Address', Icons.mail),

          Obx(
            () => CheckboxListTile(
              title: Text('Same as business address'),
              subtitle: Text(
                'Check this if your mailing address is the same as your business address',
              ),
              value:
                  controller.merchantData.value.mailingAddressSameAsBusiness ??
                  false,
              onChanged: (value) {
                controller.merchantData.value.mailingAddressSameAsBusiness =
                    value;
                if (value == true) {
                  _copyBusinessToMailingAddress();
                }
                controller.merchantData.refresh();
              },
              activeColor: Colors.blue,
              contentPadding: EdgeInsets.zero,
            ),
          ),

          SizedBox(height: 16),

          // Only show mailing address fields if not same as business
          Obx(() {
            final isSameAddress =
                controller.merchantData.value.mailingAddressSameAsBusiness ??
                false;

            if (isSameAddress) {
              return Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Mailing address will be the same as your business address.',
                        style: TextStyle(color: Colors.green[700]),
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                _buildTextField(
                  label: 'Mailing Street Address',
                  hint: 'Enter mailing street address',
                  controller: controller.textControllers['mailingAddress']!,
                  icon: Icons.location_on_outlined,
                ),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildTextField(
                        label: 'Mailing Suburb',
                        hint: 'Enter suburb',
                        controller:
                            controller.textControllers['mailingSuburb']!,
                        icon: Icons.location_city_outlined,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: _buildDropdownField(
                        label: 'State',
                        hint: 'State',
                        value: controller.merchantData.value.mailingState,
                        items: [
                          'NSW',
                          'VIC',
                          'QLD',
                          'WA',
                          'SA',
                          'TAS',
                          'ACT',
                          'NT',
                        ],
                        onChanged: (value) {
                          controller.merchantData.value.mailingState = value;
                          controller.merchantData.refresh();
                        },
                        icon: Icons.map_outlined,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        label: 'Mailing Postcode',
                        hint: 'Enter postcode',
                        controller:
                            controller.textControllers['mailingPostcode']!,
                        icon: Icons.local_post_office_outlined,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        label: 'Mailing Country',
                        hint: 'New Zealand',
                        controller:
                            controller.textControllers['mailingCountry']!,
                        icon: Icons.public_outlined,
                      ),
                    ),
                  ],
                ),
              ],
            );
          }),

          SizedBox(height: 24),
        ],
      ),
    );
  }

  void _copyBusinessToMailingAddress() {
    final data = controller.merchantData.value;

    data.mailingAddress = data.businessAddress;
    data.mailingSuburb = data.businessSuburb;
    data.mailingState = data.businessState;
    data.mailingPostcode = data.businessPostcode;
    data.mailingCountry = data.businessCountry;

    controller.textControllers['mailingAddress']?.text =
        data.mailingAddress ?? '';
    controller.textControllers['mailingSuburb']?.text =
        data.mailingSuburb ?? '';
    controller.textControllers['mailingPostcode']?.text =
        data.mailingPostcode ?? '';
    controller.textControllers['mailingCountry']?.text =
        data.mailingCountry ?? '';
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
}
