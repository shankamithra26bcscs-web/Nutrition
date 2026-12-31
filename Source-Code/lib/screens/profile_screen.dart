import 'package:material_ui/material_ui.dart';

import 'caffeine_limit_settings_screen.dart';
import 'guide_screen.dart';
import 'reminder_settings_screen.dart';
import 'settings_screen.dart';

class UserProfileData {
  const UserProfileData({
    required this.name,
    required this.email,
    this.phone = '',
    this.bio = '',
    this.dailyCaffeineLimitMg = 400,
  });

  final String name;
  final String email;
  final String phone;
  final String bio;
  final int dailyCaffeineLimitMg;

  UserProfileData copyWith({
    String? name,
    String? email,
    String? phone,
    String? bio,
    int? dailyCaffeineLimitMg,
  }) {
    return UserProfileData(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      dailyCaffeineLimitMg: dailyCaffeineLimitMg ?? this.dailyCaffeineLimitMg,
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.onSave,
    this.onSignOut,
    this.reminderSettings = const ReminderSettings(),
    this.onSaveReminderSettings,
    this.preferences = const AppPreferences(),
    this.onSavePreferences,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged,
    this.onClearHistory,
    this.onResetPreferences,
  });

  final UserProfileData profile;
  final Future<void> Function(UserProfileData updated) onSave;
  final VoidCallback? onSignOut;
  final ReminderSettings reminderSettings;
  final Future<void> Function(ReminderSettings settings)?
      onSaveReminderSettings;
  final AppPreferences preferences;
  final Future<void> Function(AppPreferences preferences)? onSavePreferences;
  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode mode)? onThemeModeChanged;
  final VoidCallback? onClearHistory;
  final Future<void> Function()? onResetPreferences;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _limitController;
  late final TextEditingController _bioController;

  bool _isEditing = false;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phonePattern = RegExp(r'^[0-9+\-()\s]{7,20}$');

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _emailController = TextEditingController(text: widget.profile.email);
    _phoneController = TextEditingController(text: widget.profile.phone);
    _limitController = TextEditingController(
      text: widget.profile.dailyCaffeineLimitMg.toString(),
    );
    _bioController = TextEditingController(text: widget.profile.bio);
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isEditing && oldWidget.profile != widget.profile) {
      _syncControllersFromWidget();
    }
  }

  void _syncControllersFromWidget() {
    _nameController.text = widget.profile.name;
    _emailController.text = widget.profile.email;
    _phoneController.text = widget.profile.phone;
    _limitController.text = widget.profile.dailyCaffeineLimitMg.toString();
    _bioController.text = widget.profile.bio;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _limitController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return 'CL';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _startEditing() {
    _syncControllersFromWidget();
    setState(() => _isEditing = true);
  }

  void _cancelEditing() {
    _syncControllersFromWidget();
    setState(() => _isEditing = false);
  }

  Future<void> _saveChanges() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final parsedLimit = int.tryParse(_limitController.text.trim()) ??
        widget.profile.dailyCaffeineLimitMg;

    final updated = widget.profile.copyWith(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      bio: _bioController.text.trim(),
      dailyCaffeineLimitMg: parsedLimit,
    );

    await widget.onSave(updated);

    if (!mounted) {
      return;
    }
    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Profile updated')),
      );
  }

  InputDecoration _fieldDecoration({
    required BuildContext context,
    required String label,
    required String hint,
    required IconData prefixIcon,
  }) {
    final colors = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(prefixIcon),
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final profile = widget.profile;
    final displayName =
        profile.name.trim().isEmpty ? 'Caffeine Log User' : profile.name.trim();
    final displayEmail =
        profile.email.trim().isEmpty ? 'No email added' : profile.email.trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (!_isEditing) ...[
            if (widget.onSaveReminderSettings != null &&
                widget.onSavePreferences != null &&
                widget.onThemeModeChanged != null)
              IconButton(
                key: const ValueKey('profile_settings_button'),
                tooltip: 'Settings',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SettingsScreen(
                        profile: widget.profile,
                        reminderSettings: widget.reminderSettings,
                        preferences: widget.preferences,
                        themeMode: widget.themeMode,
                        onSaveProfile: widget.onSave,
                        onSaveReminderSettings: widget.onSaveReminderSettings!,
                        onSavePreferences: widget.onSavePreferences!,
                        onThemeModeChanged: widget.onThemeModeChanged!,
                        onClearHistory: widget.onClearHistory,
                        onResetPreferences: widget.onResetPreferences,
                        onSignOut: widget.onSignOut,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.settings_outlined),
              ),
            TextButton.icon(
              key: const ValueKey('profile_edit_button'),
              onPressed: _startEditing,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit'),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [colors.primary, colors.tertiary],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: Colors.white.withValues(alpha: 0.22),
                        child: Text(
                          _initials(displayName),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              displayEmail,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Daily goal: ${profile.dailyCaffeineLimitMg} mg',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (!_isEditing) ...[
                  Card(
                    margin: EdgeInsets.zero,
                    color: colors.surfaceContainerLow,
                    child: ListTile(
                      key: const ValueKey('profile_limit_settings_tile'),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          color: colors.onPrimaryContainer,
                          size: 20,
                        ),
                      ),
                      title: const Text(
                        'Caffeine Limit Settings',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        'Daily tracking goal: ${profile.dailyCaffeineLimitMg} mg',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CaffeineLimitSettingsScreen(
                              currentLimitMg: profile.dailyCaffeineLimitMg,
                              onSaveLimit: (limitMg) => widget.onSave(
                                widget.profile.copyWith(
                                  dailyCaffeineLimitMg: limitMg,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (widget.onSaveReminderSettings != null) ...[
                    const SizedBox(height: 12),
                    Card(
                      margin: EdgeInsets.zero,
                      color: colors.surfaceContainerLow,
                      child: ListTile(
                        key: const ValueKey('profile_reminders_tile'),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.notifications_outlined,
                            color: colors.onPrimaryContainer,
                            size: 20,
                          ),
                        ),
                        title: const Text(
                          'Reminder Notifications',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(widget.reminderSettings.summaryText()),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ReminderSettingsScreen(
                                initialSettings: widget.reminderSettings,
                                onSaveSettings: widget.onSaveReminderSettings!,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Card(
                    margin: EdgeInsets.zero,
                    color: colors.surfaceContainerLow,
                    child: ListTile(
                      key: const ValueKey('profile_health_guide_tile'),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.health_and_safety_outlined,
                          color: colors.onPrimaryContainer,
                          size: 20,
                        ),
                      ),
                      title: const Text(
                        'Health Information',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text(
                        'Caffeine guide & responsible consumption tips',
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
                  ),
                  const SizedBox(height: 16),
                ],
                Card(
                  margin: EdgeInsets.zero,
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: _isEditing
                        ? _buildEditForm(context)
                        : _buildDetailsView(context),
                  ),
                ),
                if (widget.onSignOut != null && !_isEditing) ...[
                  const SizedBox(height: 16),
                  Card(
                    margin: EdgeInsets.zero,
                    color: colors.surfaceContainerLow,
                    child: ListTile(
                      key: const ValueKey('profile_signout_tile'),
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
                      subtitle: const Text(
                        'Return to the login screen on this device',
                      ),
                      onTap: widget.onSignOut,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailsView(BuildContext context) {
    final theme = Theme.of(context);
    final profile = widget.profile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Personal Information',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        _ProfileInfoRow(
          icon: Icons.person_outline_rounded,
          label: 'Full Name',
          value: profile.name.trim().isEmpty ? 'Not set' : profile.name.trim(),
        ),
        const Divider(height: 24),
        _ProfileInfoRow(
          icon: Icons.email_outlined,
          label: 'Email',
          value:
              profile.email.trim().isEmpty ? 'Not set' : profile.email.trim(),
        ),
        const Divider(height: 24),
        _ProfileInfoRow(
          icon: Icons.phone_outlined,
          label: 'Phone',
          value:
              profile.phone.trim().isEmpty ? 'Not set' : profile.phone.trim(),
        ),
        const Divider(height: 24),
        _ProfileInfoRow(
          icon: Icons.local_cafe_outlined,
          label: 'Daily Caffeine Limit',
          value: '${profile.dailyCaffeineLimitMg} mg',
        ),
        const Divider(height: 24),
        _ProfileInfoRow(
          icon: Icons.notes_rounded,
          label: 'Bio / Notes',
          value: profile.bio.trim().isEmpty
              ? 'Add a favorite drink or habit goal'
              : profile.bio.trim(),
        ),
        const SizedBox(height: 20),
        FilledButton.tonalIcon(
          key: const ValueKey('profile_edit_personal_button'),
          onPressed: _startEditing,
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit Personal Info'),
        ),
      ],
    );
  }

  Widget _buildEditForm(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Edit Personal Information',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const ValueKey('profile_name_field'),
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              context: context,
              label: 'Full Name',
              hint: 'Enter your name',
              prefixIcon: Icons.person_outline_rounded,
            ),
            validator: (value) {
              final trimmed = value?.trim() ?? '';
              if (trimmed.isEmpty) {
                return 'Please enter your name';
              }
              if (trimmed.length < 2) {
                return 'Name must be at least 2 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const ValueKey('profile_email_field'),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            decoration: _fieldDecoration(
              context: context,
              label: 'Email',
              hint: 'you@example.com',
              prefixIcon: Icons.email_outlined,
            ),
            validator: (value) {
              final trimmed = value?.trim() ?? '';
              if (trimmed.isEmpty) {
                return 'Please enter your email';
              }
              if (!_emailPattern.hasMatch(trimmed)) {
                return 'Please enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const ValueKey('profile_phone_field'),
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              context: context,
              label: 'Phone (optional)',
              hint: '+1 555 010 2030',
              prefixIcon: Icons.phone_outlined,
            ),
            validator: (value) {
              final trimmed = value?.trim() ?? '';
              if (trimmed.isNotEmpty && !_phonePattern.hasMatch(trimmed)) {
                return 'Please enter a valid phone number';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const ValueKey('profile_limit_field'),
            controller: _limitController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              context: context,
              label: 'Daily Caffeine Limit (mg)',
              hint: '400',
              prefixIcon: Icons.local_cafe_outlined,
            ),
            validator: (value) {
              final parsed = int.tryParse(value?.trim() ?? '');
              if (parsed == null || parsed < 50 || parsed > 1000) {
                return 'Enter a value between 50 and 1000 mg';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const ValueKey('profile_bio_field'),
            controller: _bioController,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            decoration: _fieldDecoration(
              context: context,
              label: 'Bio / Notes (optional)',
              hint: 'Favorite drink or daily caffeine goal',
              prefixIcon: Icons.notes_rounded,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('profile_cancel_button'),
                  onPressed: _cancelEditing,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const ValueKey('profile_save_button'),
                  onPressed: _saveChanges,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 20,
            color: colors.onPrimaryContainer,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
