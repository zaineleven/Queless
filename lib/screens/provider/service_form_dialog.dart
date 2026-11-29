import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/service_model.dart';
import '../../providers/business_provider.dart';
import '../../utils/validators.dart';

class ServiceFormDialog extends StatefulWidget {
  const ServiceFormDialog({
    super.key,
    this.existingService,
  });

  final ServiceModel? existingService;

  static Future<void> show(
    BuildContext context, {
    ServiceModel? existingService,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => ServiceFormDialog(existingService: existingService),
    );
  }

  @override
  State<ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends State<ServiceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _durationController;

  bool get _isEditing => widget.existingService != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingService;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');
    _priceController = TextEditingController(
      text: existing != null ? existing.price.toStringAsFixed(2) : '',
    );
    _durationController = TextEditingController(
      text: existing != null ? existing.durationMinutes.toString() : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final businessProvider = context.read<BusinessProvider>();
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    final price = double.parse(_priceController.text.trim());
    final duration = int.parse(_durationController.text.trim());

    final bool success;
    if (_isEditing) {
      success = await businessProvider.updateService(
        widget.existingService!.copyWith(
          name: name,
          description: description,
          price: price,
          durationMinutes: duration,
        ),
      );
    } else {
      success = await businessProvider.addService(
        name: name,
        description: description,
        price: price,
        durationMinutes: duration,
      );
    }

    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<BusinessProvider>().isSubmitting;

    return AlertDialog(
      title: Text(_isEditing ? 'Edit Service' : 'Add Service'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                validator: (v) =>
                    Validators.requiredField(v, fieldName: 'Service name'),
                decoration: const InputDecoration(labelText: 'Service Name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                validator: (v) =>
                    Validators.requiredField(v, fieldName: 'Description'),
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: Validators.positivePrice,
                decoration: const InputDecoration(
                  labelText: 'Price',
                  prefixText: '\$ ',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _durationController,
                keyboardType: TextInputType.number,
                validator: Validators.positiveDuration,
                decoration: const InputDecoration(
                  labelText: 'Estimated Duration (minutes)',
                  suffixText: 'min',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: isSubmitting ? null : _save,
          child: isSubmitting
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(_isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
