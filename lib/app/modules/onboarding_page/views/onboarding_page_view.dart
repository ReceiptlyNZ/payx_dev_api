// import 'dart:io';

// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:get/get.dart';

// import '../controllers/onboarding_page_controller.dart';

// class OnboardingPageView extends GetView<OnboardingPageController> {
//   const OnboardingPageView({super.key});
//   @override
//   Widget build(BuildContext context) {
//     final orange =
//         Colors.blue; // Replace with your CustomTheme.accent if needed

//     return Stack(
//       children: [
//         Scrollbar(
//           thumbVisibility: true, // Always show scrollbar for clarity
//           child: SingleChildScrollView(
//             padding: EdgeInsets.all(16.0),
//             child: Center(
//               child: Container(
//                 constraints: BoxConstraints(maxWidth: 500),
//                 child: Row(children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         buildTextField("Trading Name",
//                             (val) => controller.tradingName!.value = val,
//                             accent: orange),
//                         buildTextField("Legal Name",
//                             (val) => controller.legalName!.value = val,
//                             accent: orange),
//                         buildTextField("NZBN Number",
//                             (val) => controller.nzbn!.value = val,
//                             accent: orange),
//                         buildTextField("GST Number",
//                             (val) => controller.gstNumber!.value = val,
//                             accent: orange),
//                         buildTextField("Business Description",
//                             (val) => controller.businessDesc!.value = val,
//                             accent: orange),
//                         buildTextField("Billing Email",
//                             (val) => controller.email!.value = val,
//                             keyboard: TextInputType.emailAddress,
//                             accent: orange),
//                         const SizedBox(height: 12),
//                         Text("Business Address",
//                             style: TextStyle(
//                               fontWeight: FontWeight.bold,
//                             )),
//                         TextField(
//                           controller: controller.controller,
//                           keyboardType: TextInputType.text,
//                           decoration: InputDecoration(
//                             labelText: "Search Address",
//                             labelStyle: TextStyle(color: orange, fontSize: 14),
//                             border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(8)),
//                             focusedBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: orange, width: 2),
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             contentPadding: const EdgeInsets.symmetric(
//                                 horizontal: 12, vertical: 8),
//                           ),
//                           style: TextStyle(fontSize: 14, color: Colors.black87),
//                           onChanged: controller.onSearchChanged,
//                         ),
//                         const SizedBox(height: 10),
//                         ListView.builder(
//                           shrinkWrap: true,
//                           itemCount: controller.suggestionsList.length,
//                           itemBuilder: (context, index) {
//                             final suggestion =
//                                 controller.suggestionsList[index];
//                             return Padding(
//                               padding: const EdgeInsets.all(2),
//                               child: ElevatedButton(
//                                 style: ElevatedButton.styleFrom(
//                                   // backgroundColor: CustomTheme.primaryColor,
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(8.0),
//                                   ),
//                                 ),
//                                 onPressed: () async {
//                                   controller.onSuggestionSelected(suggestion);

//                                   controller.controller.text =
//                                       suggestion['formatted_address'] ?? '';

//                                   // Safely build the street address
//                                   final streetNumber =
//                                       suggestion['streetNumber'] ?? '';
//                                   final streetName =
//                                       suggestion['streetName'] ?? '';
//                                   final streetAddress =
//                                       (streetNumber + ' ' + streetName).trim();

//                                   controller.street.value = streetAddress;
//                                   controller.suburb.value =
//                                       suggestion['suburb'] ?? '';
//                                   controller.city.value =
//                                       suggestion['city'] ?? '';
//                                   controller.postcode.value =
//                                       suggestion['postcode'] ?? '';

//                                   // If you use TextEditingControllers for these fields, update them too:
//                                   if (controller.streetController != null) {
//                                     controller.streetController.text =
//                                         streetAddress;
//                                   }
//                                   if (controller.suburbController != null) {
//                                     controller.suburbController.text =
//                                         suggestion['suburb'] ?? '';
//                                   }
//                                   if (controller.cityController != null) {
//                                     controller.cityController.text =
//                                         suggestion['city'] ?? '';
//                                   }
//                                   if (controller.postcodeController != null) {
//                                     controller.postcodeController.text =
//                                         suggestion['postcode'] ?? '';
//                                   }

//                                   controller.suggestionsList.value = [];
//                                 },
//                                 child: AutoSizeText(
//                                   suggestion['formatted_address'] ?? '',
//                                   // style: TextStyle(
//                                   //   color: CustomTheme().getLuminanceColor(
//                                   //     CustomTheme.primaryColor,
//                                   //   ),
//                                   // ),
//                                   // useAutoSizeText: true,
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                         buildTextField("Street Address",
//                             (val) => controller.street!.value = val,
//                             accent: orange,
//                             controller: controller.streetController),
//                         buildTextField(
//                             "Suburb", (val) => controller.suburb!.value = val,
//                             accent: orange,
//                             controller: controller.suburbController),
//                         buildTextField(
//                             "City", (val) => controller.city!.value = val,
//                             accent: orange,
//                             controller: controller.cityController),
//                         buildTextField("Postcode",
//                             (val) => controller.postcode!.value = val,
//                             keyboard: TextInputType.number,
//                             accent: orange,
//                             controller: controller.postcodeController),
//                         const SizedBox(height: 12),
//                         Text("Primary Contact",
//                             style: TextStyle(
//                               fontWeight: FontWeight.bold,
//                             )),
//                         buildTextField("First Name",
//                             (val) => controller.contactFirstName!.value = val,
//                             accent: orange),
//                         buildTextField("Last Name",
//                             (val) => controller.contactLastName!.value = val,
//                             accent: orange),
//                         buildTextField("Phone Number",
//                             (val) => controller.phoneNumber!.value = val,
//                             keyboard: TextInputType.phone, accent: orange),
//                         const SizedBox(height: 12),
//                         Text("Account Details",
//                             style: TextStyle(
//                               fontWeight: FontWeight.bold,
//                             )),
//                         buildTextField("Account Holder Name",
//                             (val) => controller.accountHolder!.value = val,
//                             accent: orange),
//                         buildTextField("Bank Account Number",
//                             (val) => controller.bankAccount!.value = val,
//                             keyboard: TextInputType.number, accent: orange),
//                         const SizedBox(height: 12),
//                         Text("Transaction Info",
//                             style: TextStyle(
//                               fontWeight: FontWeight.bold,
//                             )),
//                         buildTextField(
//                             "Average Transaction Value",
//                             (val) =>
//                                 controller.avgTransactionValue!.value = val,
//                             keyboard: TextInputType.number,
//                             accent: orange),
//                         buildTextField(
//                             "Monthly Transaction Value",
//                             (val) =>
//                                 controller.monthlyTransactionValue!.value = val,
//                             keyboard: TextInputType.number,
//                             accent: orange),
//                         const SizedBox(height: 16),
//                         Text("Upload Documents",
//                             style: TextStyle(
//                               fontWeight: FontWeight.bold,
//                             )),
//                         // buildFilePickerField(
//                         //   context,
//                         //   label: "Proof of Address",
//                         //   onFilePicked: (file) =>
//                         //       controller.proofOfAddress!.value = file,
//                         //   accent: orange,
//                         // ),
//                         // buildFilePickerField(
//                         //   context,
//                         //   label: "Proof of Bank Account",
//                         //   onFilePicked: (file) =>
//                         //       controller.proofOfBank!.value = file,
//                         //   accent: orange,
//                         // ),
//                         // buildFilePickerField(
//                         //   context,
//                         //   label: "ID Front (Passport or Driving Licence)",
//                         //   onFilePicked: (file) =>
//                         //       controller.proofOfIDFront!.value = file,
//                         //   accent: orange,
//                         // ),
//                         // buildFilePickerField(
//                         //   context,
//                         //   label: "ID Back (Passport or Driving Licence)",
//                         //   onFilePicked: (file) =>
//                         //       controller.proofOfIDBack!.value = file,
//                         //   accent: orange,
//                         // ),

//                         const SizedBox(height: 24),
//                         SizedBox(
//                           width: double.infinity,
//                           child: ElevatedButton(
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: orange,
//                               padding: const EdgeInsets.symmetric(vertical: 14),
//                               textStyle: const TextStyle(
//                                   fontSize: 16, fontWeight: FontWeight.bold),
//                             ),
//                             onPressed: () {
//                               if (controller.formKey.currentState!.validate()) {
//                                 controller.formKey.currentState!.save();
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   const SnackBar(
//                                       content: Text('Form submitted')),
//                                 );
//                               }
//                             },
//                             child: const Text(
//                               'Submit',
//                               style: TextStyle(color: Colors.white),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Expanded(
//                     child: Column(children: [
//                       DocumentUploadBox(
//                         label: "Proof of Address",
//                         filePath: controller.proofOfAddress!.value,
//                         onUpload: () async {
//                           FilePickerResult? result =
//                               await FilePicker.platform.pickFiles();
//                           if (result != null &&
//                               result.files.single.path != null) {
//                             controller.proofOfAddress!.value =
//                                 result.files.single.path!;
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(
//                                   content: Text('Proof of Address uploaded')),
//                             );
//                           }
//                         },
//                         onRemove: () {
//                           controller.proofOfAddress!.value = '';
//                         },
//                         accent: orange,
//                       ),
//                       DocumentUploadBox(
//                         label: "Proof of Bank Account",
//                         filePath: controller.proofOfBank!.value,
//                         onUpload: () async {
//                           FilePickerResult? result =
//                               await FilePicker.platform.pickFiles();
//                           if (result != null &&
//                               result.files.single.path != null) {
//                             controller.proofOfBank!.value =
//                                 result.files.single.path!;
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(
//                                   content:
//                                       Text('Proof of Bank Account uploaded')),
//                             );
//                           }
//                         },
//                         onRemove: () {
//                           controller.proofOfBank!.value = '';
//                         },
//                         accent: orange,
//                       ),
//                       DocumentUploadBox(
//                         label: "ID Front (Passport or Driving Licence)",
//                         filePath: controller.proofOfIDFront!.value,
//                         onUpload: () async {
//                           FilePickerResult? result =
//                               await FilePicker.platform.pickFiles();
//                           if (result != null &&
//                               result.files.single.path != null) {
//                             controller.proofOfIDFront!.value =
//                                 result.files.single.path!;
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(content: Text('ID Front uploaded')),
//                             );
//                           }
//                         },
//                         onRemove: () {
//                           controller.proofOfIDFront!.value = '';
//                         },
//                         accent: orange,
//                       ),
//                       DocumentUploadBox(
//                         label: "ID Back (Passport or Driving Licence)",
//                         filePath: controller.proofOfIDBack!.value,
//                         onUpload: () async {
//                           FilePickerResult? result =
//                               await FilePicker.platform.pickFiles();
//                           if (result != null &&
//                               result.files.single.path != null) {
//                             controller.proofOfIDBack!.value =
//                                 result.files.single.path!;
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(content: Text('ID Back uploaded')),
//                             );
//                           }
//                         },
//                         onRemove: () {
//                           controller.proofOfIDBack!.value = '';
//                         },
//                         accent: orange,
//                       ),
//                     ]),
//                   ),
//                 ]),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// Widget buildTextField(
//   String label,
//   Function(String) onSave, {
//   TextInputType keyboard = TextInputType.text,
//   required Color accent,
//   TextEditingController? controller,
// }) {
//   return Padding(
//     padding: const EdgeInsets.symmetric(vertical: 4),
//     child: SizedBox(
//       height: 44,
//       child: TextFormField(
//         controller: controller,
//         keyboardType: keyboard,
//         decoration: InputDecoration(
//           labelText: label,
//           labelStyle: TextStyle(color: accent, fontSize: 14),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//           focusedBorder: OutlineInputBorder(
//             borderSide: BorderSide(color: accent, width: 2),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           contentPadding:
//               const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         ),
//         style: TextStyle(fontSize: 14, color: Colors.black87),
//         onChanged: (value) {
//           onSave(value);
//           // Optionally: controller.saveFormProgress();
//         },
//         validator: (value) =>
//             value == null || value.isEmpty ? 'Required' : null,
//         onSaved: (value) => onSave(value!),
//       ),
//     ),
//   );
// }

// // Widget buildFilePickerField(
// //   BuildContext context, {
// //   required String label,
// //   required Function(String) onFilePicked,
// //   required Color accent,
// // }) {
// //   return Padding(
// //     padding: const EdgeInsets.symmetric(vertical: 4),
// //     child: SizedBox(
// //       height: 44,
// //       child: Row(
// //         children: [
// //           Expanded(
// //             child: Text(
// //               label,
// //               style: TextStyle(fontSize: 14, color: accent),
// //             ),
// //           ),
// //           ElevatedButton.icon(
// //             style: ElevatedButton.styleFrom(
// //               backgroundColor: accent,
// //               minimumSize: const Size(44, 36),
// //               padding: const EdgeInsets.symmetric(horizontal: 12),
// //             ),
// //             icon: const Icon(Icons.upload_file, size: 18, color: Colors.white),
// //             label: const Text("Upload",
// //                 style: TextStyle(fontSize: 13, color: Colors.white)),
// //             onPressed: () async {
// //               FilePickerResult? result = await FilePicker.platform.pickFiles();
// //               if (result != null && result.files.single.path != null) {
// //                 onFilePicked(result.files.single.path!);
// //                 ScaffoldMessenger.of(context).showSnackBar(
// //                   SnackBar(content: Text('$label uploaded')),
// //                 );
// //               }
// //             },
// //           ),
// //         ],
// //       ),
// //     ),
// //   );
// // }

// class DocumentUploadBox extends StatelessWidget {
//   final String label;
//   final String? filePath;
//   final VoidCallback onUpload;
//   final VoidCallback? onRemove;
//   final Color accent;

//   const DocumentUploadBox({
//     super.key,
//     required this.label,
//     required this.filePath,
//     required this.onUpload,
//     this.onRemove,
//     required this.accent,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final isImage = filePath != null &&
//         (filePath!.endsWith('.png') ||
//             filePath!.endsWith('.jpg') ||
//             filePath!.endsWith('.jpeg'));

//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         border: Border.all(color: accent, width: 2),
//         borderRadius: BorderRadius.circular(10),
//         color: Colors.grey[50],
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(label,
//                     style:
//                         TextStyle(fontWeight: FontWeight.bold, color: accent)),
//                 const SizedBox(height: 6),
//                 if (filePath != null)
//                   isImage
//                       ? Image.file(
//                           File(filePath!),
//                           height: 60,
//                           width: 90,
//                           fit: BoxFit.cover,
//                         )
//                       : Text(
//                           filePath!.split('/').last,
//                           style: const TextStyle(
//                               fontSize: 13, color: Colors.black87),
//                         ),
//               ],
//             ),
//           ),
//           if (filePath == null)
//             ElevatedButton.icon(
//               style: ElevatedButton.styleFrom(backgroundColor: accent),
//               icon:
//                   const Icon(Icons.upload_file, color: Colors.white, size: 18),
//               label:
//                   const Text("Upload", style: TextStyle(color: Colors.white)),
//               onPressed: onUpload,
//             )
//           else
//             IconButton(
//               icon: const Icon(Icons.delete, color: Colors.blue),
//               tooltip: "Remove",
//               onPressed: onRemove,
//             ),
//         ],
//       ),
//     );
//   }
// }
