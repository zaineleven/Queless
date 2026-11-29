import 'package:cloud_firestore/cloud_firestore.dart';

class ProviderVerificationStatus {
  ProviderVerificationStatus._();

  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';
}

class ProviderModel {
  const ProviderModel({
    required this.id,
    required this.ownerId,
    required this.businessName,
    required this.industry,
    required this.category,
    required this.description,
    required this.phone,
    required this.address,
    required this.verificationStatus,
    this.isOpen = false,
    this.isQueuePaused = false,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String businessName;
  final String industry;
  final String category;
  final String description;
  final String phone;
  final String address;
  final String verificationStatus;
  final bool isOpen;
  final bool isQueuePaused;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isApproved =>
      verificationStatus == ProviderVerificationStatus.approved;
  bool get isPending =>
      verificationStatus == ProviderVerificationStatus.pending;
  bool get isRejected =>
      verificationStatus == ProviderVerificationStatus.rejected;

  factory ProviderModel.fromMap(Map<String, dynamic> map, String id) {
    return ProviderModel(
      id: id,
      ownerId: map['ownerId']?.toString() ?? id,
      businessName: map['businessName']?.toString() ?? '',
      industry: map['industry']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      verificationStatus:
          map['verificationStatus']?.toString() ??
          ProviderVerificationStatus.pending,
      isOpen: map['isOpen'] == true,
      isQueuePaused: map['isQueuePaused'] == true,
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap({bool isNew = false}) {
    return <String, dynamic>{
      'ownerId': ownerId,
      'businessName': businessName,
      'industry': industry,
      'category': category,
      'description': description,
      'phone': phone,
      'address': address,
      'verificationStatus': verificationStatus,
      'isOpen': isOpen,
      'isQueuePaused': isQueuePaused,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _parseDate(Object? raw) {
    if (raw is Timestamp) {
      return raw.toDate();
    }
    if (raw is DateTime) {
      return raw;
    }
    return null;
  }
}
