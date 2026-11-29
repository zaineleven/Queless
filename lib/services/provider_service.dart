import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/provider_model.dart';

class ProviderService {
  ProviderService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _providersRef =>
      _firestore.collection('providers');

  Future<ProviderModel?> getProviderByOwner(String ownerId) async {
    final doc = await _providersRef.doc(ownerId).get();
    final data = doc.data();
    if (!doc.exists || data == null) {
      return null;
    }
    return ProviderModel.fromMap(data, doc.id);
  }

  Stream<ProviderModel?> watchProviderByOwner(String ownerId) {
    return _providersRef.doc(ownerId).snapshots().map((doc) {
      final data = doc.data();
      if (!doc.exists || data == null) {
        return null;
      }
      return ProviderModel.fromMap(data, doc.id);
    });
  }

  Future<void> submitProviderApplication({
    required String ownerId,
    required String businessName,
    required String industry,
    required String category,
    required String description,
    required String phone,
    required String address,
  }) async {
    final docRef = _providersRef.doc(ownerId);

    // Use a transaction keyed by ownerId to prevent duplicate provider profiles.
    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(docRef);
      if (existing.exists) {
        throw StateError('A provider profile already exists for this account.');
      }

      final provider = ProviderModel(
        id: ownerId,
        ownerId: ownerId,
        businessName: businessName.trim(),
        industry: industry.trim(),
        category: category.trim(),
        description: description.trim(),
        phone: phone.trim(),
        address: address.trim(),
        verificationStatus: ProviderVerificationStatus.pending,
        isOpen: false,
        isQueuePaused: false,
      );

      transaction.set(docRef, provider.toMap(isNew: true));
    });
  }

  Future<void> updateProviderOpenStatus({
    required String providerId,
    required bool isOpen,
  }) async {
    await _providersRef.doc(providerId).update(<String, dynamic>{
      'isOpen': isOpen,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<ProviderModel>> watchApprovedProviders({
    String? industry,
    String? category,
  }) {
    Query<Map<String, dynamic>> query = _providersRef.where(
      'verificationStatus',
      isEqualTo: ProviderVerificationStatus.approved,
    );

    if (industry != null && industry.isNotEmpty) {
      query = query.where('industry', isEqualTo: industry);
    }
    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }

    return query.snapshots().map((snapshot) {
      final providers = snapshot.docs
          .map((doc) => ProviderModel.fromMap(doc.data(), doc.id))
          .toList();
      providers.sort(
        (a, b) => a.businessName.toLowerCase().compareTo(
          b.businessName.toLowerCase(),
        ),
      );
      return providers;
    });
  }
}
