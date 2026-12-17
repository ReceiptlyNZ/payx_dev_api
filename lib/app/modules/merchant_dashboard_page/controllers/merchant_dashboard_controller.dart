import 'dart:convert';
import 'dart:ui_web' as ui_web;
import 'package:anywhereservice/classes/transaction_model.dart';
import 'package:anywhereservice/controller.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;

class MerchantDashboardController extends GetxController {
  final ServerController serverController = ServerController.instance;

  // Filter controls
  RxString dateFilter =
      'today'.obs; // today, yesterday, this_week, last_week, custom
  Rx<DateTime?> customStartDate = Rx<DateTime?>(null);
  Rx<DateTime?> customEndDate = Rx<DateTime?>(null);
  RxString searchQuery = ''.obs;
  RxString statusFilter = 'All'.obs;
  RxString terminalFilter = 'All'.obs; // Filter by terminal
  RxDouble minAmount = 0.0.obs;
  RxDouble maxAmount = double.infinity.obs;

  // Transactions data
  RxList<TransactionModel> allTransactions = <TransactionModel>[].obs;
  RxList<TransactionModel> filteredTransactions = <TransactionModel>[].obs;

  // Loading state
  RxBool isLoading = true.obs;

  // (WIP) Initializes controller, loads transactions, and sets up reactive filter listeners
  @override
  void onInit() {
    super.onInit();
    loadTransactions();

    // Listen to filter changes
    ever(dateFilter, (_) => applyFilters());
    ever(customStartDate, (_) => applyFilters());
    ever(customEndDate, (_) => applyFilters());
    ever(searchQuery, (_) => applyFilters());
    ever(statusFilter, (_) => applyFilters());
    ever(terminalFilter, (_) => applyFilters());
    ever(minAmount, (_) => applyFilters());
    ever(maxAmount, (_) => applyFilters());
  }

  // (WIP) Loads all transactions from merchant's assigned terminals in Firestore
  /// Load all transactions from merchant's terminals
  Future<void> loadTransactions() async {
    try {
      isLoading.value = true;
      allTransactions.clear();

      // Get all merchant terminals
      final terminals = serverController.terminals;

      if (terminals.isEmpty) {
        logger.d('No terminals found for merchant');
        isLoading.value = false;
        return;
      }

      logger.d('Loading transactions from ${terminals.length} terminals');

      // Load transactions from each terminal
      for (var terminal in terminals) {
        final snapshot = await firebaseFirestore
            .collection('Terminals')
            .doc(terminal.id)
            .collection('Transactions')
            .orderBy('dateTime', descending: true)
            .get();

        final transactions = snapshot.docs
            .map((doc) => TransactionModel.fromFirestore(doc))
            .toList();

        allTransactions.addAll(transactions);
      }

      logger.d('Loaded ${allTransactions.length} total transactions');
      applyFilters();
      isLoading.value = false;
    } catch (e) {
      logger.e('Error loading transactions: $e');
      isLoading.value = false;
    }
  }

  // (WIP) Reloads transactions from Firestore and shows refresh snackbar
  /// Refresh transactions (reload from Firestore)
  Future<void> refreshTransactions() async {
    await loadTransactions();
    Get.snackbar(
      'Refreshed',
      'Transaction data has been updated',
      snackPosition: SnackPosition.BOTTOM,
      duration: Duration(seconds: 2),
    );
  }

  // (WIP) Applies all active filters (date, search, status, terminal, amount) to transactions list
  /// Apply all filters to transactions
  void applyFilters() {
    filteredTransactions.value = allTransactions.where((transaction) {
      // Date filter
      if (!_matchesDateFilter(transaction)) {
        return false;
      }

      // Search filter (card number, approval code, transaction ID)
      if (searchQuery.value.isNotEmpty) {
        final query = searchQuery.value.toLowerCase();
        final matchesSearch =
            (transaction.cardNumber?.toLowerCase().contains(query) ?? false) ||
            (transaction.lszApprovalCode?.toLowerCase().contains(query) ??
                false) ||
            (transaction.id?.toLowerCase().contains(query) ?? false);
        if (!matchesSearch) return false;
      }

      // Status filter
      if (statusFilter.value != 'All') {
        if (transaction.status?.toLowerCase() !=
            statusFilter.value.toLowerCase()) {
          return false;
        }
      }

      // Terminal filter
      if (terminalFilter.value != 'All') {
        if (transaction.terminalId != terminalFilter.value) {
          return false;
        }
      }

      // Amount filter
      final amountCents = int.tryParse(transaction.amount ?? '0') ?? 0;
      final amount = amountCents / 100.0; // Convert cents to dollars
      if (amount < minAmount.value || amount > maxAmount.value) {
        return false;
      }

      return true;
    }).toList();

    // Sort by date descending
    filteredTransactions.sort((a, b) {
      final dateA = a.dateTime ?? DateTime(2000);
      final dateB = b.dateTime ?? DateTime(2000);
      return dateB.compareTo(dateA);
    });
  }

  /// Check if transaction matches date filter
  bool _matchesDateFilter(TransactionModel transaction) {
    if (transaction.dateTime == null) return false;

    final now = DateTime.now();
    final txnDate = transaction.dateTime!;

    switch (dateFilter.value) {
      case 'today':
        final today = DateTime(now.year, now.month, now.day);
        final tomorrow = today.add(Duration(days: 1));
        return txnDate.isAfter(today) && txnDate.isBefore(tomorrow);

      case 'yesterday':
        final yesterday = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(Duration(days: 1));
        final today = DateTime(now.year, now.month, now.day);
        return txnDate.isAfter(yesterday) && txnDate.isBefore(today);

      case 'this_week':
        final startOfWeek = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(Duration(days: now.weekday - 1));
        return txnDate.isAfter(startOfWeek);

      case 'last_week':
        final startOfLastWeek = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(Duration(days: now.weekday + 6));
        final endOfLastWeek = startOfLastWeek.add(Duration(days: 7));
        return txnDate.isAfter(startOfLastWeek) &&
            txnDate.isBefore(endOfLastWeek);

      case 'custom':
        if (customStartDate.value != null &&
            txnDate.isBefore(customStartDate.value!)) {
          return false;
        }
        if (customEndDate.value != null) {
          final endOfDay = DateTime(
            customEndDate.value!.year,
            customEndDate.value!.month,
            customEndDate.value!.day,
            23,
            59,
            59,
          );
          if (txnDate.isAfter(endOfDay)) {
            return false;
          }
        }
        return true;

      default:
        return true;
    }
  }

  /// Open receipt HTML in dialog
  void viewReceipt(TransactionModel transaction) {
    try {
      final receiptData = transaction.transactionData?['ReceiptData'];
      if (receiptData != null && receiptData.toString().isNotEmpty) {
        final htmlContent = receiptData.toString();

        // Show receipt in dialog
        Get.dialog(
          Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              width: 450,
              height: 800,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  // Header with close button
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Receipt',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.open_in_new),
                              tooltip: 'Open in new tab',
                              onPressed: () {
                                final encodedHtml = Uri.encodeComponent(
                                  htmlContent,
                                );
                                final dataUrl =
                                    'data:text/html;charset=utf-8,$encodedHtml';
                                html.window.open(dataUrl, '_blank');
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.close),
                              onPressed: () => Get.back(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Receipt content
                  Expanded(child: _ReceiptViewer(htmlContent: htmlContent)),
                ],
              ),
            ),
          ),
        );
      } else {
        Get.snackbar(
          'No Receipt',
          'Receipt data not available for this transaction',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      logger.e('Error viewing receipt: $e');
      Get.snackbar(
        'Error',
        'Failed to open receipt',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Calculate total sales amount
  double get totalSales {
    return filteredTransactions.fold(0.0, (sum, transaction) {
      final amountCents = int.tryParse(transaction.amount ?? '0') ?? 0;
      return sum + (amountCents / 100.0);
    });
  }

  /// Calculate transaction count
  int get transactionCount => filteredTransactions.length;

  /// Calculate success rate (accepts vs declines)
  double get successRate {
    if (filteredTransactions.isEmpty) return 0.0;

    // Count approved/successful transactions
    final approved = filteredTransactions.where((t) {
      final status = t.status?.toLowerCase();
      return t.status == '1' || status == 'approved' || status == 'success';
    }).length;

    // Count declined transactions
    final declined = filteredTransactions.where((t) {
      final status = t.status?.toLowerCase();
      return t.status == '0' || status == 'declined';
    }).length;

    // Calculate success rate based on completed transactions only
    final completedTransactions = approved + declined;
    if (completedTransactions == 0) return 0.0;

    return (approved / completedTransactions) * 100;
  }

  /// Export transactions to CSV
  void exportToCSV() {
    try {
      final csv = StringBuffer();

      // CSV Header
      csv.writeln(
        'Date,Time,Amount,Surcharge,Card Number,Card Type,Status,Approval Code,Transaction Type',
      );

      // CSV Rows
      for (var transaction in filteredTransactions) {
        final date = transaction.dateTime != null
            ? DateFormat('yyyy-MM-dd').format(transaction.dateTime!)
            : '';
        final time = transaction.dateTime != null
            ? DateFormat('HH:mm:ss').format(transaction.dateTime!)
            : '';
        final amount = transaction.formattedAmount;
        final surcharge = transaction.formattedSurcharge;
        final cardNumber = transaction.cardNumber ?? '';
        final cardType = transaction.cardType ?? '';
        final status = transaction.status ?? '';
        final approvalCode = transaction.lszApprovalCode ?? '';
        final txnType = transaction.transactionType ?? '';

        csv.writeln(
          '$date,$time,$amount,$surcharge,$cardNumber,$cardType,$status,$approvalCode,$txnType',
        );
      }

      // Create download
      final bytes = utf8.encode(csv.toString());
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute(
          'download',
          'transactions_${DateFormat('yyyy-MM-dd').format(DateTime.now())}.csv',
        )
        ..click();
      html.Url.revokeObjectUrl(url);

      Get.snackbar(
        'Success',
        'Transactions exported to CSV',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      logger.e('Error exporting CSV: $e');
      Get.snackbar(
        'Error',
        'Failed to export transactions',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Reset all filters
  void resetFilters() {
    dateFilter.value = 'today';
    customStartDate.value = null;
    customEndDate.value = null;
    searchQuery.value = '';
    statusFilter.value = 'All';
    terminalFilter.value = 'All';
    minAmount.value = 0.0;
    maxAmount.value = double.infinity;
  }
}

/// Widget to display receipt HTML content
class _ReceiptViewer extends StatefulWidget {
  final String htmlContent;

  const _ReceiptViewer({required this.htmlContent});

  @override
  State<_ReceiptViewer> createState() => _ReceiptViewerState();
}

class _ReceiptViewerState extends State<_ReceiptViewer> {
  late final html.IFrameElement _iframeElement;
  final String _viewId =
      'receipt-viewer-${DateTime.now().millisecondsSinceEpoch}';

  @override
  void initState() {
    super.initState();

    // Create iframe element
    _iframeElement = html.IFrameElement()
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%';

    // Register the view
    ui_web.platformViewRegistry.registerViewFactory(
      _viewId,
      (int viewId) => _iframeElement,
    );

    // Set iframe content after a short delay to ensure it's mounted
    Future.delayed(Duration(milliseconds: 100), () {
      _iframeElement.srcdoc = widget.htmlContent;
    });
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewId);
  }
}
