import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/provider_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/business_provider.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/status_badge.dart';
import 'provider_onboarding_screen.dart';
import 'provider_queue_screen.dart';
import 'service_form_dialog.dart';

class ProviderDashboardScreen extends StatelessWidget {
  const ProviderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final businessProvider = context.watch<BusinessProvider>();
    final provider = businessProvider.myProvider;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Provider Dashboard'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              label: const Text('Provider'),
              avatar: const Icon(Icons.storefront_outlined, size: 18),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      body: businessProvider.isLoading
          ? const LoadingView(message: 'Loading business profile...')
          : provider == null
              ? _UnregisteredProviderView(authProvider: authProvider)
              : _RegisteredProviderView(
                  provider: provider,
                  businessProvider: businessProvider,
                ),
      floatingActionButton: provider != null && provider.isApproved
          ? FloatingActionButton.extended(
              onPressed: () => ServiceFormDialog.show(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Service'),
            )
          : null,
    );
  }
}

class _UnregisteredProviderView extends StatelessWidget {
  const _UnregisteredProviderView({required this.authProvider});

  final AuthProvider authProvider;

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      icon: Icons.storefront_outlined,
      title: 'No Business Profile Yet',
      subtitle:
          'Submit your business details to apply as a QueLess service provider. Approved businesses become discoverable to customers.',
      action: Column(
        children: [
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ProviderOnboardingScreen(),
                ),
              );
            },
            icon: const Icon(Icons.app_registration),
            label: const Text('Register Your Business'),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: authProvider.isLoading
                ? null
                : () => authProvider.switchMode(UserRoles.customer),
            icon: const Icon(Icons.swap_horiz),
            label: const Text('Switch Back to Customer Mode'),
          ),
        ],
      ),
    );
  }
}

class _RegisteredProviderView extends StatelessWidget {
  const _RegisteredProviderView({
    required this.provider,
    required this.businessProvider,
  });

  final ProviderModel provider;
  final BusinessProvider businessProvider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final services = businessProvider.myServices;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
      children: [
        if (businessProvider.errorMessage != null) ...[
          ErrorBanner(
            message: businessProvider.errorMessage!,
            onDismiss: businessProvider.clearError,
          ),
          const SizedBox(height: 16),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            provider.businessName,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${provider.industry} • ${provider.category}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge.verification(
                      context,
                      provider.verificationStatus,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(provider.description),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.phone_outlined, size: 16),
                    const SizedBox(width: 6),
                    Text(provider.phone),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 16),
                    const SizedBox(width: 6),
                    Expanded(child: Text(provider.address)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (provider.isPending)
          Card(
            color: Colors.amber.shade50,
            child: const ListTile(
              leading: Icon(Icons.hourglass_top_rounded),
              title: Text('Verification Pending'),
              subtitle: Text(
                'Your business is awaiting approval. Once approved, you can manage services and open your business to customers.',
              ),
            ),
          )
        else if (provider.isRejected)
          Card(
            color: theme.colorScheme.errorContainer,
            child: ListTile(
              leading: Icon(
                Icons.cancel_outlined,
                color: theme.colorScheme.onErrorContainer,
              ),
              title: Text(
                'Application Rejected',
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
              subtitle: Text(
                'Your business profile was not approved and is hidden from customer discovery.',
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          )
        else ...[
          Card(
            child: SwitchListTile(
              title: const Text('Business Open'),
              subtitle: Text(
                provider.isOpen
                    ? 'Business is marked Open (ready for queue operations)'
                    : 'Business is marked Closed',
              ),
              secondary: Icon(
                provider.isOpen
                    ? Icons.door_front_door_outlined
                    : Icons.lock_outline,
              ),
              value: provider.isOpen,
              onChanged: businessProvider.isSubmitting
                  ? null
                  : (value) => businessProvider.toggleOpenStatus(value),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Services (${services.length})',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton.icon(
                onPressed: () => ServiceFormDialog.show(context),
                icon: const Icon(Icons.add),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (services.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No services added yet. Tap "Add Service" to list what customers can queue for.',
                ),
              ),
            )
          else
            for (final service in services) ...[
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          service.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: service.isActive
                                ? null
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (!service.isActive)
                        StatusBadge(
                          label: 'Inactive',
                          backgroundColor: Colors.grey.shade200,
                          foregroundColor: Colors.grey.shade800,
                        ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(service.description),
                      const SizedBox(height: 6),
                      Text(
                        '\$${service.price.toStringAsFixed(2)} • ${service.durationMinutes} min',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) {
                      if (action == 'edit') {
                        ServiceFormDialog.show(
                          context,
                          existingService: service,
                        );
                      } else if (action == 'toggle') {
                        businessProvider.toggleServiceActive(
                          service,
                          !service.isActive,
                        );
                      } else if (action == 'queue') {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ProviderQueueScreen(service: service),
                          ),
                        );
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem<String>(
                        value: 'queue',
                        child: Row(children: [
                          Icon(Icons.people_outline, size: 18),
                          SizedBox(width: 8),
                          Text('Manage Queue'),
                        ]),
                      ),
                      const PopupMenuItem<String>(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      PopupMenuItem<String>(
                        value: 'toggle',
                        child: Text(
                          service.isActive ? 'Deactivate' : 'Activate',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ],
    );
  }
}
