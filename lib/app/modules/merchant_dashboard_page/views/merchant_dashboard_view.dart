import 'package:anywhereservice/controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/merchant_dashboard_controller.dart';

class MerchantDashboardView extends GetView<MerchantDashboardController> {
  final ServerController serverController = Get.find<ServerController>();

  MerchantDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.dashboard, size: 20, color: Colors.blue),
            SizedBox(width: 8),
            Text(
              'Merchant Dashboard',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Obx(
              () => Row(
                children: [
                  Icon(Icons.person, size: 20, color: Colors.grey[700]),
                  SizedBox(width: 8),
                  Text(
                    serverController.userAccount.value.displayName ??
                        'Merchant',
                    style: TextStyle(
                      color: Colors.grey[800],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 16),
                  TextButton.icon(
                    onPressed: () => serverController.logout(),
                    icon: Icon(Icons.logout, size: 18),
                    label: Text('Logout'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red[700],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Loading transactions...'),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Cards
              _buildSummaryCards(),
              SizedBox(height: 24),

              // Filters Section
              _buildFiltersSection(),
              SizedBox(height: 24),

              // Transactions Table
              _buildTransactionsTable(),
            ],
          ),
        );
      }),
    );
  }

  /// Build summary cards showing key metrics
  Widget _buildSummaryCards() {
    return Obx(
      () => Row(
        children: [
          Expanded(
            child: _summaryCard(
              'Total Sales',
              '\$${controller.totalSales.toStringAsFixed(2)}',
              Icons.attach_money,
              Colors.green,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: _summaryCard(
              'Transactions',
              '${controller.transactionCount}',
              Icons.show_chart,
              Colors.blue,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: _summaryCard(
              'Success Rate',
              '${controller.successRate.toStringAsFixed(1)}%',
              Icons.check_circle_outline,
              Colors.purple,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: _summaryCard(
              'Terminals',
              '${serverController.terminals.length}',
              Icons.point_of_sale,
              Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Spacer(),
            ],
          ),
          SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[900],
            ),
          ),
          SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        ],
      ),
    );
  }

  /// Build filters section
  Widget _buildFiltersSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.filter_list, size: 20, color: Colors.grey[700]),
              SizedBox(width: 8),
              Text(
                'Filters',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[900],
                ),
              ),
              Spacer(),
              TextButton.icon(
                onPressed: () => controller.refreshTransactions(),
                icon: Icon(Icons.refresh, size: 16),
                label: Text('Refresh'),
                style: TextButton.styleFrom(foregroundColor: Colors.green[700]),
              ),
              SizedBox(width: 8),
              TextButton.icon(
                onPressed: () => controller.resetFilters(),
                icon: Icon(Icons.restart_alt, size: 16),
                label: Text('Reset'),
                style: TextButton.styleFrom(foregroundColor: Colors.grey[700]),
              ),
              SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => controller.exportToCSV(),
                icon: Icon(Icons.download, size: 16),
                label: Text('Export CSV'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              // Date Range Filter
              Obx(
                () => DropdownButton<String>(
                  value: controller.dateFilter.value,
                  items: [
                    DropdownMenuItem(value: 'today', child: Text('Today')),
                    DropdownMenuItem(
                      value: 'yesterday',
                      child: Text('Yesterday'),
                    ),
                    DropdownMenuItem(
                      value: 'this_week',
                      child: Text('This Week'),
                    ),
                    DropdownMenuItem(
                      value: 'last_week',
                      child: Text('Last Week'),
                    ),
                    DropdownMenuItem(
                      value: 'custom',
                      child: Text('Custom Range'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) controller.dateFilter.value = value;
                  },
                ),
              ),

              // Custom Date Range Pickers (shown when 'custom' is selected)
              Obx(() {
                if (controller.dateFilter.value == 'custom') {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Start Date
                      OutlinedButton.icon(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: Get.context!,
                            initialDate:
                                controller.customStartDate.value ??
                                DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            controller.customStartDate.value = date;
                          }
                        },
                        icon: Icon(Icons.event, size: 16),
                        label: Text(
                          controller.customStartDate.value != null
                              ? DateFormat(
                                  'MMM dd, yyyy',
                                ).format(controller.customStartDate.value!)
                              : 'Start Date',
                        ),
                      ),
                      SizedBox(width: 8),
                      Text('to'),
                      SizedBox(width: 8),
                      // End Date
                      OutlinedButton.icon(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: Get.context!,
                            initialDate:
                                controller.customEndDate.value ??
                                DateTime.now(),
                            firstDate:
                                controller.customStartDate.value ??
                                DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            controller.customEndDate.value = date;
                          }
                        },
                        icon: Icon(Icons.event, size: 16),
                        label: Text(
                          controller.customEndDate.value != null
                              ? DateFormat(
                                  'MMM dd, yyyy',
                                ).format(controller.customEndDate.value!)
                              : 'End Date',
                        ),
                      ),
                    ],
                  );
                }
                return SizedBox.shrink();
              }),

              // Status Filter
              Obx(
                () => DropdownButton<String>(
                  value: controller.statusFilter.value,
                  items: [
                    DropdownMenuItem(value: 'All', child: Text('All Statuses')),
                    DropdownMenuItem(
                      value: 'Approved',
                      child: Text('Approved'),
                    ),
                    DropdownMenuItem(
                      value: 'Declined',
                      child: Text('Declined'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) controller.statusFilter.value = value;
                  },
                  // decoration: InputDecoration(
                  //   labelText: 'Status',
                  //   border: OutlineInputBorder(),
                  //   contentPadding: EdgeInsets.symmetric(
                  //     horizontal: 12,
                  //     vertical: 8,
                  //   ),
                  // ),
                ),
              ),

              // Terminal Filter
              Obx(
                () => DropdownButton<String>(
                  value: controller.terminalFilter.value,
                  items: [
                    DropdownMenuItem(
                      value: 'All',
                      child: Text('All Terminals'),
                    ),
                    ...serverController.terminals.map((terminal) {
                      return DropdownMenuItem(
                        value: terminal.id,
                        child: Text(
                          terminal.deviceName ?? terminal.id ?? 'Unknown',
                        ),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    if (value != null) controller.terminalFilter.value = value;
                  },
                ),
              ),

              // Search Box
              SizedBox(
                width: 300,
                child: TextField(
                  onChanged: (value) => controller.searchQuery.value = value,
                  decoration: InputDecoration(
                    labelText: 'Search',
                    hintText: 'Card number, approval code...',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search, size: 18),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build transactions table
  Widget _buildTransactionsTable() {
    return Obx(() {
      if (controller.filteredTransactions.isEmpty) {
        return Container(
          padding: EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.inbox, size: 48, color: Colors.grey[400]),
                SizedBox(height: 16),
                Text(
                  'No transactions found',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Try adjusting your filters or check back later',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
        );
      }

      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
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
            // Table Header
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Row(
                children: [
                  Icon(Icons.list, size: 20, color: Colors.grey[700]),
                  SizedBox(width: 8),
                  Text(
                    'Transaction History (${controller.filteredTransactions.length})',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[900],
                    ),
                  ),
                ],
              ),
            ),

            // Table Content
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Time')),
                  DataColumn(label: Text('Amount')),
                  DataColumn(label: Text('Card Type')),
                  DataColumn(label: Text('Card Number')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Status Message')),
                  DataColumn(label: Text('Approval Code')),
                  DataColumn(label: Text('Type')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: controller.filteredTransactions.map((transaction) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          transaction.dateTime != null
                              ? DateFormat(
                                  'MMM dd, yyyy',
                                ).format(transaction.dateTime!)
                              : '-',
                        ),
                      ),
                      DataCell(
                        Text(
                          transaction.dateTime != null
                              ? DateFormat(
                                  'HH:mm:ss',
                                ).format(transaction.dateTime!)
                              : '-',
                        ),
                      ),
                      DataCell(
                        Text(
                          transaction.formattedAmount,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.green[700],
                          ),
                        ),
                      ),
                      DataCell(Text(transaction.cardType ?? '-')),
                      DataCell(Text(transaction.cardNumber ?? '-')),
                      DataCell(_buildStatusBadge(transaction.statusText)),
                      DataCell(
                        Text(
                          transaction.statusMessage,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                      DataCell(Text(transaction.lszApprovalCode ?? '-')),
                      DataCell(Text(transaction.transactionType ?? '-')),
                      DataCell(
                        IconButton(
                          icon: Icon(
                            Icons.description,
                            size: 18,
                            color: Colors.blue,
                          ),
                          tooltip: 'View Receipt',
                          onPressed: () => controller.viewReceipt(transaction),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;

    switch (status.toLowerCase()) {
      case 'accepted':
      case 'approved':
        bgColor = Colors.green[100]!;
        textColor = Colors.green[800]!;
        break;
      case 'declined':
        bgColor = Colors.red[100]!;
        textColor = Colors.red[800]!;
        break;
      default:
        bgColor = Colors.grey[200]!;
        textColor = Colors.grey[800]!;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
