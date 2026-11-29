import 'package:cloud_firestore/cloud_firestore.dart';

enum QueueEntryStatus {
  waiting,
  called,
  inService,
  completed,
  cancelled,
  held,
}

extension QueueEntryStatusExtension on QueueEntryStatus {
  String get string => toString().split('.').last;

  static QueueEntryStatus fromString(String value) {
    switch (value) {
      case 'waiting':
        return QueueEntryStatus.waiting;
      case 'called':
        return QueueEntryStatus.called;
      case 'inService':
        return QueueEntryStatus.inService;
      case 'completed':
        return QueueEntryStatus.completed;
      case 'cancelled':
        return QueueEntryStatus.cancelled;
      case 'held':
        return QueueEntryStatus.held;
      default:
        return QueueEntryStatus.waiting;
    }
  }
}

class QueueEntryModel {
  final String id;
  final String customerId;
  final int tokenNumber;
  final QueueEntryStatus status;
  final Timestamp joinedAt;

  QueueEntryModel({
    required this.id,
    required this.customerId,
    required this.tokenNumber,
    required this.status,
    required this.joinedAt,
  });

  factory QueueEntryModel.fromMap(String id, Map<String, dynamic> data) {
    return QueueEntryModel(
      id: id,
      customerId: data['customerId'] as String,
      tokenNumber: data['tokenNumber'] as int,
      status: QueueEntryStatusExtension.fromString(data['status'] as String),
      joinedAt: data['joinedAt'] as Timestamp,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'tokenNumber': tokenNumber,
      'status': status.string,
      'joinedAt': joinedAt,
    };
  }
}
