import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/providers_page_controller.dart';

class ProvidersPageView extends GetView<ProvidersPageController> {
  const ProvidersPageView({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      // height: double.infinity,
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 5,
            blurRadius: 7,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Obx(
        () => Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: controller.formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: controller.musterCompany,
                  decoration: InputDecoration(labelText: 'Muster Company'),
                ),
                // TextFormField(
                //   controller: controller.musterPass,
                //   decoration: InputDecoration(labelText: 'Muster Passwword'),
                // ),
                SwitchListTile(
                  title: Text('Has RKI'),
                  activeThumbColor: Colors.blue,
                  value: controller.hasRKI.value,
                  onChanged: (bool value) {
                    controller.hasRKI.value = value;
                  },
                ),
                SwitchListTile(
                  title: Text('Active'),
                  activeThumbColor: Colors.blue,
                  value: controller.active.value,
                  onChanged: (bool value) {
                    controller.active.value = value;
                  },
                ),
                // TextFormField(
                //   controller: controller.keyController,
                //   decoration: InputDecoration(labelText: 'Add Key'),
                // ),
                // IconButton(
                //   icon: Icon(Icons.add),
                //   onPressed: controller.addKey,
                // ),
                // SizedBox(height: 16),
                // Text('Keys: ${controller.keys.join(', ')}'),
                SizedBox(height: 16),
                ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(Colors.blue),
                  ),
                  onPressed: controller.createProvider,
                  child: Text(
                    'Create Provider',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
