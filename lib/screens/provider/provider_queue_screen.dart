import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/queue_entry_model.dart';
import '../../models/service_model.dart';
import '../../providers/queue_provider.dart';

class ProviderQueueScreen extends StatelessWidget {
  const ProviderQueueScreen({super.key, required this.service});

  final ServiceModel service;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Queue — ${service.name}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: theme.colorScheme.outlineVariant),
        ),
      ),
      body: StreamBuilder<List<QueueEntryModel>>(
        stream: context.read<QueueProvider>().watchQueue(service.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline,
                        size: 48, color: theme.colorScheme.error),
                    const SizedBox(height: 12),
                    Text('Could not load queue',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text('${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final all = snapshot.data!;
          final active = all.where((e) {
            return e.status == QueueEntryStatus.waiting ||
                e.status == QueueEntryStatus.called ||
                e.status == QueueEntryStatus.inService ||
                e.status == QueueEntryStatus.held;
          }).toList();

          final done = all.where((e) {
            return e.status == QueueEntryStatus.completed ||
                e.status == QueueEntryStatus.cancelled;
          }).toList();

          if (all.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.people_outline,
                      size: 64,
                      color: theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.4)),
                  const SizedBox(height: 16),
                  Text('Queue is empty',
                      style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  Text('No customers have joined this queue yet.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              // ── Summary row ───────────────────────────────────────
              Row(
                children: [
                  _SummaryChip(
                    label: 'Waiting',
                    count: all
                        .where((e) => e.status == QueueEntryStatus.waiting)
                        .length,
                    color: Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  _SummaryChip(
                    label: 'In Service',
                    count: all
                        .where((e) => e.status == QueueEntryStatus.inService)
                        .length,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 8),
                  _SummaryChip(
                    label: 'Done',
                    count: done.length,
                    color: Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (active.isNotEmpty) ...[
                Text('Active Entries',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                ...active.map((e) => _QueueEntryTile(
                      entry: e,
                      serviceId: service.id,
                    )),
                const SizedBox(height: 20),
              ],

              if (done.isNotEmpty) ...[
                Text('Completed / Cancelled',
                    style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 8),
                ...done.map((e) => _QueueEntryTile(
                      entry: e,
                      serviceId: service.id,
                      dim: true,
                    )),
              ],
            ],
          );
        },
      ),
    );
  }
}

// ── Summary chip ─────────────────────────────────────────────────────────────

class _SummaryChip extends StatelessWidget {
  const _SummaryChip(
      {required this.label, required this.count, required this.color});

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text('$count $label'),
      avatar: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.2),
        child: Text('$count',
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.bold)),
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}

// ── Queue entry card ──────────────────────────────────────────────────────────

class _QueueEntryTile extends StatefulWidget {
  const _QueueEntryTile({
    required this.entry,
    required this.serviceId,
    this.dim = false,
  });

  final QueueEntryModel entry;
  final String serviceId;
  final bool dim;

  @override
  State<_QueueEntryTile> createState() => _QueueEntryTileState();
}

class _QueueEntryTileState extends State<_QueueEntryTile> {
  bool _loading = false;

  Future<void> _doAction(QueueEntryStatus status) async {
    setState(() => _loading = true);
    try {
      await context.read<QueueProvider>().updateStatus(
            serviceId: widget.serviceId,
            queueEntryId: widget.entry.id,
            status: status,
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = widget.entry;

    final (statusLabel, statusColor) = switch (e.status) {
      QueueEntryStatus.waiting => ('Waiting', Colors.orange),
      QueueEntryStatus.called => ('Called', Colors.blue),
      QueueEntryStatus.inService => ('In Service', Colors.green),
      QueueEntryStatus.completed => ('Completed', Colors.grey),
      QueueEntryStatus.cancelled => ('Cancelled', Colors.red),
      QueueEntryStatus.held => ('Held', Colors.grey),
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Opacity(
        opacity: widget.dim ? 0.6 : 1.0,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '#${e.tokenNumber}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Token #${e.tokenNumber}',
                            style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(statusLabel,
                              style: TextStyle(
                                  color: statusColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  if (_loading) const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                ],
              ),

              // Actions
              if (!widget.dim) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (e.status == QueueEntryStatus.waiting) ...[
                      _actionBtn('Call Next', Icons.campaign_outlined, () => _doAction(QueueEntryStatus.called), Colors.blue, _loading),
                    ],
                    if (e.status == QueueEntryStatus.called) ...[
                      _actionBtn('Start Service', Icons.play_arrow_outlined, () => _doAction(QueueEntryStatus.inService), Colors.green, _loading),
                      _actionBtn('Skip', Icons.skip_next_outlined, () => _doAction(QueueEntryStatus.cancelled), Colors.orange, _loading),
                    ],
                    if (e.status == QueueEntryStatus.inService) ...[
                      _actionBtn('Complete', Icons.check_circle_outline, () => _doAction(QueueEntryStatus.completed), Colors.green, _loading),
                      _actionBtn('Hold', Icons.pause_circle_outline, () => _doAction(QueueEntryStatus.held), Colors.grey, _loading),
                    ],
                    if (e.status == QueueEntryStatus.held) ...[
                      _actionBtn('Resume', Icons.play_circle_outline, () => _doAction(QueueEntryStatus.called), Colors.blue, _loading),
                      _actionBtn('Skip', Icons.skip_next_outlined, () => _doAction(QueueEntryStatus.cancelled), Colors.orange, _loading),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

Widget _actionBtn(
  String label,
  IconData icon,
  VoidCallback onPressed,
  Color color,
  bool disabled,
) {
  return FilledButton.tonalIcon(
    onPressed: disabled ? null : onPressed,
    icon: Icon(icon, size: 16),
    label: Text(label, style: const TextStyle(fontSize: 12)),
    style: FilledButton.styleFrom(
      backgroundColor: color.withValues(alpha: 0.12),
      foregroundColor: color,
      minimumSize: const Size(0, 32),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );
}
