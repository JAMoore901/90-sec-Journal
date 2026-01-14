import 'package:flutter/material.dart';

import '../storage/hive_storage.dart';
import '../utils/date_utils.dart';

class SettingsService {
  SettingsService(this._storage);

  final HiveStorage _storage;

  Box get _box => _storage.settingsBox!;

  static const _promptOverrideKey = 'promptOverrides';
  static const _recentPromptsKey = 'recentPrompts';
  static const _appLockEnabledKey = 'appLockEnabled';
  static const _pinKey = 'appLockPin';
  static const _reminderEnabledKey = 'reminderEnabled';
  static const _reminderTimeKey = 'reminderTime';

  String? promptOverrideForDate(DateTime date) {
    final map = Map<String, dynamic>.from(
      _box.get(_promptOverrideKey, defaultValue: <String, dynamic>{}),
    );
    return map[formatDate(date)] as String?;
  }

  void setPromptOverride(DateTime date, String promptId) {
    final map = Map<String, dynamic>.from(
      _box.get(_promptOverrideKey, defaultValue: <String, dynamic>{}),
    );
    map[formatDate(date)] = promptId;
    _box.put(_promptOverrideKey, map);
  }

  List<String> recentPromptIds() {
    final list = _box.get(_recentPromptsKey, defaultValue: <String>[]);
    return List<String>.from(list as List);
  }

  void trackRecentPrompt(String promptId) {
    final list = recentPromptIds();
    list.remove(promptId);
    list.insert(0, promptId);
    if (list.length > 10) {
      list.removeRange(10, list.length);
    }
    _box.put(_recentPromptsKey, list);
  }

  bool isAppLockEnabled() {
    return _box.get(_appLockEnabledKey, defaultValue: false) as bool;
  }

  void setAppLockEnabled(bool enabled) {
    _box.put(_appLockEnabledKey, enabled);
  }

  String? appLockPin() {
    return _box.get(_pinKey) as String?;
  }

  void setAppLockPin(String pin) {
    _box.put(_pinKey, pin);
  }

  bool isReminderEnabled() {
    return _box.get(_reminderEnabledKey, defaultValue: false) as bool;
  }

  void setReminderEnabled(bool enabled) {
    _box.put(_reminderEnabledKey, enabled);
  }

  TimeOfDay? reminderTime() {
    final value = _box.get(_reminderTimeKey) as String?;
    if (value == null) {
      return null;
    }
    final parts = value.split(':');
    if (parts.length != 2) {
      return null;
    }
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 20,
      minute: int.tryParse(parts[1]) ?? 0,
    );
  }

  void setReminderTime(TimeOfDay time) {
    final value = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    _box.put(_reminderTimeKey, value);
  }
}
