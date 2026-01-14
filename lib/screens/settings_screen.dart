import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';

import '../app.dart';
import '../services/app_lock_service.dart';
import '../services/notification_service.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  SettingsService get _settings => widget.services.settingsService;
  NotificationService get _notifications =>
      widget.services.notificationService;
  AppLockService get _lock => widget.services.appLockService;

  late bool _appLockEnabled;
  late bool _reminderEnabled;
  TimeOfDay? _reminderTime;

  @override
  void initState() {
    super.initState();
    _appLockEnabled = _settings.isAppLockEnabled();
    _reminderEnabled = _settings.isReminderEnabled();
    _reminderTime = _settings.reminderTime() ??
        const TimeOfDay(hour: 20, minute: 0);
  }

  Future<void> _toggleAppLock(bool enabled) async {
    if (enabled) {
      final pin = await _ensurePinIfNeeded();
      if (!pin) {
        return;
      }
    }
    setState(() {
      _appLockEnabled = enabled;
    });
    _settings.setAppLockEnabled(enabled);
    await _lock.setSecureScreen(enabled);
    if (!enabled) {
      _lock.unlock();
    }
  }

  Future<bool> _ensurePinIfNeeded() async {
    final supportsBio = await _lock.canCheckBiometrics();
    final supported = await _lock.isDeviceSupported();
    if (supportsBio && supported) {
      final choice = await showDialog<_AppLockChoice>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Enable App Lock'),
          content: const Text('Choose a lock method.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, _AppLockChoice.pin),
              child: const Text('Use PIN'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, _AppLockChoice.biometrics),
              child: const Text('Use Biometrics'),
            ),
          ],
        ),
      );
      if (choice == _AppLockChoice.pin) {
        return _promptForPin();
      }
      return true;
    }
    return _promptForPin();
  }

  Future<bool> _promptForPin() async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set a PIN'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          maxLength: 6,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: '4-6 digits',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final pin = controller.text.trim();
      if (pin.length >= 4 && pin.length <= 6) {
        _lock.setPin(pin);
        return true;
      }
    }
    return false;
  }

  Future<void> _toggleReminder(bool enabled) async {
    final hasPermission = await _notifications.hasPermission();
    if (enabled && !hasPermission) {
      final granted = await _notifications.requestPermission();
      if (!granted) {
        if (mounted) {
          await showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Enable notifications'),
              content: const Text(
                'Notifications are disabled. Open system settings to enable daily reminders.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Not now'),
                ),
                FilledButton(
                  onPressed: () {
                    AppSettings.openAppSettings(type: AppSettingsType.notification);
                    Navigator.pop(context);
                  },
                  child: const Text('Open Settings'),
                ),
              ],
            ),
          );
        }
        return;
      }
    }
    setState(() {
      _reminderEnabled = enabled;
    });
    _settings.setReminderEnabled(enabled);
    if (enabled) {
      await _notifications.scheduleDailyReminder(_reminderTime!);
    } else {
      await _notifications.cancelDailyReminder();
    }
  }

  Future<void> _pickReminderTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? const TimeOfDay(hour: 20, minute: 0),
    );
    if (time != null) {
      setState(() {
        _reminderTime = time;
      });
      _settings.setReminderTime(time);
      if (_reminderEnabled) {
        await _notifications.scheduleDailyReminder(time);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Security', style: Theme.of(context).textTheme.titleMedium),
          SwitchListTile(
            title: const Text('Enable App Lock'),
            subtitle: const Text('Require biometrics or PIN to unlock.'),
            value: _appLockEnabled,
            onChanged: _toggleAppLock,
          ),
          if (_appLockEnabled)
            ListTile(
              title: const Text('Change PIN'),
              onTap: _promptForPin,
            ),
          const SizedBox(height: 16),
          Text('Daily Reminder', style: Theme.of(context).textTheme.titleMedium),
          SwitchListTile(
            title: const Text('Daily Reminder'),
            subtitle: const Text('Schedule a daily prompt to write.'),
            value: _reminderEnabled,
            onChanged: _toggleReminder,
          ),
          ListTile(
            title: const Text('Reminder Time'),
            subtitle: Text(_reminderTime?.format(context) ?? 'Not set'),
            onTap: _reminderEnabled ? _pickReminderTime : null,
          ),
          const SizedBox(height: 16),
          Text('Export', style: Theme.of(context).textTheme.titleMedium),
          ListTile(
            title: const Text('Export entries'),
            subtitle: const Text('Share a TXT file of all entries.'),
            onTap: () async {
              final entries = widget.services.entryService.allEntries();
              await widget.services.exportService.exportEntries(entries);
            },
          ),
          const SizedBox(height: 16),
          Text('Privacy', style: Theme.of(context).textTheme.titleMedium),
          ListTile(
            title: const Text('Privacy Details'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrivacyScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

enum _AppLockChoice { biometrics, pin }

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'All entries are stored locally on your device.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 12),
            Text(
              'No account. No cloud. No data collected.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 12),
            Text(
              'Export is optional and user-initiated.',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
