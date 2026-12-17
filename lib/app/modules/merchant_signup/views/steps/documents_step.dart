import 'dart:html' show AnchorElement;
import 'package:anywhereservice/app/modules/merchant_signup/controllers/merchant_signup_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DocumentsStep extends GetView<MerchantSignupController> {
  const DocumentsStep({super.key});

  final Map<String, Map<String, dynamic>> requiredDocuments = const {
    'business_registration': {
      'title': 'Business Registration',
      'description': 'Certificate of incorporation or business registration',
      'required': true,
      'icon': Icons.business_center,
    },
    'tax_file_number': {
      'title': 'Tax File Number',
      'description': 'TFN certificate or business activity statement',
      'required': true,
      'icon': Icons.receipt_long,
    },
    'bank_statement': {
      'title': 'Bank Statement',
      'description': 'Recent bank statement (last 3 months)',
      'required': true,
      'icon': Icons.account_balance,
    },
    'identification': {
      'title': 'Director/Owner ID',
      'description': 'Driver\'s license or passport of business owner/director',
      'required': true,
      'icon': Icons.badge,
    },
    'insurance_certificate': {
      'title': 'Insurance Certificate',
      'description': 'Public liability or professional indemnity insurance',
      'required': false,
      'icon': Icons.security,
    },
    'trade_license': {
      'title': 'Trade License',
      'description': 'Professional or trade license (if applicable)',
      'required': false,
      'icon': Icons.work,
    },
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Document Upload',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Please upload the required documents to complete your application.',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          SizedBox(height: 32),

          // Upload Guidelines
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue),
                    SizedBox(width: 12),
                    Text(
                      'Upload Guidelines',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  '• Accepted formats: PDF, DOC, DOCX, JPG, PNG\n'
                  '• Maximum file size: 10MB per document\n'
                  '• Documents should be clear and legible\n'
                  '• All documents are stored securely and encrypted',
                  style: TextStyle(color: Colors.blue[600], fontSize: 14),
                ),
              ],
            ),
          ),

          SizedBox(height: 32),

          // Document Upload Cards
          Obx(
            () => Column(
              children: requiredDocuments.entries.map((entry) {
                final documentType = entry.key;
                final documentInfo = entry.value;
                final isUploaded = controller.uploadedDocuments.containsKey(
                  documentType,
                );

                return _buildDocumentCard(
                  documentType: documentType,
                  title: documentInfo['title'],
                  description: documentInfo['description'],
                  isRequired: documentInfo['required'],
                  icon: documentInfo['icon'],
                  isUploaded: isUploaded,
                );
              }).toList(),
            ),
          ),

          SizedBox(height: 32),

          // Storage Info
          Obx(() {
            final documentCount = controller.uploadedDocuments.length;
            final requiredCount = requiredDocuments.values
                .where((doc) => doc['required'])
                .length;

            return Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: documentCount >= requiredCount
                    ? Colors.green.withOpacity(0.1)
                    : Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: documentCount >= requiredCount
                      ? Colors.green.withOpacity(0.3)
                      : Colors.orange.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    documentCount >= requiredCount
                        ? Icons.check_circle
                        : Icons.warning,
                    color: documentCount >= requiredCount
                        ? Colors.green
                        : Colors.orange,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          documentCount >= requiredCount
                              ? 'All Required Documents Uploaded'
                              : 'Missing Required Documents',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: documentCount >= requiredCount
                                ? Colors.green[700]
                                : Colors.orange[700],
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Uploaded: $documentCount of ${requiredDocuments.length} documents '
                          '($requiredCount required)',
                          style: TextStyle(
                            color: documentCount >= requiredCount
                                ? Colors.green[600]
                                : Colors.orange[600],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDocumentCard({
    required String documentType,
    required String title,
    required String description,
    required bool isRequired,
    required IconData icon,
    required bool isUploaded,
  }) {
    final document = controller.uploadedDocuments[documentType];

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUploaded
              ? Colors.green.withOpacity(0.5)
              : isRequired
              ? Colors.blue.withOpacity(0.3)
              : Colors.grey.withOpacity(0.3),
          width: isUploaded ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isUploaded
                        ? Colors.green.withOpacity(0.1)
                        : Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: isUploaded ? Colors.green : Colors.blue,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[800],
                            ),
                          ),
                          if (isRequired) ...[
                            SizedBox(width: 8),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Required',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        description,
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ],
                  ),
                ),
                if (isUploaded) Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
            if (isUploaded) ...[
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.description, color: Colors.green),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            document['fileName'] ?? 'Unknown file',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: Colors.green[700],
                            ),
                          ),
                          Text(
                            _formatFileSize(document['fileSize'] ?? 0),
                            style: TextStyle(
                              color: Colors.green[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          _showDocumentActions(documentType, document),
                      icon: Icon(Icons.more_vert, color: Colors.green),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: controller.isLoading.value
                    ? null
                    : () => controller.uploadDocument(documentType),
                icon: controller.isLoading.value
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(isUploaded ? Icons.refresh : Icons.upload_file),
                label: Text(
                  isUploaded ? 'Replace Document' : 'Upload Document',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isUploaded ? Colors.orange : Colors.blue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDocumentActions(
    String documentType,
    Map<String, dynamic> document,
  ) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              document['fileName'] ?? 'Document',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 24),
            ListTile(
              leading: Icon(Icons.visibility, color: Colors.blue),
              title: Text('Preview Document'),
              onTap: () {
                Get.back();
                _previewDocument(documentType);
              },
            ),
            ListTile(
              leading: Icon(Icons.download, color: Colors.green),
              title: Text('Download Document'),
              onTap: () {
                Get.back();
                _downloadDocument(documentType);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete, color: Colors.blue),
              title: Text('Remove Document'),
              onTap: () {
                Get.back();
                _confirmRemoveDocument(documentType);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _previewDocument(String documentType) {
    final previewUrl = controller.getDocumentPreviewUrl(documentType);
    if (previewUrl != null) {
      Get.dialog(
        Dialog(
          child: SizedBox(
            width: Get.width * 0.8,
            height: Get.height * 0.8,
            child: Column(
              children: [
                AppBar(
                  title: Text('Document Preview'),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  automaticallyImplyLeading: false,
                  actions: [
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: Icon(Icons.close),
                    ),
                  ],
                ),
                Expanded(
                  child: SizedBox(
                    width: double.infinity,
                    child: Image.network(
                      previewUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.error, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text('Cannot preview this document type'),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  void _downloadDocument(String documentType) {
    final previewUrl = controller.getDocumentPreviewUrl(documentType);
    if (previewUrl != null) {
      // Create download link
      final anchor = AnchorElement(href: previewUrl);
      anchor.download = 'document_$documentType';
      anchor.click();
    }
  }

  void _confirmRemoveDocument(String documentType) {
    Get.dialog(
      AlertDialog(
        title: Text('Remove Document'),
        content: Text('Are you sure you want to remove this document?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.removeDocument(documentType);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: Text('Remove', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
