import 'package:anywhereservice/classes/user.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/merchant_approval_controller.dart';

class MerchantApprovalView extends GetView<MerchantApprovalController> {
  const MerchantApprovalView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Merchant Approvals'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        return DefaultTabController(
          length: 2,
          child: Column(
            children: [
              TabBar(
                tabs: [
                  Tab(
                    icon: Icon(Icons.access_time),
                    text: 'Pending (${controller.pendingMerchants.length})',
                  ),
                  Tab(
                    icon: Icon(Icons.check_circle_outline),
                    text: 'Approved (${controller.approvedMerchants.length})',
                  ),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildPendingMerchantsList(),
                    _buildApprovedMerchantsList(),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPendingMerchantsList() {
    return Obx(() {
      if (controller.pendingMerchants.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_outline, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No pending merchant registrations',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.loadData,
        child: ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: controller.pendingMerchants.length,
          itemBuilder: (context, index) {
            final merchant = controller.pendingMerchants[index];
            return _buildPendingMerchantCard(merchant);
          },
        ),
      );
    });
  }

  Widget _buildPendingMerchantCard(UserModel merchant) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.business, color: Colors.orange),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    merchant.displayName ?? 'Unknown Business',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'PENDING',
                    style: TextStyle(
                      color: Colors.orange.shade900,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.email, size: 16, color: Colors.grey),
                SizedBox(width: 8),
                Text(
                  merchant.email ?? 'No email',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.event, size: 16, color: Colors.grey),
                SizedBox(width: 8),
                Text(
                  'Registered: ${merchant.createdAt != null ? _formatDate(merchant.createdAt!.toDate()) : 'Unknown'}',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () => controller.rejectMerchant(merchant.id!),
                  icon: Icon(Icons.close, size: 16),
                  label: Text('Reject'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                ),
                SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => controller.showApprovalDialog(merchant),
                  icon: Icon(Icons.check, size: 16),
                  label: Text('Approve & Assign'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApprovedMerchantsList() {
    return Obx(() {
      if (controller.approvedMerchants.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.groups, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No approved merchants yet',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.loadData,
        child: ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: controller.approvedMerchants.length,
          itemBuilder: (context, index) {
            final merchant = controller.approvedMerchants[index];
            return _buildApprovedMerchantCard(merchant);
          },
        ),
      );
    });
  }

  Widget _buildApprovedMerchantCard(UserModel merchant) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.business, color: Colors.green),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    merchant.displayName ?? 'Unknown Business',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'APPROVED',
                    style: TextStyle(
                      color: Colors.green.shade900,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.email, size: 16, color: Colors.grey),
                SizedBox(width: 8),
                Text(
                  merchant.email ?? 'No email',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.work, size: 16, color: Colors.grey),
                SizedBox(width: 8),
                Text(
                  'Provider: ${controller.getProviderName(merchant.providerId)}',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.event, size: 16, color: Colors.grey),
                SizedBox(width: 8),
                Text(
                  'Registered: ${merchant.createdAt != null ? _formatDate(merchant.createdAt!.toDate()) : 'Unknown'}',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () =>
                      controller.showChangeProviderDialog(merchant),
                  icon: Icon(Icons.refresh, size: 16),
                  label: Text('Change Provider'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.blue),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
