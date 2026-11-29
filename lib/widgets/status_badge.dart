import 'package:material_ui/material_ui.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;

  factory StatusBadge.verification(BuildContext context, String status) {
    final colorScheme = Theme.of(context).colorScheme;
    switch (status) {
      case 'approved':
        return StatusBadge(
          label: 'Approved',
          backgroundColor: Colors.green.shade50,
          foregroundColor: Colors.green.shade800,
          icon: Icons.verified_outlined,
        );
      case 'rejected':
        return StatusBadge(
          label: 'Rejected',
          backgroundColor: colorScheme.errorContainer,
          foregroundColor: colorScheme.onErrorContainer,
          icon: Icons.cancel_outlined,
        );
      default:
        return StatusBadge(
          label: 'Pending Approval',
          backgroundColor: Colors.amber.shade50,
          foregroundColor: Colors.amber.shade900,
          icon: Icons.hourglass_top_rounded,
        );
    }
  }

  factory StatusBadge.openState(bool isOpen) {
    return StatusBadge(
      label: isOpen ? 'Open' : 'Closed',
      backgroundColor: isOpen ? Colors.green.shade50 : Colors.grey.shade200,
      foregroundColor: isOpen ? Colors.green.shade800 : Colors.grey.shade800,
      icon: isOpen ? Icons.door_front_door_outlined : Icons.lock_outline,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foregroundColor),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
