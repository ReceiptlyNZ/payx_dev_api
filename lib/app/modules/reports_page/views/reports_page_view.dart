import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/reports_page_controller.dart';

class ReportsPageView extends GetView<ReportsPageController> {
  const ReportsPageView({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is initialized
    Get.put(ReportsPageController());

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Title
            Row(
              children: [
                Icon(Icons.bar_chart, size: 32, color: Colors.blue),
                SizedBox(width: 12),
                Text(
                  'Terminal Service Reports',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'Generate comprehensive CSV reports for terminal services',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            SizedBox(height: 32),

            // Report Card
            Card(
              elevation: 2,
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.download, color: Colors.blue),
                        SizedBox(width: 12),
                        Text(
                          'All Months Terminal Report',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Text(
                      'This report includes:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8),
                    _buildBulletPoint(
                      'Monthly breakdown of all terminal services',
                    ),
                    _buildBulletPoint('Terminal IDs and serial numbers'),
                    _buildBulletPoint('Provider information'),
                    _buildBulletPoint(
                      'Device details and last seen timestamps',
                    ),
                    _buildBulletPoint(
                      'Cost calculation at \$2.50 per terminal',
                    ),
                    _buildBulletPoint('Total summary with cost breakdown'),
                    SizedBox(height: 24),

                    // Status Message
                    Obx(() {
                      if (controller.statusMessage.value.isNotEmpty) {
                        return Container(
                          padding: EdgeInsets.all(12),
                          margin: EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.blue.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 18,
                                color: Colors.blue,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: SelectableText(
                                  controller.statusMessage.value,
                                  style: TextStyle(
                                    color: Colors.blue[900],
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return SizedBox.shrink();
                    }),

                    // Generate Button
                    // Obx(
                    //   () => SizedBox(
                    //     width: double.infinity,
                    //     child: ElevatedButton.icon(
                    //       onPressed: controller.isGenerating.value
                    //           ? null
                    //           : controller.generateAllMonthsReport,
                    //       icon: controller.isGenerating.value
                    //           ? SizedBox(
                    //               width: 20,
                    //               height: 20,
                    //               child: CircularProgressIndicator(
                    //                 strokeWidth: 2,
                    //                 valueColor: AlwaysStoppedAnimation<Color>(
                    //                   Colors.white,
                    //                 ),
                    //               ),
                    //             )
                    //           : Icon(Icons.download),
                    //       label: Text(
                    //         controller.isGenerating.value
                    //             ? 'Generating Report...'
                    //             : 'Generate CSV Report',
                    //         style: TextStyle(fontSize: 16),
                    //       ),
                    //       style: ElevatedButton.styleFrom(
                    //         padding: EdgeInsets.symmetric(vertical: 16),
                    //         backgroundColor: Colors.blue,
                    //         foregroundColor: Colors.white,
                    //         disabledBackgroundColor: Colors.grey,
                    //         shape: RoundedRectangleBorder(
                    //           borderRadius: BorderRadius.circular(8),
                    //         ),
                    //       ),
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 24),

            // Information Card
            Card(
              color: Colors.blue.withOpacity(0.05),
              elevation: 0,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: Colors.orange,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Report Information',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'The CSV file will be automatically downloaded to your default downloads folder. '
                            'Data is sourced from the TerminalReports Firebase collection.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: EdgeInsets.only(left: 8, bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: TextStyle(
              fontSize: 14,
              color: Colors.blue,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }
}
