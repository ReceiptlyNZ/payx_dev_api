import 'dart:html' as html;
import 'package:anywhereservice/app/modules/merchant_signup/views/merchant_signup_completion_view.dart';
import 'package:anywhereservice/classes/merchant_signup_model.dart';
import 'package:anywhereservice/services/merchant_signup_storage_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

class MerchantSignupController extends GetxController {
  final MerchantSignupStorageService _storageService =
      Get.find<MerchantSignupStorageService>();

  // Form data
  Rx<MerchantSignupModel> merchantData = MerchantSignupModel().obs;

  // UI State
  RxInt currentStep = 0.obs;
  RxBool isLoading = false.obs;
  RxBool isSubmitting = false.obs;
  RxString errorMessage = ''.obs;
  RxString successMessage = ''.obs;

  // Form controllers
  final Map<String, TextEditingController> textControllers = {};

  // Documents
  RxMap<String, dynamic> uploadedDocuments = <String, dynamic>{}.obs;

  // Form steps
  final List<String> stepTitles = [
    'Business Information',
    'Contact Details',
    'Address Information',
    'Banking Details',
    'Documents Upload',
  ];

  // (WIP) Initializes controller, text controllers, and loads saved form data
  @override
  void onInit() {
    super.onInit();
    _initializeControllers();
    _loadSavedData();
  }

  // (WIP) Disposes all text controllers on close
  @override
  void onClose() {
    _disposeControllers();
    super.onClose();
  }

  // (WIP) Creates text controllers for all form fields and adds change listeners for auto-save
  void _initializeControllers() {
    // Initialize all text controllers
    final fields = [
      'businessName',
      'tradingName',
      'abn',
      'acn',
      'businessType',
      'websiteUrl',
      'primaryContactName',
      'primaryContactEmail',
      'primaryContactPhone',
      'businessPhone',
      'businessEmail',
      'businessAddress',
      'businessSuburb',
      'businessState',
      'businessPostcode',
      'businessCountry',
      'mailingAddress',
      'mailingSuburb',
      'mailingState',
      'mailingPostcode',
      'mailingCountry',
      'bankName',
      'accountName',
      'bsb',
      'accountNumber',
      'swiftCode',
      'businessDescription',
      'industryType',
      'averageTransactionAmount',
      'expectedMonthlyTransactions',
    ];

    for (String field in fields) {
      textControllers[field] = TextEditingController();
      textControllers[field]!.addListener(() => _onFieldChanged(field));
    }
  }

  // (WIP) Disposes all text controllers and clears map
  void _disposeControllers() {
    for (var controller in textControllers.values) {
      controller.dispose();
    }
    textControllers.clear();
  }

  // (WIP) Handles field change events - updates model and triggers auto-save
  void _onFieldChanged(String field) {
    // Auto-save when field changes
    _updateFieldValue(field, textControllers[field]!.text);
    _autoSave();
  }

  // (WIP) Updates specific field value in merchant data model based on field name
  void _updateFieldValue(String field, dynamic value) {
    final data = merchantData.value;

    switch (field) {
      case 'businessName':
        data.businessName = value;
        break;
      case 'tradingName':
        data.tradingName = value;
        break;
      case 'abn':
        data.abn = value;
        break;
      case 'acn':
        data.acn = value;
        break;
      case 'businessType':
        data.businessType = value;
        break;
      case 'websiteUrl':
        data.websiteUrl = value;
        break;
      case 'primaryContactName':
        data.primaryContactName = value;
        break;
      case 'primaryContactEmail':
        data.primaryContactEmail = value;
        break;
      case 'primaryContactPhone':
        data.primaryContactPhone = value;
        break;
      case 'businessPhone':
        data.businessPhone = value;
        break;
      case 'businessEmail':
        data.businessEmail = value;
        break;
      case 'businessAddress':
        data.businessAddress = value;
        break;
      case 'businessSuburb':
        data.businessSuburb = value;
        break;
      case 'businessState':
        data.businessState = value;
        break;
      case 'businessPostcode':
        data.businessPostcode = value;
        break;
      case 'businessCountry':
        data.businessCountry = value;
        break;
      case 'mailingAddress':
        data.mailingAddress = value;
        break;
      case 'mailingSuburb':
        data.mailingSuburb = value;
        break;
      case 'mailingState':
        data.mailingState = value;
        break;
      case 'mailingPostcode':
        data.mailingPostcode = value;
        break;
      case 'mailingCountry':
        data.mailingCountry = value;
        break;
      case 'bankName':
        data.bankName = value;
        break;
      case 'accountName':
        data.accountName = value;
        break;
      case 'bsb':
        data.bsb = value;
        break;
      case 'accountNumber':
        data.accountNumber = value;
        break;
      case 'swiftCode':
        data.swiftCode = value;
        break;
      case 'businessDescription':
        data.businessDescription = value;
        break;
      case 'industryType':
        data.industryType = value;
        break;
      case 'averageTransactionAmount':
        data.averageTransactionAmount = double.tryParse(value.toString());
        break;
      case 'expectedMonthlyTransactions':
        data.expectedMonthlyTransactions = int.tryParse(value.toString());
        break;
    }

    merchantData.value = data;
  }

  void _loadSavedData() {
    try {
      final savedData = _storageService.loadFormData();
      if (savedData != null) {
        merchantData.value = savedData;
        merchantData.value.initializeSteps();
        _populateControllers();
        _loadDocuments();

        Get.snackbar(
          'Data Restored',
          'Your previously saved form data has been restored.',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 3),
        );
      } else {
        merchantData.value.initializeSteps();
      }
    } catch (e) {
      print('Error loading saved data: $e');
    }
  }

  void _populateControllers() {
    final data = merchantData.value;

    textControllers['businessName']?.text = data.businessName ?? '';
    textControllers['tradingName']?.text = data.tradingName ?? '';
    textControllers['abn']?.text = data.abn ?? '';
    textControllers['acn']?.text = data.acn ?? '';
    textControllers['businessType']?.text = data.businessType ?? '';
    textControllers['websiteUrl']?.text = data.websiteUrl ?? '';
    textControllers['primaryContactName']?.text = data.primaryContactName ?? '';
    textControllers['primaryContactEmail']?.text =
        data.primaryContactEmail ?? '';
    textControllers['primaryContactPhone']?.text =
        data.primaryContactPhone ?? '';
    textControllers['businessPhone']?.text = data.businessPhone ?? '';
    textControllers['businessEmail']?.text = data.businessEmail ?? '';
    textControllers['businessAddress']?.text = data.businessAddress ?? '';
    textControllers['businessSuburb']?.text = data.businessSuburb ?? '';
    textControllers['businessState']?.text = data.businessState ?? '';
    textControllers['businessPostcode']?.text = data.businessPostcode ?? '';
    textControllers['businessCountry']?.text = data.businessCountry ?? '';
    textControllers['mailingAddress']?.text = data.mailingAddress ?? '';
    textControllers['mailingSuburb']?.text = data.mailingSuburb ?? '';
    textControllers['mailingState']?.text = data.mailingState ?? '';
    textControllers['mailingPostcode']?.text = data.mailingPostcode ?? '';
    textControllers['mailingCountry']?.text = data.mailingCountry ?? '';
    textControllers['bankName']?.text = data.bankName ?? '';
    textControllers['accountName']?.text = data.accountName ?? '';
    textControllers['bsb']?.text = data.bsb ?? '';
    textControllers['accountNumber']?.text = data.accountNumber ?? '';
    textControllers['swiftCode']?.text = data.swiftCode ?? '';
    textControllers['businessDescription']?.text =
        data.businessDescription ?? '';
    textControllers['industryType']?.text = data.industryType ?? '';
    textControllers['averageTransactionAmount']?.text =
        data.averageTransactionAmount?.toString() ?? '';
    textControllers['expectedMonthlyTransactions']?.text =
        data.expectedMonthlyTransactions?.toString() ?? '';
  }

  void _loadDocuments() {
    uploadedDocuments.value = _storageService.getStoredDocuments();
  }

  Future<void> _autoSave() async {
    try {
      await _storageService.saveFormData(merchantData.value);
    } catch (e) {
      print('Auto-save failed: $e');
    }
  }

  // Navigation methods
  void nextStep() {
    if (currentStep.value < stepTitles.length - 1) {
      if (_validateCurrentStep()) {
        _markStepCompleted(currentStep.value);
        currentStep.value++;
        _autoSave();
      }
    }
  }

  void previousStep() {
    if (currentStep.value > 0) {
      currentStep.value--;
    }
  }

  void goToStep(int step) {
    if (step >= 0 && step < stepTitles.length) {
      currentStep.value = step;
    }
  }

  bool _validateCurrentStep() {
    switch (currentStep.value) {
      case 0:
        return _validateBusinessInfo();
      case 1:
        return _validateContactInfo();
      case 2:
        return _validateAddressInfo();
      case 3:
        return _validateBankingInfo();
      case 4:
        return _validateDocuments();
      default:
        return false;
    }
  }

  bool _validateBusinessInfo() {
    final data = merchantData.value;
    if (data.businessName?.isEmpty ?? true) {
      _showError('Merchant name is required');
      return false;
    }
    if (data.abn?.isEmpty ?? true) {
      _showError('ABN is required');
      return false;
    }
    return true;
  }

  bool _validateContactInfo() {
    final data = merchantData.value;
    if (data.primaryContactName?.isEmpty ?? true) {
      _showError('Primary contact name is required');
      return false;
    }
    if (data.primaryContactEmail?.isEmpty ?? true) {
      _showError('Primary contact email is required');
      return false;
    }
    return true;
  }

  bool _validateAddressInfo() {
    final data = merchantData.value;
    if (data.businessAddress?.isEmpty ?? true) {
      _showError('Business address is required');
      return false;
    }
    return true;
  }

  bool _validateBankingInfo() {
    final data = merchantData.value;
    if (data.bankName?.isEmpty ?? true) {
      _showError('Bank name is required');
      return false;
    }
    if (data.bsb?.isEmpty ?? true) {
      _showError('BSB is required');
      return false;
    }
    if (data.accountNumber?.isEmpty ?? true) {
      _showError('Account number is required');
      return false;
    }
    return true;
  }

  bool _validateDocuments() {
    // Require at least business registration document
    return uploadedDocuments.isNotEmpty;
  }

  void _markStepCompleted(int step) {
    final stepKeys = [
      'business_info',
      'contact_info',
      'address_info',
      'banking_info',
      'documents',
    ];
    if (step < stepKeys.length) {
      merchantData.value.stepCompleted![stepKeys[step]] = true;
      merchantData.update((val) {});
    }
  }

  // Document upload methods
  Future<void> uploadDocument(String documentType) async {
    final html.FileUploadInputElement uploadInput =
        html.FileUploadInputElement();
    uploadInput.accept = '.pdf,.doc,.docx,.jpg,.jpeg,.png,.gif';
    uploadInput.click();

    uploadInput.onChange.listen((e) async {
      final files = uploadInput.files;
      if (files != null && files.isNotEmpty) {
        final file = files[0];

        if (!_storageService.isDocumentSizeValid(file)) {
          _showError('File size must be less than 10MB');
          return;
        }

        if (!_storageService.isDocumentTypeValid(file)) {
          _showError(
            'Invalid file type. Please upload PDF, DOC, DOCX, or image files.',
          );
          return;
        }

        try {
          isLoading.value = true;
          await _storageService.saveDocument(documentType, file);
          _loadDocuments();
          _showSuccess('Document uploaded successfully');
        } catch (e) {
          _showError('Failed to upload document: $e');
        } finally {
          isLoading.value = false;
        }
      }
    });
  }

  void removeDocument(String documentType) {
    _storageService.removeDocument(documentType);
    _loadDocuments();
    _showSuccess('Document removed');
  }

  String? getDocumentPreviewUrl(String documentType) {
    return _storageService.getDocumentBlobUrl(documentType);
  }

  // Submission methods
  Future<void> submitForm() async {
    if (!merchantData.value.isReadyForSubmission()) {
      _showError('Please complete all steps before submitting');
      return;
    }

    try {
      isSubmitting.value = true;

      // Generate submission ID
      final submissionId = Uuid().v4();
      merchantData.value.submissionId = submissionId;
      merchantData.value.isSubmitted = true;

      // Prepare data for Firebase
      final submissionData = _storageService.exportForSubmission();

      // Upload to Firebase Firestore
      await FirebaseFirestore.instance
          .collection('MerchantSignups')
          .doc(submissionId)
          .set(submissionData);

      // Clear local storage after successful submission
      await _storageService.clearAllData();

      _showSuccess(
        'Application submitted successfully! Reference ID: $submissionId',
      );

      // Navigate to completion page
      await Future.delayed(Duration(seconds: 1));
      Get.offAll(
        () => MerchantSignupCompletionView(submissionId: submissionId),
      );
    } catch (e) {
      _showError('Submission failed: $e');
    } finally {
      isSubmitting.value = false;
    }
  }

  // Utility methods
  void _showError(String message) {
    errorMessage.value = message;
    Get.snackbar(
      'Error',
      message,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      duration: Duration(seconds: 4),
    );
  }

  void _showSuccess(String message) {
    successMessage.value = message;
    Get.snackbar(
      'Success',
      message,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: Duration(seconds: 3),
    );
  }

  double getOverallProgress() {
    return merchantData.value.getCompletionPercentage();
  }

  bool isStepCompleted(int step) {
    final stepKeys = [
      'business_info',
      'contact_info',
      'address_info',
      'banking_info',
      'documents',
    ];
    if (step < stepKeys.length) {
      return merchantData.value.stepCompleted?[stepKeys[step]] ?? false;
    }
    return false;
  }

  void clearAllData() {
    _storageService.clearAllData();
    merchantData.value = MerchantSignupModel();
    merchantData.value.initializeSteps();
    uploadedDocuments.clear();
    for (var controller in textControllers.values) {
      controller.clear();
    }
    currentStep.value = 0;
    _showSuccess('All data cleared');
  }
}
