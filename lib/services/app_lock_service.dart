import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';

import 'settings_service.dart';

class AppLockService with ChangeNotifier {
  AppLockService(this._settingsService);

  final SettingsService _settingsService;
  final LocalAuthentication _auth = LocalAuthentication();

  bool _locked = false;

  bool get locked => _locked;

  bool get enabled => _settingsService.isAppLockEnabled();

  Future<bool> canCheckBiometrics() async {
    return _auth.canCheckBiometrics;
  }

  Future<bool> isDeviceSupported() async {
    return _auth.isDeviceSupported();
  }

  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Unlock your journal',
        options: const AuthenticationOptions(biometricOnly: true),
      );
    } catch (_) {
      return false;
    }
  }

  void lock() {
    if (!enabled) {
      return;
    }
    _locked = true;
    notifyListeners();
  }

  void unlock() {
    _locked = false;
    notifyListeners();
  }

  String? pin() => _settingsService.appLockPin();

  void setPin(String pin) {
    _settingsService.setAppLockPin(pin);
  }

  Future<void> setSecureScreen(bool enabled) async {
    if (enabled) {
      await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
      return;
    }
    await FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
  }
}
