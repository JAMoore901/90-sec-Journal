import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'app.dart';
import 'services/app_lock_service.dart';
import 'services/entry_service.dart';
import 'services/export_service.dart';
import 'services/notification_service.dart';
import 'services/prompt_service.dart';
import 'services/settings_service.dart';
import 'storage/hive_storage.dart';
import 'storage/secure_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  final keyStorage = SecureKeyStorage(storage);
  final encryptionKey =
      await keyStorage.readKey() ?? await keyStorage.createAndStoreKey();

  final hiveStorage = HiveStorage();
  bool initFailed = false;
  try {
    await hiveStorage.init(encryptionKey);
  } catch (_) {
    initFailed = true;
  }

  final settingsService = SettingsService(hiveStorage);
  final promptService = PromptService(settingsService);
  final entryService = EntryService(hiveStorage);
  final notificationService = NotificationService();
  final exportService = ExportService();
  final appLockService = AppLockService(settingsService);

  if (!initFailed) {
    await promptService.loadPrompts();
    await notificationService.init();
    if (settingsService.isReminderEnabled()) {
      final time = settingsService.reminderTime();
      if (time != null) {
        await notificationService.scheduleDailyReminder(time);
      }
    }
    if (settingsService.isAppLockEnabled()) {
      await appLockService.setSecureScreen(true);
    }
  }

  runApp(
    initFailed
        ? const _InitErrorApp()
        : JournalApp(
            services: AppServices(
              promptService: promptService,
              entryService: entryService,
              settingsService: settingsService,
              notificationService: notificationService,
              exportService: exportService,
              appLockService: appLockService,
            ),
          ),
  );
}

class _InitErrorApp extends StatelessWidget {
  const _InitErrorApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Your encrypted journal could not be opened. The encryption key is missing or corrupted, so existing entries cannot be decrypted.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
