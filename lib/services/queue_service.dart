import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:queless/models/queue_entry_model.dart';

class ActiveEntryResult {
  final String serviceId;
  final QueueEntryModel entry;
  const ActiveEntryResult({required this.serviceId, required this.entry});
}

class QueueService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Path to token counter for a service
  DocumentReference _counterRef(String serviceId) =>
      _firestore.collection('queues').doc(serviceId).collection('counters').doc('token');

  /// Global active entry tracker per customer
  DocumentReference _activeEntryRef(String customerId) =>
      _firestore.collection('queues').doc('globalActiveEntries').collection('entries').doc(customerId);

  /// Join a queue for a given service.
  /// Returns the created [QueueEntryModel] or null if the customer already has an active entry.
  Future<QueueEntryModel?> joinQueue({required String serviceId, required String customerId}) async {
    final serviceCounter = _counterRef(serviceId);
    final activeEntry = _activeEntryRef(customerId);
    final serviceQueue = _firestore.collection('queues').doc(serviceId).collection('entries');

    return _firestore.runTransaction<QueueEntryModel?>((transaction) async {
      // Ensure no active entry exists for this customer.
      final activeSnap = await transaction.get(activeEntry);
      if (activeSnap.exists) {
        // Already in a queue.
        return null;
      }

      // Increment token counter atomically.
      final counterSnap = await transaction.get(serviceCounter);
      int nextToken;
      if (counterSnap.exists && counterSnap.data() != null && (counterSnap.data() as Map<String, dynamic>)['value'] != null) {
        nextToken = (counterSnap.get('value') as int) + 1;
        transaction.update(serviceCounter, {'value': nextToken});
      } else {
        // Initialize counter.
        nextToken = 1;
        transaction.set(serviceCounter, {'value': nextToken});
      }

      // Create queue entry.
      final newEntryRef = serviceQueue.doc();
      final now = Timestamp.now();
      final entry = QueueEntryModel(
        id: newEntryRef.id,
        customerId: customerId,
        tokenNumber: nextToken,
        status: QueueEntryStatus.waiting,
        joinedAt: now,
      );
      transaction.set(newEntryRef, entry.toMap());

      // Record global active entry.
      transaction.set(activeEntry, {
        'serviceId': serviceId,
        'queueEntryId': newEntryRef.id,
        'tokenNumber': nextToken,
        'joinedAt': now,
      });

      return entry;
    });
  }

  /// Leave a queue (customer cancels). Removes queue entry and active tracker.
  Future<void> leaveQueue({required String serviceId, required String queueEntryId, required String customerId}) async {
    final entryRef = _firestore.collection('queues').doc(serviceId).collection('entries').doc(queueEntryId);
    final activeRef = _activeEntryRef(customerId);
    await _firestore.runTransaction((transaction) async {
      transaction.delete(entryRef);
      transaction.delete(activeRef);
    });
  }

  /// Update status of a queue entry (provider actions).
  Future<void> updateEntryStatus({required String serviceId, required String queueEntryId, required QueueEntryStatus newStatus}) async {
    final entryRef = _firestore.collection('queues').doc(serviceId).collection('entries').doc(queueEntryId);
    await entryRef.update({'status': newStatus.string});
  }

  /// Stream of queue entries for a service, ordered by tokenNumber.
  Stream<List<QueueEntryModel>> watchQueue(String serviceId) {
    return _firestore
        .collection('queues')
        .doc(serviceId)
        .collection('entries')
        .orderBy('tokenNumber')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => QueueEntryModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  /// Get the active entry for a customer, if any.
  Future<ActiveEntryResult?> getActiveEntryWithServiceId(String customerId) async {
    final activeSnap = await _activeEntryRef(customerId).get();
    if (!activeSnap.exists) return null;
    final data = activeSnap.data() as Map<String, dynamic>;
    final serviceId = data['serviceId'] as String;
    final entryId = data['queueEntryId'] as String;
    final entrySnap = await _firestore
        .collection('queues')
        .doc(serviceId)
        .collection('entries')
        .doc(entryId)
        .get();
    if (!entrySnap.exists) return null;
    final entry = QueueEntryModel.fromMap(entrySnap.id, entrySnap.data() as Map<String, dynamic>);
    return ActiveEntryResult(serviceId: serviceId, entry: entry);
  }

  /// Legacy helper kept for backward compat (returns entry only).
  Future<QueueEntryModel?> getActiveEntry(String customerId) async {
    final result = await getActiveEntryWithServiceId(customerId);
    return result?.entry;
  }
}

