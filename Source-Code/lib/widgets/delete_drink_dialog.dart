import 'package:material_ui/material_ui.dart';

import '../models/caffeine_entry.dart';

Future<bool> confirmDeleteDrinkDialog(
  BuildContext context,
  CaffeineEntry entry,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final colors = Theme.of(dialogContext).colorScheme;
      final quantityText = entry.quantity > 1 ? ' (${entry.quantity}×)' : '';
      return AlertDialog(
        icon: Icon(
          Icons.delete_outline_rounded,
          color: colors.error,
        ),
        title: const Text('Delete drink?'),
        content: Text(
          'Are you sure you want to remove "${entry.name}"$quantityText '
          '(${entry.caffeineMg} mg) from your log? This cannot be undone.',
        ),
        actions: [
          TextButton(
            key: const ValueKey('cancel_delete_drink_button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirm_delete_drink_button'),
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );

  return confirmed ?? false;
}
