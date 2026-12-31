import 'package:material_ui/material_ui.dart';

import 'caffeine_limit_settings_screen.dart';
import 'guide_screen.dart';
import 'profile_screen.dart';
import 'reminder_settings_screen.dart';

class AppPreferences {
  const AppPreferences({
    this.use24HourTime = false,
    this.compactView = false,
    this.analyticsOptIn = false,
  });

  final bool use24HourTime;
  final bool compactView;
  final bool analyticsOptIn;

  AppPreferences copyWith({
    bool? use24HourTime,
    bool? compactView,
    bool? analyticsOptIn,
  }) {
    return AppPreferences(
      use24HourTime: use24HourTime ?? this.use24HourTime,
      compactView: compactView ?? this.compactView,
      analyticsOptIn: analyticsOptIn ?? this.analyticsOptIn,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'use24HourTime': use24HourTime,
      'compactView': compactView,
      'analyticsOptIn': analyticsOptIn,
    };
  }

  static AppPreferences fromJson(Object? raw) {
    if (raw is! Map) {
      return const AppPreferences();
    }
    return AppPreferences(
      use24HourTime: raw['use24HourTime'] == true,
      compactView: raw['compactView'] == true,
      analyticsOptIn: raw['analyticsOptIn'] == true,
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.profile,
    required this.reminderSettings,
    required this.preferences,
    required this.themeMode,
    required this.onSaveProfile,
    required this.onSaveReminderSettings,
    required this.onSavePreferences,
    required this.onThemeModeChanged,
    this.onClearHistory,
    this.onResetPreferences,
    this.onSignOut,
  });

  final UserProfileData profile;
  final ReminderSettings reminderSettings;
  final AppPreferences preferences;
  final ThemeMode themeMode;
  final Future<void> Function(UserProfileData updated) onSaveProfile;
  final Future<void> Function(ReminderSettings settings) onSaveReminderSettings;
  final Future<void> Function(AppPreferences preferences) onSavePreferences;
  final Future<void> Function(ThemeMode mode) onThemeModeChanged;
  final VoidCallback? onClearHistory;
  final Future<void> Function()? onResetPreferences;
  final VoidCallback? onSignOut;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late UserProfileData _profile = widget.profile;
  late ReminderSettings _reminderSettings = widget.reminderSettings;
  late AppPreferences _preferences = widget.preferences;
  late ThemeMode _themeMode = widget.themeMode;

  Future<void> _updateTheme(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    await widget.onThemeModeChanged(mode);
  }

  Future<void> _updatePreferences(AppPreferences next) async {
    setState(() => _preferences = next);
    await widget.onSavePreferences(next);
  }

  Future<void> _updateReminders(ReminderSettings next) async {
    setState(() => _reminderSettings = next);
    await widget.onSaveReminderSettings(next);
  }

  Future<void> _updateProfile(UserProfileData next) async {
    setState(() => _profile = next);
    await widget.onSaveProfile(next);
  }

  Future<void> _confirmClearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all drink history?'),
        content: const Text(
          'This removes every logged drink from this device. '
          'Your profile and preferences will stay intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('settings_confirm_clear_history'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear history'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    widget.onClearHistory?.call();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Drink history cleared')),
      );
  }

  Future<void> _confirmResetPreferences() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset preferences?'),
        content: const Text(
          'This resets theme, reminders, privacy toggles, and display '
          'preferences back to defaults.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('settings_confirm_reset_prefs'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() {
      _themeMode = ThemeMode.system;
      _preferences = const AppPreferences();
      _reminderSettings = const ReminderSettings();
    });
    await widget.onResetPreferences?.call();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Preferences reset to defaults')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final displayName = _profile.name.trim().isEmpty
        ? 'Caffeine Log User'
        : _profile.name.trim();
    final displayEmail =
        _profile.email.trim().isEmpty ? 'No email added' : _profile.email.trim();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                // 1. Theme Settings
                const _SectionHeading(title: 'Theme Settings'),
                const SizedBox(height: 8),
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.palette_outlined, color: colors.primary),
                            const SizedBox(width: 10),
                            Text(
                              'Appearance',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SegmentedButton<ThemeMode>(
                          key: const ValueKey('settings_theme_selector'),
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text('System'),
                              icon: Icon(Icons.brightness_auto_rounded),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text('Light'),
                              icon: Icon(Icons.light_mode_outlined),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                              icon: Icon(Icons.dark_mode_outlined),
                            ),
                          ],
                          selected: {_themeMode},
                          onSelectionChanged: (selection) {
                            if (selection.isNotEmpty) {
                              _updateTheme(selection.first);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // 2. Notification Settings
                const SizedBox(height: 20),
                const _SectionHeading(title: 'Notifications'),
                const SizedBox(height: 8),
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Column(
                    children: [
                      ListTile(
                        key: const ValueKey('settings_reminders_tile'),
                        leading: Icon(
                          Icons.notifications_outlined,
                          color: colors.primary,
                        ),
                        title: const Text('Reminder Notifications'),
                        subtitle: Text(_reminderSettings.summaryText()),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ReminderSettingsScreen(
                                initialSettings: _reminderSettings,
                                onSaveSettings: _updateReminders,
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        key: const ValueKey('settings_limit_alerts_switch'),
                        secondary: Icon(
                          Icons.warning_amber_rounded,
                          color: colors.primary,
                        ),
                        title: const Text('Daily limit alerts'),
                        subtitle: const Text(
                          'Alert at 80% and 100% of your daily goal',
                        ),
                        value: _reminderSettings.limitAlertsEnabled,
                        onChanged: (value) => _updateReminders(
                          _reminderSettings.copyWith(
                            limitAlertsEnabled: value,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 3. Preferences
                const SizedBox(height: 20),
                const _SectionHeading(title: 'Preferences'),
                const SizedBox(height: 8),
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Column(
                    children: [
                      ListTile(
                        key: const ValueKey('settings_limit_goal_tile'),
                        leading: Icon(Icons.tune_rounded, color: colors.primary),
                        title: const Text('Caffeine Limit Goal'),
                        subtitle: Text(
                          'Daily goal: ${_profile.dailyCaffeineLimitMg} mg',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CaffeineLimitSettingsScreen(
                                currentLimitMg: _profile.dailyCaffeineLimitMg,
                                onSaveLimit: (limitMg) => _updateProfile(
                                  _profile.copyWith(
                                    dailyCaffeineLimitMg: limitMg,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        key: const ValueKey('settings_24h_switch'),
                        secondary: const Icon(Icons.schedule_rounded),
                        title: const Text('Use 24-hour time'),
                        subtitle: const Text(
                          'Preference saved for timestamps across the app',
                        ),
                        value: _preferences.use24HourTime,
                        onChanged: (value) => _updatePreferences(
                          _preferences.copyWith(use24HourTime: value),
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        key: const ValueKey('settings_compact_switch'),
                        secondary: const Icon(Icons.view_agenda_outlined),
                        title: const Text('Compact layout'),
                        subtitle: const Text(
                          'Use denser spacing for drink lists',
                        ),
                        value: _preferences.compactView,
                        onChanged: (value) => _updatePreferences(
                          _preferences.copyWith(compactView: value),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        key: const ValueKey('settings_health_info_tile'),
                        leading: const Icon(Icons.health_and_safety_outlined),
                        title: const Text('Health Information'),
                        subtitle: const Text(
                          'Caffeine education & responsible intake tips',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const GuideScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // 4. Profile Settings
                const SizedBox(height: 20),
                const _SectionHeading(title: 'Profile Settings'),
                const SizedBox(height: 8),
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Column(
                    children: [
                      ListTile(
                        key: const ValueKey('settings_profile_tile'),
                        leading: CircleAvatar(
                          backgroundColor: colors.primaryContainer,
                          child: Icon(
                            Icons.person_outline_rounded,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        title: Text(
                          displayName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(displayEmail),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      if (widget.onSignOut != null) ...[
                        const Divider(height: 1),
                        ListTile(
                          key: const ValueKey('settings_signout_tile'),
                          leading: Icon(
                            Icons.logout_rounded,
                            color: colors.error,
                          ),
                          title: Text(
                            'Sign out',
                            style: TextStyle(
                              color: colors.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onTap: () {
                            Navigator.of(context).pop();
                            widget.onSignOut?.call();
                          },
                        ),
                      ],
                    ],
                  ),
                ),

                // 5. Privacy Options
                const SizedBox(height: 20),
                const _SectionHeading(title: 'Privacy Options'),
                const SizedBox(height: 8),
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Column(
                    children: [
                      const ListTile(
                        leading: Icon(Icons.shield_outlined),
                        title: Text('Offline-only local storage'),
                        subtitle: Text(
                          'All drink logs and profile details stay on this '
                          'device. Passwords are never saved.',
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        key: const ValueKey('settings_analytics_switch'),
                        secondary: const Icon(Icons.analytics_outlined),
                        title: const Text('Anonymous usage diagnostics'),
                        subtitle: const Text(
                          'Local preference only (no server connected)',
                        ),
                        value: _preferences.analyticsOptIn,
                        onChanged: (value) => _updatePreferences(
                          _preferences.copyWith(analyticsOptIn: value),
                        ),
                      ),
                      if (widget.onClearHistory != null) ...[
                        const Divider(height: 1),
                        ListTile(
                          key: const ValueKey('settings_clear_history_tile'),
                          leading: Icon(
                            Icons.delete_outline_rounded,
                            color: colors.error,
                          ),
                          title: Text(
                            'Clear drink history',
                            style: TextStyle(
                              color: colors.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: const Text(
                            'Permanently delete logged drinks from this device',
                          ),
                          onTap: _confirmClearHistory,
                        ),
                      ],
                      if (widget.onResetPreferences != null) ...[
                        const Divider(height: 1),
                        ListTile(
                          key: const ValueKey('settings_reset_prefs_tile'),
                          leading: const Icon(Icons.restore_rounded),
                          title: const Text('Reset preferences'),
                          subtitle: const Text(
                            'Restore default theme, reminders, and privacy options',
                          ),
                          onTap: _confirmResetPreferences,
                        ),
                      ],
                    ],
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

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
