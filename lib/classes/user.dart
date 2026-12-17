import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String? id; // Ensure UID is included
  final String? displayName;
  final String? email;
  final String? role; // Roles: 'Owner', 'Provider', 'Merchant', 'user'
  final List<String>? providers;
  final Timestamp? createdAt;
  final bool? approved; // For merchant approval workflow
  final String? providerId; // Provider assigned to merchant

  UserModel({
    this.id, // UID is required
    this.displayName,
    this.email,
    this.role,
    this.providers,
    this.createdAt,
    this.approved,
    this.providerId,
  });

  // (WIP) Converts Firestore document to UserModel instance with safe null handling
  /// Convert Firestore document to `UserModel`
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data =
        doc.data() as Map<String, dynamic>? ?? {}; // Handle null safety

    return UserModel(
      id: doc.id, // Use document ID as UID
      displayName: data['displayName'] ?? 'No Name',
      email: data['email'] ?? '',
      role: data['role'] ?? 'user',
      providers: List<String>.from(data['providers'] ?? []),
      createdAt: data['createdAt'] ?? Timestamp.now(),
      approved: data['approved'] as bool?,
      providerId: data['providerId'] as String?,
    );
  }

  // (WIP) Converts UserModel to Firestore-compatible map for database storage
  /// Convert `UserModel` to Firestore format
  Map<String, dynamic> toFirestore() {
    return {
      'displayName': displayName,
      'email': email,
      'role': role,
      'providers': providers,
      'createdAt': createdAt,
      'approved': approved,
      'providerId': providerId,
    };
  }
}
