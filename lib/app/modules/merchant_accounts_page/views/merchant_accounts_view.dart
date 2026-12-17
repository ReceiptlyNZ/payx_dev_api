import 'package:anywhereservice/classes/user.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/merchant_accounts_controller.dart';

class MerchantAccountsView extends GetView<MerchantAccountsController> {
  const MerchantAccountsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Merchant Accounts'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: () => controller.showCreateMerchantDialog(),
      //   icon: Icon(Icons.add),
      //   label: Text('Create Merchant'),
      //   backgroundColor: Colors.blue,
      //   foregroundColor: Colors.white,
      // ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            _buildFilterBar(),
            Expanded(child: _buildMerchantsList()),
          ],
        );
      }),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by name or email...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (value) => controller.searchQuery.value = value,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedProviderFilter.value.isEmpty
                    ? null
                    : controller.selectedProviderFilter.value,
                decoration: InputDecoration(
                  labelText: 'Filter by Provider',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                items: [
                  DropdownMenuItem<String>(
                    value: '',
                    child: Text('All Providers'),
                  ),
                  ...controller.providers.map((provider) {
                    return DropdownMenuItem<String>(
                      value: provider.id,
                      child: Text(provider.companyName ?? 'Unknown'),
                    );
                  }),
                ],
                onChanged: (value) {
                  controller.selectedProviderFilter.value = value ?? '';
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMerchantsList() {
    return Obx(() {
      final filteredMerchants = controller.filteredMerchants;

      if (filteredMerchants.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.groups, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                controller.merchants.isEmpty
                    ? 'No merchant accounts yet'
                    : 'No merchants match your filters',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              if (controller.merchants.isEmpty) ...[
                SizedBox(height: 8),
                Text(
                  'Click the + button to create your first merchant',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              ],
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.loadData,
        child: ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: filteredMerchants.length,
          itemBuilder: (context, index) {
            final merchant = filteredMerchants[index];
            return _buildMerchantCard(merchant);
          },
        ),
      );
    });
  }

  Widget _buildMerchantCard(UserModel merchant) {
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
                Icon(Icons.business, color: Colors.blue),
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
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'MERCHANT',
                    style: TextStyle(
                      color: Colors.blue.shade900,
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
                Expanded(
                  child: Text(
                    merchant.email ?? 'No email',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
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
                  'Created: ${merchant.createdAt != null ? _formatDate(merchant.createdAt!.toDate()) : 'Unknown'}',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
            SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => controller.showEditMerchantDialog(merchant),
                  icon: Icon(Icons.edit, size: 16),
                  label: Text('Edit'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.blue),
                ),
                // OutlinedButton.icon(
                //   onPressed: () => controller.resendPasswordInvite(merchant),
                //   icon: Icon(Icons.email, size: 16),
                //   label: Text('Resend Invite'),
                //   style: OutlinedButton.styleFrom(
                //     foregroundColor: Colors.green,
                //   ),
                // ),
                OutlinedButton.icon(
                  onPressed: () =>
                      controller.showDeleteMerchantDialog(merchant),
                  icon: Icon(Icons.delete_outline, size: 16),
                  label: Text('Delete'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }
}
