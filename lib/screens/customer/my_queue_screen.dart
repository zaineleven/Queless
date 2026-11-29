import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/queue_entry_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/queue_provider.dart';
import '../../services/queue_service.dart';

class MyQueueScreen extends StatefulWidget {
  const MyQueueScreen({super.key});

  @override
  State<MyQueueScreen> createState() => _MyQueueScreenState();
}

class _MyQueueScreenState extends State<MyQueueScreen> {
  final QueueService _queueService = QueueService();
  bool _loading = true;
  String? _serviceId;
  QueueEntryModel? _entry;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadActiveEntry();
  }

  Future<void> _loadActiveEntry() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final uid = context.read<AuthProvider>().firebaseUser?.uid;
    if (uid == null) {
      setState(() => _loading = false);
      return;
    }

    try {
      final result = await _queueService.getActiveEntryWithServiceId(uid);
      if (!mounted) return;
      setState(() {
        _serviceId = result?.serviceId;
        _entry = result?.entry;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Queue'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined),
            onPressed: _loadActiveEntry,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline,
                            size: 48, color: theme.colorScheme.error),
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _loadActiveEntry,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : _entry == null || _serviceId == null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.confirmation_number_outlined,
                              size: 64,
                              color: theme.colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.4)),
                          const SizedBox(height: 16),
                          Text('No Active Queue Entry',
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 6),
                          Text(
                            'You have not joined any queue yet.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    )
                  : _ActiveQueueView(
                      serviceId: _serviceId!,
                      initialEntry: _entry!,
                      onLeft: _loadActiveEntry,
                    ),
    );
  }
}

class _ActiveQueueView extends StatelessWidget {
  const _ActiveQueueView({
    required this.serviceId,
    required this.initialEntry,
    required this.onLeft,
  });

  final String serviceId;
  final QueueEntryModel initialEntry;
  final VoidCallback onLeft;

  String _statusText(QueueEntryStatus s) {
    switch (s) {
      case QueueEntryStatus.waiting:
        return 'Waiting in Queue';
      case QueueEntryStatus.called:
        return 'You\'ve been called!';
      case QueueEntryStatus.inService:
        return 'Service in Progress';
      case QueueEntryStatus.completed:
        return 'Service Completed';
      case QueueEntryStatus.cancelled:
        return 'Queue Entry Cancelled';
      case QueueEntryStatus.held:
        return 'On Hold';
    }
  }

  Color _statusColor(QueueEntryStatus s) {
    switch (s) {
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

    return StreamBuilder<List<QueueEntryModel>>(
      stream: context.read<QueueProvider>().watchQueue(serviceId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final all = snapshot.data!;
        final current = all.firstWhere(
          (e) => e.id == initialEntry.id,
          orElse: () => initialEntry,
        );

        final activeStatuses = {
          QueueEntryStatus.waiting,
          QueueEntryStatus.called,
          QueueEntryStatus.inService,
          QueueEntryStatus.held,
        };

        final peopleAhead = all.where((e) {
          return e.tokenNumber < current.tokenNumber &&
              activeStatuses.contains(e.status);
        }).length;

        final statusColor = _statusColor(current.status);
        final canLeave = current.status == QueueEntryStatus.waiting ||
            current.status == QueueEntryStatus.held;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    Text('YOUR TOKEN',
                        style: theme.textTheme.labelLarge?.copyWith(
                            letterSpacing: 1.5,
                            color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    Text(
                      '#${current.tokenNumber}',
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _statusText(current.status),
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _InfoCard(
                    icon: Icons.people_outline,
                    title: 'People Ahead',
                    value: '$peopleAhead',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InfoCard(
                    icon: Icons.access_time_outlined,
                    title: 'Live Updates',
                    value: 'On',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (canLeave)
              OutlinedButton.icon(
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Leave Queue?'),
                      content: const Text(
                          'Are you sure you want to cancel your queue entry?'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Stay')),
                        FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Leave')),
                      ],
                    ),
                  );
                  if (confirmed != true || !context.mounted) return;
                  final uid =
                      context.read<AuthProvider>().firebaseUser?.uid ?? '';
                  await context.read<QueueProvider>().leaveQueue(
                        serviceId: serviceId,
                        queueEntryId: current.id,
                        customerId: uid,
                      );
                  if (context.mounted) onLeft();
                },
                icon: const Icon(Icons.exit_to_app),
                label: const Text('Leave Queue'),
              ),
          ],
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(
      {required this.icon, required this.title, required this.value});

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(height: 6),
            Text(title,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
