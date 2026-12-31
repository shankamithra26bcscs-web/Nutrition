import 'package:material_ui/material_ui.dart';

class ReminderSettings {
  const ReminderSettings({
    this.dailyReminderEnabled = false,
    this.dailyReminderHour = 10,
    this.dailyReminderMinute = 0,
    this.loggingFrequency = 'Once daily',
    this.activeWeekdays = const [1, 2, 3, 4, 5, 6, 7],
    this.cutoffReminderEnabled = false,
    this.cutoffReminderHour = 16,
    this.cutoffReminderMinute = 0,
    this.limitAlertsEnabled = true,
  });

  static const frequencyOptions = <String>[
    'Once daily',
    'Twice daily',
    'Three times daily',
  ];

  final bool dailyReminderEnabled;
  final int dailyReminderHour;
  final int dailyReminderMinute;
  final String loggingFrequency;
  final List<int> activeWeekdays;
  final bool cutoffReminderEnabled;
  final int cutoffReminderHour;
  final int cutoffReminderMinute;
  final bool limitAlertsEnabled;

  TimeOfDay get dailyReminderTime =>
      TimeOfDay(hour: dailyReminderHour, minute: dailyReminderMinute);

  TimeOfDay get cutoffReminderTime =>
      TimeOfDay(hour: cutoffReminderHour, minute: cutoffReminderMinute);

  ReminderSettings copyWith({
    bool? dailyReminderEnabled,
    int? dailyReminderHour,
    int? dailyReminderMinute,
    String? loggingFrequency,
    List<int>? activeWeekdays,
    bool? cutoffReminderEnabled,
    int? cutoffReminderHour,
    int? cutoffReminderMinute,
    bool? limitAlertsEnabled,
  }) {
    return ReminderSettings(
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      dailyReminderHour: dailyReminderHour ?? this.dailyReminderHour,
      dailyReminderMinute: dailyReminderMinute ?? this.dailyReminderMinute,
      loggingFrequency: loggingFrequency ?? this.loggingFrequency,
      activeWeekdays: activeWeekdays ?? this.activeWeekdays,
      cutoffReminderEnabled:
          cutoffReminderEnabled ?? this.cutoffReminderEnabled,
      cutoffReminderHour: cutoffReminderHour ?? this.cutoffReminderHour,
      cutoffReminderMinute: cutoffReminderMinute ?? this.cutoffReminderMinute,
      limitAlertsEnabled: limitAlertsEnabled ?? this.limitAlertsEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dailyReminderEnabled': dailyReminderEnabled,
      'dailyReminderHour': dailyReminderHour,
      'dailyReminderMinute': dailyReminderMinute,
      'loggingFrequency': loggingFrequency,
      'activeWeekdays': activeWeekdays,
      'cutoffReminderEnabled': cutoffReminderEnabled,
      'cutoffReminderHour': cutoffReminderHour,
      'cutoffReminderMinute': cutoffReminderMinute,
      'limitAlertsEnabled': limitAlertsEnabled,
    };
  }

  static ReminderSettings fromJson(Object? raw) {
    if (raw is! Map) {
      return const ReminderSettings();
    }
    final freqRaw = raw['loggingFrequency'];
    final daysRaw = raw['activeWeekdays'];
    final parsedDays = daysRaw is List
        ? daysRaw.whereType<int>().where((d) => d >= 1 && d <= 7).toList()
        : const [1, 2, 3, 4, 5, 6, 7];

    return ReminderSettings(
      dailyReminderEnabled: raw['dailyReminderEnabled'] == true,
      dailyReminderHour:
          raw['dailyReminderHour'] is int ? raw['dailyReminderHour'] as int : 10,
      dailyReminderMinute: raw['dailyReminderMinute'] is int
          ? raw['dailyReminderMinute'] as int
          : 0,
      loggingFrequency: freqRaw is String && frequencyOptions.contains(freqRaw)
          ? freqRaw
          : 'Once daily',
      activeWeekdays:
          parsedDays.isEmpty ? const [1, 2, 3, 4, 5, 6, 7] : parsedDays,
      cutoffReminderEnabled: raw['cutoffReminderEnabled'] == true,
      cutoffReminderHour: raw['cutoffReminderHour'] is int
          ? raw['cutoffReminderHour'] as int
          : 16,
      cutoffReminderMinute: raw['cutoffReminderMinute'] is int
          ? raw['cutoffReminderMinute'] as int
          : 0,
      limitAlertsEnabled: raw['limitAlertsEnabled'] != false,
    );
  }

  String summaryText() {
    final enabled = <String>[];
    if (dailyReminderEnabled) {
      enabled.add('Daily ($loggingFrequency)');
    }
    if (cutoffReminderEnabled) {
      enabled.add('Cutoff');
    }
    if (limitAlertsEnabled) {
      enabled.add('Goal alerts');
    }
    if (enabled.isEmpty) {
      return 'All reminders off';
    }
    return '${enabled.join(' · ')} active';
  }
}

class ReminderSettingsScreen extends StatefulWidget {
  const ReminderSettingsScreen({
    super.key,
    required this.initialSettings,
    required this.onSaveSettings,
  });

  final ReminderSettings initialSettings;
  final Future<void> Function(ReminderSettings settings) onSaveSettings;

  @override
  State<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends State<ReminderSettingsScreen> {
  static const _weekdayLabels = <int, String>{
    1: 'M',
    2: 'T',
    3: 'W',
    4: 'T',
    5: 'F',
    6: 'S',
    7: 'S',
  };

  late ReminderSettings _settings = widget.initialSettings;

  String _formatTime(TimeOfDay time) {
    final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour < 12 ? 'AM' : 'PM';
    return '$hour12:$minute $period';
  }

  Future<void> _pickDailyTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _settings.dailyReminderTime,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _settings = _settings.copyWith(
        dailyReminderHour: picked.hour,
        dailyReminderMinute: picked.minute,
      );
    });
  }

  Future<void> _pickCutoffTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _settings.cutoffReminderTime,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _settings = _settings.copyWith(
        cutoffReminderHour: picked.hour,
        cutoffReminderMinute: picked.minute,
      );
    });
  }

  void _toggleWeekday(int weekday) {
    final current = List<int>.of(_settings.activeWeekdays);
    if (current.contains(weekday)) {
      if (current.length == 1) {
        return; // Keep at least one day selected.
      }
      current.remove(weekday);
    } else {
      current.add(weekday);
      current.sort();
    }
    setState(() {
      _settings = _settings.copyWith(activeWeekdays: current);
    });
  }

  void _previewReminder() {
    final message = _settings.dailyReminderEnabled
        ? 'Reminder preview: Time for a quick check-in! Log your coffee, tea, or energy drink (${_settings.loggingFrequency.toLowerCase()}).'
        : (_settings.cutoffReminderEnabled
            ? 'Reminder preview: Time to wrap up caffeine for better sleep!'
            : 'Reminder preview: Don’t forget to log today’s drinks in Caffeine Log.');
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    await widget.onSaveSettings(_settings);
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Reminder settings saved')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Reminder Notifications')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SwitchListTile(
                        key: const ValueKey('daily_reminder_switch'),
                        secondary: Icon(
                          Icons.notifications_active_outlined,
                          color: colors.primary,
                        ),
                        title: const Text(
                          'Daily logging reminder',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Build the habit of recording your drinks regularly',
                        ),
                        value: _settings.dailyReminderEnabled,
                        onChanged: (value) {
                          setState(() {
                            _settings = _settings.copyWith(
                              dailyReminderEnabled: value,
                            );
                          });
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        key: const ValueKey('daily_reminder_time_tile'),
                        enabled: _settings.dailyReminderEnabled,
                        leading: const Icon(Icons.schedule_rounded),
                        title: const Text('Start reminder time'),
                        trailing: Text(
                          _formatTime(_settings.dailyReminderTime),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: _settings.dailyReminderEnabled
                                ? colors.primary
                                : colors.onSurfaceVariant,
                          ),
                        ),
                        onTap: _settings.dailyReminderEnabled
                            ? _pickDailyTime
                            : null,
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Frequency',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final option
                                    in ReminderSettings.frequencyOptions)
                                  ChoiceChip(
                                    key: ValueKey(
                                      'reminder_freq_${option.toLowerCase()}',
                                    ),
                                    label: Text(option),
                                    selected:
                                        _settings.loggingFrequency == option,
                                    onSelected: _settings.dailyReminderEnabled
                                        ? (_) {
                                            setState(() {
                                              _settings = _settings.copyWith(
                                                loggingFrequency: option,
                                              );
                                            });
                                          }
                                        : null,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Repeat days',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final entry in _weekdayLabels.entries)
                                  FilterChip(
                                    key: ValueKey('reminder_day_${entry.key}'),
                                    label: Text(entry.value),
                                    showCheckmark: false,
                                    selected: _settings.activeWeekdays
                                        .contains(entry.key),
                                    onSelected: _settings.dailyReminderEnabled
                                        ? (_) => _toggleWeekday(entry.key)
                                        : null,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Column(
                    children: [
                      SwitchListTile(
                        key: const ValueKey('cutoff_reminder_switch'),
                        secondary: Icon(
                          Icons.bedtime_outlined,
                          color: colors.primary,
                        ),
                        title: const Text(
                          'Caffeine cutoff reminder',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Set an afternoon cutoff to support better sleep',
                        ),
                        value: _settings.cutoffReminderEnabled,
                        onChanged: (value) {
                          setState(() {
                            _settings = _settings.copyWith(
                              cutoffReminderEnabled: value,
                            );
                          });
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        key: const ValueKey('cutoff_reminder_time_tile'),
                        enabled: _settings.cutoffReminderEnabled,
                        leading: const Icon(Icons.schedule_rounded),
                        title: const Text('Cutoff time'),
                        trailing: Text(
                          _formatTime(_settings.cutoffReminderTime),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: _settings.cutoffReminderEnabled
                                ? colors.primary
                                : colors.onSurfaceVariant,
                          ),
                        ),
                        onTap: _settings.cutoffReminderEnabled
                            ? _pickCutoffTime
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: SwitchListTile(
                    key: const ValueKey('limit_alerts_switch'),
                    secondary: Icon(
                      Icons.warning_amber_rounded,
                      color: colors.primary,
                    ),
                    title: const Text(
                      'Daily limit alerts',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'Show an in-app alert when you reach 80% or exceed 100% of your daily goal',
                    ),
                    value: _settings.limitAlertsEnabled,
                    onChanged: (value) {
                      setState(() {
                        _settings = _settings.copyWith(
                          limitAlertsEnabled: value,
                        );
                      });
                    },
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  key: const ValueKey('preview_reminder_button'),
                  onPressed: _previewReminder,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.notifications_outlined),
                  label: const Text('Preview Reminder'),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  key: const ValueKey('save_reminders_button'),
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Save Reminders'),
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
                        'Preferences are saved offline on this device. '
                        'In-app limit alerts work immediately when logging drinks; '
                        'background OS push notifications require a native notification plugin.',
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
