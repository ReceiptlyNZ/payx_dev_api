import 'dart:convert';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;

class ReportsPageController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  RxBool isGenerating = false.obs;
  RxString statusMessage = ''.obs;

  // (WIP) Generates CSV report from all TerminalReports Firestore documents with monthly breakdowns and cost summaries
  /// Generate CSV report for all months from TerminalReports collection
  // Future<void> generateAllMonthsReport() async {
  //   try {
  //     isGenerating.value = true;
  //     statusMessage.value = 'Fetching terminal reports...';

  //     // Fetch all documents from TerminalReports collection
  //     final QuerySnapshot snapshot = await _firestore
  //         .collection('TerminalReports')
  //         .orderBy('year', descending: true)
  //         .orderBy('month', descending: true)
  //         .get();

  //     if (snapshot.docs.isEmpty) {
  //       statusMessage.value = 'No reports found';
  //       Get.snackbar(
  //         'No Data',
  //         'No terminal reports found in the database',
  //         snackPosition: SnackPosition.TOP,
  //       );
  //       return;
  //     }

  //     statusMessage.value = 'Processing ${snapshot.docs.length} reports...';

  //     // Prepare CSV data
  //     List<List<dynamic>> csvData = [];

  //     // Add header row
  //     csvData.add([
  //       'Year',
  //       'Month',
  //       'Month Name',
  //       'Provider',
  //       'Terminal ID',
  //       'Device Name',
  //       'Last Seen',
  //       'Cost (NZD)',
  //       'Generated At',
  //     ]);

  //     double totalCost = 0.0;
  //     int totalTerminals = 0;

  //     // Process each report document
  //     for (var doc in snapshot.docs) {
  //       final data = doc.data() as Map<String, dynamic>;
  //       final int year = data['year'] ?? 0;
  //       final int month = data['month'] ?? 0;
  //       final String monthName = _getMonthName(month);
  //       final Map<String, dynamic> report = data['report'] ?? {};
  //       final Timestamp? generatedAt = data['generatedAt'] as Timestamp?;
  //       final String generatedAtStr = generatedAt != null
  //           ? DateFormat('yyyy-MM-dd HH:mm:ss').format(generatedAt.toDate())
  //           : 'N/A';

  //       // Process each provider in the report
  //       report.forEach((providerName, terminals) {
  //         if (terminals is List) {
  //           for (var terminal in terminals) {
  //             if (terminal is Map) {
  //               final String terminalId = terminal['id'] ?? 'N/A';
  //               final String deviceName = terminal['deviceName'] ?? 'N/A';
  //               final Timestamp? lastSeen = terminal['lastSeen'] as Timestamp?;
  //               final String lastSeenStr = lastSeen != null
  //                   ? DateFormat(
  //                       'yyyy-MM-dd HH:mm:ss',
  //                     ).format(lastSeen.toDate())
  //                   : 'N/A';

  //               const double terminalCost = 2.5;
  //               totalCost += terminalCost;
  //               totalTerminals++;

  //               csvData.add([
  //                 year,
  //                 month,
  //                 monthName,
  //                 providerName,
  //                 terminalId,
  //                 deviceName,
  //                 lastSeenStr,
  //                 terminalCost,
  //                 generatedAtStr,
  //               ]);
  //             }
  //           }
  //         }
  //       });
  //     }

  //     // Add summary rows
  //     csvData.add([]);
  //     csvData.add(['SUMMARY']);
  //     csvData.add(['Total Terminals:', totalTerminals]);
  //     csvData.add(['Total Cost (NZD):', '\$${totalCost.toStringAsFixed(2)}']);

  //     statusMessage.value = 'Generating CSV file...';

  //     // Convert to CSV string
  //     String csvString = const ListToCsvConverter().convert(csvData);

  //     // Create and download the file
  //     final String fileName =
  //         'terminal_report_all_months_${DateFormat('yyyy-MM-dd_HHmmss').format(DateTime.now())}.csv';

  //     // For web platform
  //     final bytes = utf8.encode(csvString);
  //     final blob = html.Blob([bytes]);
  //     final url = html.Url.createObjectUrlFromBlob(blob);
  //     final anchor = html.AnchorElement(href: url)
  //       ..setAttribute('download', fileName)
  //       ..click();
  //     html.Url.revokeObjectUrl(url);

  //     statusMessage.value = 'Report generated successfully!';

  //     Get.snackbar(
  //       'Success',
  //       'Generated report with $totalTerminals terminals. Total cost: \$${totalCost.toStringAsFixed(2)}',
  //       snackPosition: SnackPosition.TOP,
  //       duration: Duration(seconds: 5),
  //     );
  //   } catch (e) {
  //     statusMessage.value = 'Error: $e';
  //     Get.snackbar(
  //       'Error',
  //       'Failed to generate report: $e',
  //       snackPosition: SnackPosition.TOP,
  //     );
  //   } finally {
  //     isGenerating.value = false;
  //   }
  // }

  // (WIP) Converts month number (1-12) to month name string
  /// Get month name from month number
  String _getMonthName(int month) {
    const monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    if (month >= 1 && month <= 12) {
      return monthNames[month - 1];
    }
    return 'Unknown';
  }
}
