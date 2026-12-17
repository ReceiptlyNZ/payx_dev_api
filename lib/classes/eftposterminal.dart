import 'package:cloud_firestore/cloud_firestore.dart';

class EftposTerminal {
  final String? id;
  final bool? activate;
  String? deviceName;
  final String? location;
  // final bool isOnline;
  final String? lastTransactionTime;
  final String? connectionType;
  final DateTime? lastSeen;
  final String? ip;
  final String? key;
  final Map<String, dynamic>? data;
  final List? merchantList;
  final List<String>?
  merchantIds; // UIDs of merchants who can access this terminal
  final String? status;
  String? providerLogo;
  String? providerWebAPP;
  final bool? tnc;
  String? hbVersion;
  String? paymentAPP;
  bool? showMenu;
  bool? manual;
  bool? backgroundService;
  Map? deviceInfo;
  Map? latLong;
  bool? deleted;
  bool? plainReceipt;

  EftposTerminal({
    this.id,
    this.activate,
    this.deviceName,
    this.location,
    // required this.isOnline,
    this.lastTransactionTime,
    this.connectionType,
    this.lastSeen,
    this.ip,
    this.key,
    this.data,
    this.merchantList,
    this.merchantIds,
    this.status,
    this.providerLogo,
    this.providerWebAPP,
    this.tnc,
    this.hbVersion,
    this.paymentAPP,
    this.showMenu,
    this.manual,
    this.backgroundService,
    this.deviceInfo,
    this.latLong,
    this.deleted,
    this.plainReceipt,
  });

  // (WIP) Converts Firestore document to EftposTerminal with complex GPS/location handling and safe type conversions
  /// Convert Firestore document to `EftposTerminal`
  factory EftposTerminal.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data =
        doc.data() as Map<String, dynamic>? ?? {}; // Handle null safety

    // Handle lastSeen timestamp conversion safely
    DateTime? lastSeenDateTime;
    try {
      if (data['lastSeen'] != null) {
        if (data['lastSeen'] is Timestamp) {
          lastSeenDateTime = (data['lastSeen'] as Timestamp).toDate();
        } else if (data['lastSeen'] is DateTime) {
          lastSeenDateTime = data['lastSeen'] as DateTime;
        }
      }
    } catch (e) {
      // If conversion fails, use null
      lastSeenDateTime = null;
    }

    // Handle merchantList safely - it might be a Map or List
    List? merchantList;
    if (data['merchantList'] != null) {
      try {
        if (data['merchantList'] is List) {
          merchantList = data['merchantList'] as List;
        } else if (data['merchantList'] is Map) {
          // Convert Map to List of values or handle as needed
          merchantList = (data['merchantList'] as Map).values.toList();
        } else {
          merchantList = [];
        }
      } catch (e) {
        // If conversion fails, use empty list
        merchantList = [];
      }
    }

    // Handle location field - it might be a String (location name) or Map (GPS data)
    String? locationString;
    Map? locationMap;

    if (data['location'] != null) {
      if (data['location'] is String) {
        locationString = data['location'] as String;
      } else if (data['location'] is Map) {
        // Location is GPS data - extract it to latLong
        locationMap = data['location'] as Map;
        // Generate location name from coordinates if available
        if (locationMap['latitude'] != null &&
            locationMap['longitude'] != null) {
          final lat = locationMap['latitude'];
          final lng = locationMap['longitude'];
          locationString =
              '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
        } else {
          locationString = 'GPS Location';
        }
      }
    }

    return EftposTerminal(
      id: doc.id, // Use Firestore document ID
      activate: data['activate'] ?? false,
      deviceName: data['deviceName'] ?? 'Unknown Device',
      location: locationString ?? 'Unknown Location',
      // isOnline: data['isOnline'] ?? false,
      lastTransactionTime: data['lastTransactionTime'] ?? '',
      connectionType: data['connectionType'] ?? 'Unknown',
      lastSeen: lastSeenDateTime,
      ip: data['ip'] ?? 'Unknown IP',
      key: data['key'] ?? 'Unknown Key',
      data: data,
      merchantList: merchantList,
      merchantIds: data['merchantIds'] != null
          ? List<String>.from(data['merchantIds'])
          : (data['merchantId'] != null && data['merchantId'] is String
                ? [data['merchantId']]
                : []), // Backward compatibility
      status: data['status'] ?? 'Unknown Status',
      providerLogo: data['providerLogo'] ?? '',
      providerWebAPP: data['providerWebAPP'] ?? '',
      tnc: data['tnc'] ?? false,
      hbVersion: data['hbVersion']?.toString() ?? 'Unknown Version',
      paymentAPP: data['paymentAPP']?.toString() ?? 'Unknown Version',
      showMenu: data['showMenu'] ?? true,
      manual: data['manual'] ?? false,
      backgroundService: data['backgroundService'] ?? false,
      deviceInfo: data['deviceInfo'] ?? {},
      plainReceipt: data['plainReceipt'] ?? false,
      latLong: locationMap ?? data['latLong'] ?? {},
      deleted: data['deleted'] ?? false,
    );
  }

  // (WIP) Converts EftposTerminal to Firestore-compatible map for database storage
  /// Convert `EftposTerminal` to Firestore format
  Map<String, dynamic> toFirestore() {
    return {
      'deviceName': deviceName,
      'activate': activate,
      'location': location,
      // 'isOnline': isOnline,
      'lastTransactionTime': lastTransactionTime,
      'connectionType': connectionType,
      'lastSeen': lastSeen,
      'ip': ip,
      'key': key,
      'data': data,
      'merchantList': merchantList,
      'merchantIds': merchantIds,
      'status': status,
      'providerLogo': providerLogo,
      'providerWebAPP': providerWebAPP,
      'tnc': tnc,
      'hbVersion': hbVersion,
      'paymentAPP': paymentAPP,
      'showMenu': showMenu,
      'manual': manual,
      'backgroundService': backgroundService,
      'deviceInfo': deviceInfo,
      'latLong': latLong,
      'deleted': deleted,
      'plainReceipt': plainReceipt,
    };
  }
}
