import 'package:cloud_firestore/cloud_firestore.dart';

class ProviderModel {
  final String? id;
  final String? companyName;
  final bool? hasRKI;
  final bool? active;
  final List<String>? keys;
  final List<String>? staff;
  final String? createdBy;

  ProviderModel({
    this.id,
    this.companyName,
    this.hasRKI,
    this.active,
    this.keys,
    this.staff,
    this.createdBy,
  });

  // (WIP) Converts Firestore document to ProviderModel instance with safe null handling
  /// Convert Firestore document to `ProviderModel`
  factory ProviderModel.fromFirestore(DocumentSnapshot doc) {
    final data =
        doc.data() as Map<String, dynamic>? ?? {}; // Handle null safety

    return ProviderModel(
      id: doc.id, // Use Firestore document ID as provider ID
      companyName: data['companyName'] ?? '',
      hasRKI: data['hasRKI'] ?? false,
      active: data['active'] ?? false,
      keys: List<String>.from(data['keys'] ?? []),
      staff: List<String>.from(data['staff'] ?? []),
      createdBy: data['createdBy'] as String?,
    );
  }

  // (WIP) Converts ProviderModel to Firestore-compatible map for database storage
  /// Convert `ProviderModel` to Firestore format
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'companyName': companyName,
      'hasRKI': hasRKI,
      'active': active,
      'keys': keys,
      'staff': staff,
      'createdBy': createdBy,
    };
  }
}
