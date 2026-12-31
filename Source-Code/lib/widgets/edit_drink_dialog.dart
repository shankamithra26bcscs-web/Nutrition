import 'package:material_ui/material_ui.dart';

import '../models/caffeine_entry.dart';

Future<CaffeineEntry?> showEditDrinkDialog(
  BuildContext context,
  CaffeineEntry entry,
) {
  return showDialog<CaffeineEntry>(
    context: context,
    builder: (_) => EditDrinkDialog(entry: entry),
  );
}

class EditDrinkDialog extends StatefulWidget {
  const EditDrinkDialog({
    super.key,
    required this.entry,
  });

  final CaffeineEntry entry;

  @override
  State<EditDrinkDialog> createState() => _EditDrinkDialogState();
}

class _EditDrinkDialogState extends State<EditDrinkDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _caffeineController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.entry.name);
    _quantityController = TextEditingController(
      text: widget.entry.quantity.toString(),
    );
    _caffeineController = TextEditingController(
      text: widget.entry.caffeineMg.toString(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _caffeineController.dispose();
    super.dispose();
  }

  void _adjustQuantity(int delta) {
    final current = int.tryParse(_quantityController.text.trim()) ?? 1;
    final next = (current + delta).clamp(1, 20);
    setState(() {
      _quantityController.text = next.toString();
    });
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final updated = widget.entry.copyWith(
      name: _nameController.text.trim(),
      quantity: int.parse(_quantityController.text.trim()),
      caffeineMg: int.parse(_caffeineController.text.trim()),
    );
    Navigator.of(context).pop(updated);
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData prefixIcon,
    String? suffixText,
    Widget? suffixIcon,
  }) {
    final colors = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(prefixIcon),
      suffixText: suffixText,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: colors.surfaceContainerLow,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: colors.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.primary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.error, width: 1.8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit drink details'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const ValueKey('edit_drink_name_field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: _fieldDecoration(
                  label: 'Drink name',
                  prefixIcon: Icons.local_cafe_outlined,
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Enter a drink name';
                  }
                  if (trimmed.length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('edit_drink_quantity_field'),
                controller: _quantityController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: _fieldDecoration(
                  label: 'Quantity',
                  prefixIcon: Icons.format_list_numbered_rounded,
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: const ValueKey('edit_drink_quantity_decrement'),
                        tooltip: 'Decrease quantity',
                        onPressed: () => _adjustQuantity(-1),
                        icon: const Icon(Icons.remove_rounded),
                      ),
                      IconButton(
                        key: const ValueKey('edit_drink_quantity_increment'),
                        tooltip: 'Increase quantity',
                        onPressed: () => _adjustQuantity(1),
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                ),
                validator: (value) {
                  final quantity = int.tryParse(value?.trim() ?? '');
                  if (quantity == null || quantity < 1 || quantity > 20) {
                    return 'Enter a quantity between 1 and 20';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('edit_drink_caffeine_field'),
                controller: _caffeineController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
                decoration: _fieldDecoration(
                  label: 'Caffeine amount (mg)',
                  prefixIcon: Icons.bolt_outlined,
                  suffixText: 'mg',
                ),
                validator: (value) {
                  final caffeineMg = int.tryParse(value?.trim() ?? '');
                  if (caffeineMg == null || caffeineMg < 1) {
                    return 'Enter a caffeine amount greater than 0';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('save_drink_edit_button'),
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
