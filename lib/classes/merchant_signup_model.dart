class MerchantSignupModel {
  // Business Information
  String? businessName;
  String? tradingName;
  String? abn;
  String? acn;
  String? businessType;
  DateTime? establishedDate;
  String? websiteUrl;

  // Contact Information
  String? primaryContactName;
  String? primaryContactEmail;
  String? primaryContactPhone;
  String? businessPhone;
  String? businessEmail;

  // Address Information
  String? businessAddress;
  String? businessSuburb;
  String? businessState;
  String? businessPostcode;
  String? businessCountry;

  String? mailingAddress;
  String? mailingSuburb;
  String? mailingState;
  String? mailingPostcode;
  String? mailingCountry;
  bool? mailingAddressSameAsBusiness;

  // Banking Information
  String? bankName;
  String? accountName;
  String? bsb;
  String? accountNumber;
  String? swiftCode;

  // Business Details
  String? businessDescription;
  String? industryType;
  double? averageTransactionAmount;
  int? expectedMonthlyTransactions;
  List<String>? paymentMethods;

  // Documents (stored as base64 or file paths for local storage)
  Map<String, String>? documents; // key: document_type, value: file_data/path

  // Form Progress
  Map<String, bool>? stepCompleted;
  DateTime? lastModified;
  bool? isSubmitted;
  String? submissionId;

  MerchantSignupModel({
    this.businessName,
    this.tradingName,
    this.abn,
    this.acn,
    this.businessType,
    this.establishedDate,
    this.websiteUrl,
    this.primaryContactName,
    this.primaryContactEmail,
    this.primaryContactPhone,
    this.businessPhone,
    this.businessEmail,
    this.businessAddress,
    this.businessSuburb,
    this.businessState,
    this.businessPostcode,
    this.businessCountry,
    this.mailingAddress,
    this.mailingSuburb,
    this.mailingState,
    this.mailingPostcode,
    this.mailingCountry,
    this.mailingAddressSameAsBusiness,
    this.bankName,
    this.accountName,
    this.bsb,
    this.accountNumber,
    this.swiftCode,
    this.businessDescription,
    this.industryType,
    this.averageTransactionAmount,
    this.expectedMonthlyTransactions,
    this.paymentMethods,
    this.documents,
    this.stepCompleted,
    this.lastModified,
    this.isSubmitted,
    this.submissionId,
  });

  Map<String, dynamic> toJson() {
    return {
      'businessName': businessName,
      'tradingName': tradingName,
      'abn': abn,
      'acn': acn,
      'businessType': businessType,
      'establishedDate': establishedDate?.toIso8601String(),
      'websiteUrl': websiteUrl,
      'primaryContactName': primaryContactName,
      'primaryContactEmail': primaryContactEmail,
      'primaryContactPhone': primaryContactPhone,
      'businessPhone': businessPhone,
      'businessEmail': businessEmail,
      'businessAddress': businessAddress,
      'businessSuburb': businessSuburb,
      'businessState': businessState,
      'businessPostcode': businessPostcode,
      'businessCountry': businessCountry,
      'mailingAddress': mailingAddress,
      'mailingSuburb': mailingSuburb,
      'mailingState': mailingState,
      'mailingPostcode': mailingPostcode,
      'mailingCountry': mailingCountry,
      'mailingAddressSameAsBusiness': mailingAddressSameAsBusiness,
      'bankName': bankName,
      'accountName': accountName,
      'bsb': bsb,
      'accountNumber': accountNumber,
      'swiftCode': swiftCode,
      'businessDescription': businessDescription,
      'industryType': industryType,
      'averageTransactionAmount': averageTransactionAmount,
      'expectedMonthlyTransactions': expectedMonthlyTransactions,
      'paymentMethods': paymentMethods,
      'documents': documents,
      'stepCompleted': stepCompleted,
      'lastModified': lastModified?.toIso8601String(),
      'isSubmitted': isSubmitted,
      'submissionId': submissionId,
    };
  }

  // (WIP) Creates MerchantSignupModel from JSON map with safe type conversions and date parsing
  factory MerchantSignupModel.fromJson(Map<String, dynamic> json) {
    return MerchantSignupModel(
      businessName: json['businessName'],
      tradingName: json['tradingName'],
      abn: json['abn'],
      acn: json['acn'],
      businessType: json['businessType'],
      establishedDate: json['establishedDate'] != null
          ? DateTime.parse(json['establishedDate'])
          : null,
      websiteUrl: json['websiteUrl'],
      primaryContactName: json['primaryContactName'],
      primaryContactEmail: json['primaryContactEmail'],
      primaryContactPhone: json['primaryContactPhone'],
      businessPhone: json['businessPhone'],
      businessEmail: json['businessEmail'],
      businessAddress: json['businessAddress'],
      businessSuburb: json['businessSuburb'],
      businessState: json['businessState'],
      businessPostcode: json['businessPostcode'],
      businessCountry: json['businessCountry'],
      mailingAddress: json['mailingAddress'],
      mailingSuburb: json['mailingSuburb'],
      mailingState: json['mailingState'],
      mailingPostcode: json['mailingPostcode'],
      mailingCountry: json['mailingCountry'],
      mailingAddressSameAsBusiness: json['mailingAddressSameAsBusiness'],
      bankName: json['bankName'],
      accountName: json['accountName'],
      bsb: json['bsb'],
      accountNumber: json['accountNumber'],
      swiftCode: json['swiftCode'],
      businessDescription: json['businessDescription'],
      industryType: json['industryType'],
      averageTransactionAmount: json['averageTransactionAmount']?.toDouble(),
      expectedMonthlyTransactions: json['expectedMonthlyTransactions'],
      paymentMethods: json['paymentMethods']?.cast<String>(),
      documents: json['documents']?.cast<String, String>(),
      stepCompleted: json['stepCompleted']?.cast<String, bool>(),
      lastModified: json['lastModified'] != null
          ? DateTime.parse(json['lastModified'])
          : null,
      isSubmitted: json['isSubmitted'],
      submissionId: json['submissionId'],
    );
  }

  // (WIP) Calculates form completion percentage based on completed steps (0-100%)
  // Calculate form completion percentage
  double getCompletionPercentage() {
    if (stepCompleted == null) return 0.0;

    final totalSteps = 5; // business, contact, address, banking, documents
    final completedSteps = stepCompleted!.values
        .where((completed) => completed)
        .length;

    return (completedSteps / totalSteps) * 100;
  }

  // (WIP) Checks if all form steps are completed and form is ready for submission
  // Check if form is ready for submission
  bool isReadyForSubmission() {
    return getCompletionPercentage() == 100.0;
  }

  // (WIP) Initializes default step completion map with all steps set to false
  // Initialize default step completion
  void initializeSteps() {
    stepCompleted ??= {
      'business_info': false,
      'contact_info': false,
      'address_info': false,
      'banking_info': false,
      'documents': false,
    };
  }
}
