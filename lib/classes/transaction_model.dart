import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String? id;
  final String? terminalId;
  final DateTime? dateTime;
  final String? transactionType;
  final String? amount;
  final String? surcharge;
  final String? cardNumber;
  final String? cardType;
  final String? status;
  final String? responseCode;
  final String? responseText;
  final Map<String, dynamic>? transactionData;
  final Map<String, dynamic>? response;
  final String? txnType;
  final String? lszApprovalCode;
  final String? lszSTAN;
  final String? authorizationExpiryDate;

  TransactionModel({
    this.id,
    this.terminalId,
    this.dateTime,
    this.transactionType,
    this.amount,
    this.surcharge,
    this.cardNumber,
    this.cardType,
    this.status,
    this.responseCode,
    this.responseText,
    this.transactionData,
    this.response,
    this.txnType,
    this.lszApprovalCode,
    this.lszSTAN,
    this.authorizationExpiryDate,
  });

  // (WIP) Converts Firestore document to TransactionModel with complex nested data extraction and fallback logic
  /// Convert Firestore document to `TransactionModel`
  factory TransactionModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>? ?? {};

    // Extract terminal ID from document path: Terminals/{terminalId}/Transactions/{transactionId}
    String? terminalId;
    try {
      terminalId = doc.reference.parent.parent?.id;
    } catch (e) {
      terminalId = null;
    }

    // Handle dateTime timestamp conversion safely
    DateTime? dateTimeValue;
    try {
      if (data['dateTime'] != null) {
        if (data['dateTime'] is Timestamp) {
          dateTimeValue = (data['dateTime'] as Timestamp).toDate();
        } else if (data['dateTime'] is DateTime) {
          dateTimeValue = data['dateTime'] as DateTime;
        }
      }
    } catch (e) {
      dateTimeValue = null;
    }

    // Extract transaction details from nested structure if available
    Map<String, dynamic>? transaction = data['Transaction'];

    // (WIP) Extracts transaction amount with fallback chain for declined/approved transactions
    // Extract amount with fallback chain for declined transactions
    String extractAmount() {
      // Try lAuthorizedTotal first (for approved transactions)
      final authorizedTotal = transaction?['lAuthorizedTotal']?.toString();
      if (authorizedTotal != null && authorizedTotal != '0') {
        return authorizedTotal;
      }

      // Try lTotalAmount (might contain requested amount even if declined)
      final totalAmount = transaction?['lTotalAmount']?.toString();
      if (totalAmount != null && totalAmount != '0') {
        return totalAmount;
      }

      // Try root-level amount field
      final rootAmount = data['amount']?.toString();
      if (rootAmount != null && rootAmount != '0') {
        return rootAmount;
      }

      // Try lAmount field
      final lAmount = transaction?['lAmount']?.toString();
      if (lAmount != null && lAmount != '0') {
        return lAmount;
      }

      // Last resort: return lAuthorizedTotal even if it's 0
      return authorizedTotal ?? '0';
    }

    return TransactionModel(
      id: doc.id,
      terminalId: terminalId,
      dateTime: dateTimeValue,
      transactionType:
          transaction?['iAccountType']?.toString() ??
          // transaction?['transactionType']?.toString() ??
          'Unknown',
      amount: extractAmount(),
      surcharge: transaction?['lServiceFees']?.toString() ?? '0',
      cardNumber:
          transaction?['szMaskedCardNumber']?.toString() ??
          // transaction?['cardNumber']?.toString() ??
          'Unknown',
      cardType:
          transaction?['lszCardLogo']?.toString() ??
          // transaction?['cardType']?.toString() ??
          'Unknown',
      status:
          transaction?['Success']?.toString() ??
          // transaction?['status']?.toString() ??
          data['status']?.toString() ??
          'Unknown',
      responseCode:
          transaction?['ReceiptType']?.toString() ??
          // transaction?['responseCode']?.toString() ??
          'Unknown',
      responseText:
          transaction?['szQRCode']?.toString() ??
          // transaction?['responseText']?.toString() ??
          'Unknown',
      transactionData: transaction,
      response: data,
      txnType: transaction?['TxnType']?.toString() ?? 'Unknown',
      lszApprovalCode: transaction?['lszApprovalCode']?.toString() ?? 'Unknown',
      lszSTAN: transaction?['lszSTAN']?.toString() ?? 'Unknown',
      authorizationExpiryDate:
          transaction?['AuthorizationExpiryDate']?.toString() ?? 'Unknown',
    );
  }

  // (WIP) Converts TransactionModel to Firestore-compatible map for database storage
  /// Convert `TransactionModel` to Firestore format
  Map<String, dynamic> toFirestore() {
    return {
      'dateTime': dateTime,
      'transactionType': transactionType,
      'amount': amount,
      'surcharge': surcharge,
      'cardNumber': cardNumber,
      'cardType': cardType,
      'status': status,
      'responseCode': responseCode,
      'responseText': responseText,
      'transactionData': transactionData,
      'response': response,
      'txnType': txnType,
      'lszApprovalCode': lszApprovalCode,
      'lszSTAN': lszSTAN,
      'authorizationExpiryDate': authorizationExpiryDate,
      // Note: terminalId is derived from document path, not stored in document
    };
  }

  /// Get formatted amount for display
  String get formattedAmount {
    try {
      if (amount != null && amount!.isNotEmpty) {
        final cents = int.tryParse(amount!) ?? 0;
        final dollars = cents / 100;
        return '\$${dollars.toStringAsFixed(2)}';
      }
    } catch (e) {
      // Fallback for any parsing errors
    }
    return '\$0.00';
  }

  /// Get formatted surcharge for display
  String get formattedSurcharge {
    try {
      if (surcharge != null && surcharge!.isNotEmpty) {
        final cents = int.tryParse(surcharge!) ?? 0;
        final dollars = cents / 100;
        return '\$${dollars.toStringAsFixed(2)}';
      }
    } catch (e) {
      // Fallback for any parsing errors
    }
    return '\$0.00';
  }

  /// Get status color for UI
  String get statusColor {
    if (status == '1' ||
        status?.toLowerCase() == 'approved' ||
        status?.toLowerCase() == 'success') {
      return 'success';
    } else if (status == '0' || status?.toLowerCase() == 'declined') {
      return 'error';
    } else {
      return 'warning';
    }
  }

  /// Get masked card number for display
  String get maskedCardNumber {
    if (cardNumber != null && cardNumber!.length > 4) {
      return '**** **** **** ${cardNumber!.substring(cardNumber!.length - 4)}';
    }
    return cardNumber ?? 'Unknown';
  }

  /// Get human-readable status text
  String get statusText {
    if (status == '1' ||
        status?.toLowerCase() == 'approved' ||
        status?.toLowerCase() == 'success') {
      return 'Accepted';
    } else if (status == '0' || status?.toLowerCase() == 'declined') {
      return 'Declined';
    } else {
      return 'Pending';
    }
  }

  /// Get response/status message from transaction data
  String get statusMessage {
    // Try to get response text from various possible fields
    if (transactionData != null) {
      // Check for lszResponseText first
      final lszResponseText = transactionData!['lszResponseText']?.toString();
      if (lszResponseText != null &&
          lszResponseText.isNotEmpty &&
          lszResponseText != 'Unknown') {
        return lszResponseText;
      }

      // Check for ResponseText
      final responseTextAlt = transactionData!['ResponseText']?.toString();
      if (responseTextAlt != null &&
          responseTextAlt.isNotEmpty &&
          responseTextAlt != 'Unknown') {
        return responseTextAlt;
      }

      // Check for szResponseText
      final szResponseText = transactionData!['szResponseText']?.toString();
      if (szResponseText != null &&
          szResponseText.isNotEmpty &&
          szResponseText != 'Unknown') {
        return szResponseText;
      }
    }

    // Fallback to generic status message
    if (status == '1' ||
        status?.toLowerCase() == 'approved' ||
        status?.toLowerCase() == 'success') {
      return 'Transaction Approved';
    } else if (status == '0' || status?.toLowerCase() == 'declined') {
      return 'Transaction Declined';
    } else {
      return 'Status Unknown';
    }
  }
}
