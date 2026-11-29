import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceModel {
  const ServiceModel({
    required this.id,
    required this.providerId,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMinutes,
    this.isActive = true,
    this.createdAt,
  });

  final String id;
  final String providerId;
  final String name;
  final String description;
  final double price;
  final int durationMinutes;
  final bool isActive;
  final DateTime? createdAt;

  factory ServiceModel.fromMap(
    Map<String, dynamic> map, {
    required String id,
    required String providerId,
  }) {
    final rawPrice = map['price'];
    final parsedPrice = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '') ?? 0.0;

    final rawDuration = map['durationMinutes'];
    final parsedDuration = rawDuration is num
        ? rawDuration.toInt()
        : int.tryParse(rawDuration?.toString() ?? '') ?? 15;

    DateTime? parsedCreatedAt;
    final rawCreatedAt = map['createdAt'];
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      parsedCreatedAt = rawCreatedAt;
    }

    return ServiceModel(
      id: id,
      providerId: map['providerId']?.toString() ?? providerId,
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      price: parsedPrice,
      durationMinutes: parsedDuration,
      isActive: map['isActive'] != false,
      createdAt: parsedCreatedAt,
    );
  }

  Map<String, dynamic> toMap({bool isNew = false}) {
    return <String, dynamic>{
      'providerId': providerId,
      'name': name,
      'description': description,
      'price': price,
      'durationMinutes': durationMinutes,
      'isActive': isActive,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  ServiceModel copyWith({
    String? id,
    String? providerId,
    String? name,
    String? description,
    double? price,
    int? durationMinutes,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
