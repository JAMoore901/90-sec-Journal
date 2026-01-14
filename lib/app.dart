import 'package:flutter/material.dart';

import 'screens/history_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/today_screen.dart';
import 'services/app_lock_service.dart';
import 'services/entry_service.dart';
import 'services/export_service.dart';
import 'services/notification_service.dart';
import 'services/prompt_service.dart';
import 'services/settings_service.dart';

class AppServices {
  AppServices({
    required this.promptService,
    required this.entryService,
    required this.settingsService,
    required this.notificationService,
    required this.exportService,
    required this.appLockService,
  });

  final PromptService promptService;
  final EntryService entryService;
  final SettingsService settingsService;
  final NotificationService notificationService;
  final ExportService exportService;
  final AppLockService appLockService;
}

class JournalApp extends StatefulWidget {
  const JournalApp({super.key, required this.services});

  final AppServices services;

  @override
  State<JournalApp> createState() => _JournalAppState();
}

class _JournalAppState extends State<JournalApp> with WidgetsBindingObserver {
  int _currentIndex = 0;
  bool _obscureOverlay = false;

  AppLockService get _lock => widget.services.appLockService;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (_lock.enabled) {
        setState(() {
          _obscureOverlay = true;
        });
        _lock.lock();
      }
    }
    if (state == AppLifecycleState.resumed) {
      setState(() {
        _obscureOverlay = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF3E6B65));
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        scaffoldBackgroundColor: scheme.surface,
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 16),
        ),
      ),
      home: Stack(
        children: [
          Scaffold(
            body: IndexedStack(
              index: _currentIndex,
              children: [
                TodayScreen(services: widget.services),
                HistoryScreen(services: widget.services),
                SettingsScreen(services: widget.services),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.today),
                  label: 'Today',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history),
                  label: 'History',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings),
                  label: 'Settings',
                ),
              ],
            ),
          ),
          AnimatedBuilder(
            animation: _lock,
            builder: (context, _) {
              if (!_lock.locked) {
                return const SizedBox.shrink();
              }
              return _UnlockOverlay(lockService: _lock);
            },
          ),
          if (_obscureOverlay)
            const ColoredBox(
              color: Colors.black87,
              child: SizedBox.expand(),
            ),
        ],
      ),
    );
  }
}

class _UnlockOverlay extends StatefulWidget {
  const _UnlockOverlay({required this.lockService});

  final AppLockService lockService;

  @override
  State<_UnlockOverlay> createState() => _UnlockOverlayState();
}

class _UnlockOverlayState extends State<_UnlockOverlay> {
  final _pinController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _attemptUnlock() async {
    setState(() {
      _error = null;
    });
    final canBio = await widget.lockService.canCheckBiometrics();
    final supported = await widget.lockService.isDeviceSupported();
    if (canBio && supported) {
      final success = await widget.lockService.authenticate();
      if (success) {
        widget.lockService.unlock();
        return;
      }
    }

    final pin = widget.lockService.pin();
    if (pin == null) {
      setState(() {
        _error = 'Biometric unlock required. Please try again.';
      });
      return;
    }
    if (_pinController.text == pin) {
      widget.lockService.unlock();
      return;
    }
    setState(() {
      _error = 'Incorrect PIN. Try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black87,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'App Locked',
                style: TextStyle(color: Colors.white, fontSize: 22),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _pinController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  counterStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: Colors.white12,
                  hintText: 'Enter PIN',
                  hintStyle: const TextStyle(color: Colors.white70),
                  errorText: _error,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _attemptUnlock,
                child: const Text('Unlock'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
