import 'package:flutter/foundation.dart';
import 'package:queless/models/queue_entry_model.dart';
import 'package:queless/services/queue_service.dart';

class QueueProvider with ChangeNotifier {
  final QueueService _queueService = QueueService();
  Stream<List<QueueEntryModel>>? _queueStream;

  Stream<List<QueueEntryModel>> watchQueue(String serviceId) {
    _queueStream = _queueService.watchQueue(serviceId);
    return _queueStream!;
  }

  Future<QueueEntryModel?> joinQueue({required String serviceId, required String customerId}) async {
    final entry = await _queueService.joinQueue(serviceId: serviceId, customerId: customerId);
    notifyListeners();
    return entry;
  }

  Future<void> leaveQueue({required String serviceId, required String queueEntryId, required String customerId}) async {
    await _queueService.leaveQueue(serviceId: serviceId, queueEntryId: queueEntryId, customerId: customerId);
    notifyListeners();
  }

  Future<void> updateStatus({required String serviceId, required String queueEntryId, required QueueEntryStatus status}) async {
    await _queueService.updateEntryStatus(serviceId: serviceId, queueEntryId: queueEntryId, newStatus: status);
    notifyListeners();
  }
}
