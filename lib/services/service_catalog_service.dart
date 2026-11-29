import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/service_model.dart';

class ServiceCatalogService {
  ServiceCatalogService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _servicesRef(String providerId) {
    return _firestore
        .collection('providers')
        .doc(providerId)
        .collection('services');
  }

  Stream<List<ServiceModel>> watchProviderServices(
    String providerId, {
    bool activeOnly = false,
  }) {
    Query<Map<String, dynamic>> query = _servicesRef(providerId);
    if (activeOnly) {
      query = query.where('isActive', isEqualTo: true);
    }

    return query.snapshots().map((snapshot) {
      final services = snapshot.docs
          .map(
            (doc) => ServiceModel.fromMap(
              doc.data(),
              id: doc.id,
              providerId: providerId,
            ),
          )
          .toList();
      services.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      return services;
    });
  }

  Future<void> addService({
    required String providerId,
    required String name,
    required String description,
    required double price,
    required int durationMinutes,
  }) async {
    final docRef = _servicesRef(providerId).doc();
    final service = ServiceModel(
      id: docRef.id,
      providerId: providerId,
      name: name.trim(),
      description: description.trim(),
      price: price,
      durationMinutes: durationMinutes,
      isActive: true,
    );

    await docRef.set(service.toMap(isNew: true));
  }

  Future<void> updateService({
    required String providerId,
    required ServiceModel service,
  }) async {
    await _servicesRef(providerId)
        .doc(service.id)
        .update(service.toMap(isNew: false));
  }

  Future<void> setServiceActive({
    required String providerId,
    required String serviceId,
    required bool isActive,
  }) async {
    await _servicesRef(providerId).doc(serviceId).update(<String, dynamic>{
      'isActive': isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
