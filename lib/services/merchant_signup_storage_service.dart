import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';
import 'package:anywhereservice/classes/merchant_signup_model.dart';
import 'package:get/get.dart';

class MerchantSignupStorageService extends GetxService {
  static const String _storageKey = 'merchant_signup_form';
  static const String _documentsKey = 'merchant_signup_documents';

  // (WIP) Saves merchant signup form data to browser local storage as JSON
  // Save form data to local storage
  Future<void> saveFormData(MerchantSignupModel model) async {
    try {
      model.lastModified = DateTime.now();
      final jsonString = jsonEncode(model.toJson());
      html.window.localStorage[_storageKey] = jsonString;
      print('Form data saved to local storage');
    } catch (e) {
      print('Error saving form data: $e');
      throw Exception('Failed to save form data locally');
    }
  }

  // (WIP) Loads merchant signup form data from browser local storage and returns MerchantSignupModel
  // Load form data from local storage
  MerchantSignupModel? loadFormData() {
    try {
      final jsonString = html.window.localStorage[_storageKey];
      if (jsonString != null && jsonString.isNotEmpty) {
        final jsonData = jsonDecode(jsonString);
        return MerchantSignupModel.fromJson(jsonData);
      }
      return null;
    } catch (e) {
      print('Error loading form data: $e');
      return null;
    }
  }

  // (WIP) Saves document file to local storage as base64 encoded string with metadata
  // Save document file to local storage (as base64)
  Future<void> saveDocument(String documentType, html.File file) async {
    try {
      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);

      await reader.onLoad.first;
      final Uint8List bytes = reader.result as Uint8List;
      final String base64String = base64Encode(bytes);

      // Create document metadata
      final documentData = {
        'fileName': file.name,
        'fileType': file.type,
        'fileSize': file.size,
        'data': base64String,
        'uploadDate': DateTime.now().toIso8601String(),
      };

      // Get existing documents
      final existingDocuments = getStoredDocuments();
      existingDocuments[documentType] = documentData;

      // Save back to localStorage
      html.window.localStorage[_documentsKey] = jsonEncode(existingDocuments);

      print('Document $documentType saved to local storage');
    } catch (e) {
      print('Error saving document: $e');
      throw Exception('Failed to save document locally');
    }
  }

  // (WIP) Retrieves all stored documents from local storage as map
  // Get stored documents
  Map<String, dynamic> getStoredDocuments() {
    try {
      final jsonString = html.window.localStorage[_documentsKey];
      if (jsonString != null && jsonString.isNotEmpty) {
        return Map<String, dynamic>.from(jsonDecode(jsonString));
      }
      return {};
    } catch (e) {
      print('Error loading documents: $e');
      return {};
    }
  }

  // (WIP) Retrieves specific document by type from local storage
  // Get specific document
  Map<String, dynamic>? getDocument(String documentType) {
    final documents = getStoredDocuments();
    return documents[documentType];
  }

  // (WIP) Removes specific document from local storage by document type
  // Remove document
  Future<void> removeDocument(String documentType) async {
    try {
      final documents = getStoredDocuments();
      documents.remove(documentType);
      html.window.localStorage[_documentsKey] = jsonEncode(documents);
      print('Document $documentType removed from local storage');
    } catch (e) {
      print('Error removing document: $e');
    }
  }

  // (WIP) Creates blob URL from base64 document data for browser preview/download
  // Get document as blob URL for preview
  String? getDocumentBlobUrl(String documentType) {
    try {
      final document = getDocument(documentType);
      if (document != null) {
        final base64Data = document['data'] as String;
        final bytes = base64Decode(base64Data);
        final blob = html.Blob([bytes], document['fileType']);
        return html.Url.createObjectUrl(blob);
      }
      return null;
    } catch (e) {
      print('Error creating blob URL: $e');
      return null;
    }
  }

  // (WIP) Checks if any saved form or document data exists in local storage
  // Check if form has saved data
  bool hasSavedData() {
    final formData = html.window.localStorage[_storageKey];
    final documentsData = html.window.localStorage[_documentsKey];
    return (formData != null && formData.isNotEmpty) ||
        (documentsData != null && documentsData.isNotEmpty);
  }

  // (WIP) Returns storage usage information including sizes and document count
  // Get storage usage info
  Map<String, dynamic> getStorageInfo() {
    final formDataSize = html.window.localStorage[_storageKey]?.length ?? 0;
    final documentsDataSize =
        html.window.localStorage[_documentsKey]?.length ?? 0;
    final totalSize = formDataSize + documentsDataSize;

    return {
      'formDataSize': formDataSize,
      'documentsDataSize': documentsDataSize,
      'totalSize': totalSize,
      'documentsCount': getStoredDocuments().length,
      'hasData': hasSavedData(),
    };
  }

  // (WIP) Clears all saved merchant signup form and document data from local storage
  // Clear all saved data
  Future<void> clearAllData() async {
    try {
      html.window.localStorage.remove(_storageKey);
      html.window.localStorage.remove(_documentsKey);
      print('All merchant signup data cleared from local storage');
    } catch (e) {
      print('Error clearing data: $e');
    }
  }

  // Export data for submission to Firebase
  Map<String, dynamic> exportForSubmission() {
    final formData = loadFormData();
    final documents = getStoredDocuments();

    return {
      'formData': formData?.toJson(),
      'documents': documents,
      'exportDate': DateTime.now().toIso8601String(),
    };
  }

  // Validate document size (max 10MB per document)
  bool isDocumentSizeValid(html.File file) {
    const maxSizeBytes = 10 * 1024 * 1024; // 10MB
    return file.size <= maxSizeBytes;
  }

  // Validate document type
  bool isDocumentTypeValid(html.File file) {
    const allowedTypes = [
      'application/pdf',
      'image/jpeg',
      'image/jpg',
      'image/png',
      'image/gif',
      'application/msword',
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    ];
    return allowedTypes.contains(file.type.toLowerCase());
  }
}
