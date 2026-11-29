
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/queue_entry_model.dart';
import '../../models/service_model.dart';
import '../../providers/queue_provider.dart';

class QueueTokenScreen extends StatelessWidget {
  const QueueTokenScreen({
    super.key,
    required this.entry,
    required this.service,
  });

  final QueueEntryModel entry;
  final ServiceModel service;

  String _statusText(QueueEntryStatus status) {
    switch (status) {
      case QueueEntryStatus.waiting:
        return 'Waiting';
      case QueueEntryStatus.called:
        return 'Your turn is next';
      case QueueEntryStatus.inService:
        return 'Service in progress';
      case QueueEntryStatus.completed:
        return 'Completed';
      case QueueEntryStatus.cancelled:
        return 'Cancelled';
      case QueueEntryStatus.held:
        return 'Queue on hold';
    }
  }

  Color _statusColor(QueueEntryStatus status, BuildContext context) {
    switch (status) {
      case QueueEntryStatus.waiting:
        return Colors.orange;
      case QueueEntryStatus.called:
        return Colors.blue;
      case QueueEntryStatus.inService:
        return Colors.green;
      case QueueEntryStatus.completed:
        return Colors.green;
      case QueueEntryStatus.cancelled:
        return Colors.red;
      case QueueEntryStatus.held:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Queue Token'),
      ),
      body: StreamBuilder<List<QueueEntryModel>>(
        stream: context.read<QueueProvider>().watchQueue(service.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Unable to load queue: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final entries = snapshot.data!;

          QueueEntryModel? currentEntry;

          for (final item in entries) {
            if (item.id == entry.id) {
              currentEntry = item;
              break;
            }
          }

          if (currentEntry == null) {
            return const Center(
              child: Text('Queue entry is no longer available.'),
            );
          }

          final activeStatuses = {
            QueueEntryStatus.waiting,
            QueueEntryStatus.called,
            QueueEntryStatus.inService,
            QueueEntryStatus.held,
          };

          final peopleAhead = entries.where((item) {
            return item.tokenNumber < currentEntry!.tokenNumber &&
                activeStatuses.contains(item.status);
          }).length;

          final estimatedWait =
              peopleAhead * service.durationMinutes;

          final statusColor =
              _statusColor(currentEntry.status, context);

          final canLeave =
              currentEntry.status == QueueEntryStatus.waiting ||
              currentEntry.status == QueueEntryStatus.held;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        'YOUR TOKEN NUMBER',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '#${currentEntry.tokenNumber}',
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        service.name,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _statusText(currentEntry.status),
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _InfoCard(
                      title: 'People Ahead',
                      value: '$peopleAhead',
                      icon: Icons.people_outline,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoCard(
                      title: 'Estimated Wait',
                      value: '$estimatedWait min',
                      icon: Icons.access_time,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Queue Information',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text('Your token updates automatically as the queue moves.'),
              const SizedBox(height: 24),
              if (canLeave)
                OutlinedButton.icon(
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Leave Queue?'),
                        content: const Text(
                          'Are you sure you want to leave this queue?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            child: const Text('Stay'),
                          ),
                          FilledButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, true),
                            child: const Text('Leave Queue'),
                          ),
                        ],
                      ),
                    );

                    if (confirmed != true || !context.mounted) return;

                    try {
                      await context.read<QueueProvider>().leaveQueue(
                            serviceId: service.id,
                            queueEntryId: currentEntry!.id,
                            customerId: currentEntry.customerId,
                          );

                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    } catch (error) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Unable to leave queue: $error'),
                          ),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.exit_to_app),
                  label: const Text('Leave Queue'),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            Text(title, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
