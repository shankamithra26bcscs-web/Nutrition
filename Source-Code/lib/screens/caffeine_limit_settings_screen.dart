import 'package:material_ui/material_ui.dart';

class _LimitPreset {
  const _LimitPreset({
    required this.label,
    required this.description,
    required this.limitMg,
  });

  final String label;
  final String description;
  final int limitMg;
}

class CaffeineLimitSettingsScreen extends StatefulWidget {
  const CaffeineLimitSettingsScreen({
    super.key,
    required this.currentLimitMg,
    required this.onSaveLimit,
  });

  static const int minLimitMg = 50;
  static const int maxLimitMg = 1000;
  static const int defaultLimitMg = 400;

  final int currentLimitMg;
  final Future<void> Function(int limitMg) onSaveLimit;

  @override
  State<CaffeineLimitSettingsScreen> createState() =>
      _CaffeineLimitSettingsScreenState();
}

class _CaffeineLimitSettingsScreenState
    extends State<CaffeineLimitSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _limitController;
  late int _selectedLimitMg;

  static const _presets = <_LimitPreset>[
    _LimitPreset(
      label: 'Low',
      description: 'Light caffeine intake',
      limitMg: 200,
    ),
    _LimitPreset(
      label: 'Moderate',
      description: 'Balanced daily goal',
      limitMg: 300,
    ),
    _LimitPreset(
      label: 'Standard',
      description: 'Typical adult guideline',
      limitMg: 400,
    ),
    _LimitPreset(
      label: 'Active',
      description: 'Higher tolerance goal',
      limitMg: 500,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedLimitMg = widget.currentLimitMg.clamp(
      CaffeineLimitSettingsScreen.minLimitMg,
      CaffeineLimitSettingsScreen.maxLimitMg,
    );
    _limitController = TextEditingController(
      text: _selectedLimitMg.toString(),
    );
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  void _applyLimit(int value) {
    final clamped = value.clamp(
      CaffeineLimitSettingsScreen.minLimitMg,
      CaffeineLimitSettingsScreen.maxLimitMg,
    );
    setState(() {
      _selectedLimitMg = clamped;
      _limitController.text = clamped.toString();
      _limitController.selection = TextSelection.fromPosition(
        TextPosition(offset: _limitController.text.length),
      );
    });
  }

  String _approxCupsText(int limitMg) {
    final cups = limitMg / 95.0;
    final formatted =
        cups == cups.roundToDouble() ? '${cups.round()}' : cups.toStringAsFixed(1);
    return '≈ $formatted cups of brewed coffee (95 mg each)';
  }

  Future<void> _saveGoal() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final parsed = int.parse(_limitController.text.trim());
    await widget.onSaveLimit(parsed);
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Daily caffeine goal set to $parsed mg'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sliderValue = _selectedLimitMg
        .clamp(
          CaffeineLimitSettingsScreen.minLimitMg,
          CaffeineLimitSettingsScreen.maxLimitMg,
        )
        .toDouble();

    return Scaffold(
      appBar: AppBar(title: const Text('Caffeine Limit Settings')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [colors.primary, colors.tertiary],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PERSONAL DAILY GOAL',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '$_selectedLimitMg mg',
                            key: const ValueKey('limit_settings_preview_mg'),
                            style: theme.textTheme.displaySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'per day',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _approxCupsText(_selectedLimitMg),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recommended presets',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final preset in _presets)
                              ChoiceChip(
                                key: ValueKey('limit_preset_${preset.limitMg}'),
                                label: Text(
                                  '${preset.label} · ${preset.limitMg} mg',
                                ),
                                selected: _selectedLimitMg == preset.limitMg,
                                onSelected: (_) => _applyLimit(preset.limitMg),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Adjust goal',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Slider(
                          key: const ValueKey('limit_settings_slider'),
                          value: sliderValue,
                          min: CaffeineLimitSettingsScreen.minLimitMg
                              .toDouble(),
                          max: CaffeineLimitSettingsScreen.maxLimitMg
                              .toDouble(),
                          divisions: 95,
                          label: '$_selectedLimitMg mg',
                          onChanged: (value) {
                            final rounded = (value / 10).round() * 10;
                            _applyLimit(rounded);
                          },
                        ),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('50 mg'),
                            Text('1000 mg'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Custom daily limit',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            key: const ValueKey('limit_settings_input_field'),
                            controller: _limitController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _saveGoal(),
                            onChanged: (value) {
                              final parsed = int.tryParse(value.trim());
                              if (parsed != null &&
                                  parsed >=
                                      CaffeineLimitSettingsScreen.minLimitMg &&
                                  parsed <=
                                      CaffeineLimitSettingsScreen.maxLimitMg) {
                                setState(() => _selectedLimitMg = parsed);
                              }
                            },
                            decoration: InputDecoration(
                              labelText: 'Daily Caffeine Limit',
                              hintText: '400',
                              prefixIcon: const Icon(Icons.bolt_outlined),
                              suffixText: 'mg',
                              filled: true,
                              fillColor: colors.surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: colors.outlineVariant
                                      .withValues(alpha: 0.6),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: colors.primary,
                                  width: 1.8,
                                ),
                              ),
                            ),
                            validator: (value) {
                              final parsed = int.tryParse(value?.trim() ?? '');
                              if (parsed == null ||
                                  parsed <
                                      CaffeineLimitSettingsScreen.minLimitMg ||
                                  parsed >
                                      CaffeineLimitSettingsScreen.maxLimitMg) {
                                return 'Enter a goal between 50 and 1000 mg';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            key: const ValueKey('save_caffeine_limit_button'),
                            onPressed: _saveGoal,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(Icons.check_rounded),
                            label: const Text('Save Goal'),
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            key: const ValueKey('reset_caffeine_limit_button'),
                            onPressed: () => _applyLimit(
                              CaffeineLimitSettingsScreen.defaultLimitMg,
                            ),
                            child: const Text('Reset to default (400 mg)'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'General reference: up to 400 mg per day is commonly '
                        'cited for most healthy adults. Your personal limit '
                        'updates progress bars and reports across the app.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
