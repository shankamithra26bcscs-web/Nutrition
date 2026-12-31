import 'package:material_ui/material_ui.dart';

class _DrinkPreset {
  const _DrinkPreset({
    required this.name,
    required this.category,
    required this.caffeineMg,
    required this.icon,
  });

  final String name;
  final String category;
  final int caffeineMg;
  final IconData icon;
}

class AddDrinkScreen extends StatefulWidget {
  const AddDrinkScreen({
    super.key,
    required this.onAddDrink,
    this.todayTotalMg = 0,
    this.dailyLimitMg = 400,
  });

  final Future<void> Function({
    required String name,
    required String category,
    required int quantity,
    required int caffeineMg,
    required DateTime timestamp,
  }) onAddDrink;
  final int todayTotalMg;
  final int dailyLimitMg;

  @override
  State<AddDrinkScreen> createState() => _AddDrinkScreenState();
}

class _AddDrinkScreenState extends State<AddDrinkScreen> {
  final _formKey = GlobalKey<FormState>();
  final _presetSearchController = TextEditingController();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _mgController = TextEditingController();

  String _selectedCategory = 'Coffee';
  TimeOfDay _selectedTime = TimeOfDay.now();
  String? _selectedPresetName;

  static const categories = <String>[
    'Coffee',
    'Tea',
    'Energy Drinks',
    'Soft Drinks',
    'Other Caffeinated Beverages',
  ];

  static const _presets = <_DrinkPreset>[
    _DrinkPreset(
      name: 'Espresso',
      category: 'Coffee',
      caffeineMg: 63,
      icon: Icons.coffee_rounded,
    ),
    _DrinkPreset(
      name: 'Brewed Coffee',
      category: 'Coffee',
      caffeineMg: 95,
      icon: Icons.local_cafe_rounded,
    ),
    _DrinkPreset(
      name: 'Cappuccino',
      category: 'Coffee',
      caffeineMg: 75,
      icon: Icons.local_cafe_outlined,
    ),
    _DrinkPreset(
      name: 'Latte',
      category: 'Coffee',
      caffeineMg: 75,
      icon: Icons.coffee_outlined,
    ),
    _DrinkPreset(
      name: 'Cold Brew',
      category: 'Coffee',
      caffeineMg: 155,
      icon: Icons.ac_unit_rounded,
    ),
    _DrinkPreset(
      name: 'Green Tea',
      category: 'Tea',
      caffeineMg: 28,
      icon: Icons.emoji_food_beverage_rounded,
    ),
    _DrinkPreset(
      name: 'Black Tea',
      category: 'Tea',
      caffeineMg: 47,
      icon: Icons.emoji_food_beverage_outlined,
    ),
    _DrinkPreset(
      name: 'Cola',
      category: 'Soft Drinks',
      caffeineMg: 34,
      icon: Icons.local_drink_rounded,
    ),
    _DrinkPreset(
      name: 'Energy Drink',
      category: 'Energy Drinks',
      caffeineMg: 160,
      icon: Icons.bolt_rounded,
    ),
  ];

  @override
  void dispose() {
    _presetSearchController.dispose();
    _nameController.dispose();
    _quantityController.dispose();
    _mgController.dispose();
    super.dispose();
  }

  int get _quantity => int.tryParse(_quantityController.text.trim()) ?? 0;

  int get _unitMg => int.tryParse(_mgController.text.trim()) ?? 0;

  int get _computedTotalMg =>
      (_quantity > 0 && _unitMg > 0) ? _quantity * _unitMg : 0;

  String _formatTimeOfDay(TimeOfDay time) {
    final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour < 12 ? 'AM' : 'PM';
    return '$hour12:$minute $period';
  }

  void _selectPreset(_DrinkPreset preset) {
    setState(() {
      _selectedPresetName = preset.name;
      _nameController.text = preset.name;
      _selectedCategory = preset.category;
      _mgController.text = preset.caffeineMg.toString();
      _quantityController.text = '1';
    });
  }

  void _adjustQuantity(int delta) {
    final current = int.tryParse(_quantityController.text.trim()) ?? 1;
    final next = (current + delta).clamp(1, 20);
    setState(() {
      _quantityController.text = next.toString();
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final now = DateTime.now();
    final timestamp = DateTime(
      now.year,
      now.month,
      now.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    final name = _nameController.text.trim();
    final category = _selectedCategory;
    final quantity = _quantity;
    final totalMg = _computedTotalMg;

    await widget.onAddDrink(
      name: name,
      category: category,
      quantity: quantity,
      caffeineMg: totalMg,
      timestamp: timestamp,
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Added $quantity× $name ($totalMg mg)'),
        ),
      );

    setState(() {
      _nameController.clear();
      _quantityController.text = '1';
      _mgController.clear();
      _selectedCategory = 'Coffee';
      _selectedPresetName = null;
      _selectedTime = TimeOfDay.now();
    });
  }

  InputDecoration _fieldDecoration({
    required BuildContext context,
    required String label,
    String? hint,
    required IconData prefixIcon,
    String? suffixText,
    Widget? suffixIcon,
  }) {
    final colors = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(prefixIcon),
      suffixText: suffixText,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: colors.surface,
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final projectedTotal = widget.todayTotalMg + _computedTotalMg;
    final safeLimit = widget.dailyLimitMg > 0 ? widget.dailyLimitMg : 400;
    final isOverLimit = projectedTotal > safeLimit;
    final presetQuery = _presetSearchController.text.trim().toLowerCase();
    final filteredPresets = presetQuery.isEmpty
        ? _presets
        : _presets
            .where(
              (preset) =>
                  preset.name.toLowerCase().contains(presetQuery) ||
                  preset.category.toLowerCase().contains(presetQuery),
            )
            .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Add Drink')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                TextField(
                  key: const ValueKey('add_drink_search_field'),
                  controller: _presetSearchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search presets by name or category...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: presetQuery.isEmpty
                        ? null
                        : IconButton(
                            key: const ValueKey('add_drink_search_clear'),
                            tooltip: 'Clear search',
                            onPressed: () {
                              _presetSearchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                    filled: true,
                    fillColor: colors.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Quick presets',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                if (filteredPresets.isEmpty)
                  Text(
                    'No matching preset drinks. Enter a custom drink below.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final preset in filteredPresets)
                        ChoiceChip(
                          key: ValueKey('preset_${preset.name.toLowerCase()}'),
                          avatar: Icon(preset.icon, size: 18),
                          label: Text(
                            '${preset.name} · ${preset.caffeineMg} mg',
                          ),
                          selected: _selectedPresetName == preset.name,
                          onSelected: (_) => _selectPreset(preset),
                        ),
                    ],
                  ),
                const SizedBox(height: 22),
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Drink details',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const ValueKey('add_drink_name_field'),
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) {
                              if (_selectedPresetName != null) {
                                setState(() => _selectedPresetName = null);
                              }
                            },
                            decoration: _fieldDecoration(
                              context: context,
                              label: 'Drink Name',
                              hint: 'e.g., Iced Latte, Matcha',
                              prefixIcon: Icons.local_cafe_outlined,
                            ),
                            validator: (value) {
                              final trimmed = value?.trim() ?? '';
                              if (trimmed.isEmpty) {
                                return 'Please enter a drink name';
                              }
                              if (trimmed.length < 2) {
                                return 'Name must be at least 2 characters';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            key: ValueKey(
                              'add_drink_category_$_selectedCategory',
                            ),
                            initialValue: _selectedCategory,
                            decoration: _fieldDecoration(
                              context: context,
                              label: 'Category',
                              prefixIcon: Icons.category_outlined,
                            ),
                            items: [
                              for (final category in categories)
                                DropdownMenuItem(
                                  value: category,
                                  child: Text(category),
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedCategory = value);
                              }
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please select a category';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            key: const ValueKey('add_drink_quantity_field'),
                            controller: _quantityController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => setState(() {}),
                            decoration: _fieldDecoration(
                              context: context,
                              label: 'Quantity',
                              hint: '1',
                              prefixIcon: Icons.format_list_numbered_rounded,
                              suffixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    key: const ValueKey(
                                      'add_drink_quantity_decrement',
                                    ),
                                    tooltip: 'Decrease quantity',
                                    onPressed: () => _adjustQuantity(-1),
                                    icon: const Icon(Icons.remove_rounded),
                                  ),
                                  IconButton(
                                    key: const ValueKey(
                                      'add_drink_quantity_increment',
                                    ),
                                    tooltip: 'Increase quantity',
                                    onPressed: () => _adjustQuantity(1),
                                    icon: const Icon(Icons.add_rounded),
                                  ),
                                ],
                              ),
                            ),
                            validator: (value) {
                              final parsed = int.tryParse(value?.trim() ?? '');
                              if (parsed == null || parsed < 1 || parsed > 20) {
                                return 'Enter a quantity between 1 and 20';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            key: const ValueKey('add_drink_mg_field'),
                            controller: _mgController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            onChanged: (_) => setState(() {}),
                            decoration: _fieldDecoration(
                              context: context,
                              label: 'Caffeine Amount',
                              hint: '95',
                              prefixIcon: Icons.bolt_outlined,
                              suffixText: 'mg',
                            ),
                            validator: (value) {
                              final parsed = int.tryParse(value?.trim() ?? '');
                              if (parsed == null ||
                                  parsed < 1 ||
                                  parsed > 1000) {
                                return 'Enter a value between 1 and 1000 mg';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          InkWell(
                            key: const ValueKey('add_drink_time_button'),
                            onTap: _pickTime,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: colors.outlineVariant
                                      .withValues(alpha: 0.6),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Time logged',
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    _formatTimeOfDay(_selectedTime),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isOverLimit
                                  ? colors.errorContainer
                                  : colors.primaryContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _nameController.text.trim().isEmpty
                                            ? 'Caffeine amount (mg)'
                                            : _nameController.text.trim(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: isOverLimit
                                              ? colors.onErrorContainer
                                              : colors.onPrimaryContainer,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$_computedTotalMg mg',
                                        key: const ValueKey(
                                          'add_drink_total_preview',
                                        ),
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: isOverLimit
                                              ? colors.onErrorContainer
                                              : colors.onPrimaryContainer,
                                        ),
                                      ),
                                      Text(
                                        _computedTotalMg > 0
                                            ? '$_quantity × $_unitMg milligrams (mg)'
                                            : 'milligrams (mg)',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: (isOverLimit
                                                  ? colors.onErrorContainer
                                                  : colors.onPrimaryContainer)
                                              .withValues(alpha: 0.8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Today: ${widget.todayTotalMg} → '
                                    '$projectedTotal / $safeLimit mg',
                                    textAlign: TextAlign.right,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: isOverLimit
                                          ? colors.onErrorContainer
                                          : colors.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          FilledButton.icon(
                            key: const ValueKey('add_drink_submit_button'),
                            onPressed: _submit,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            icon: const Icon(Icons.add_rounded),
                            label: Text(
                              'Save Drink',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
