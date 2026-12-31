import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide settings: language, notifications, biometric lock and theme.
/// All values are saved locally and survive app restarts.
class AppSettings extends ChangeNotifier {
  static const _prefLocale = 'settings_locale';
  static const _prefNotifications = 'settings_notifications';
  static const _prefBiometric = 'settings_biometric';
  static const _prefThemeMode = 'settings_theme_mode';

  Locale _locale = const Locale('en');
  bool _notifications = true;
  // Phone lock is on by default. The user can turn it off in settings.
  bool _biometric = true;
  bool _biometricSupported = false;
  ThemeMode _themeMode = ThemeMode.system;
  final LocalAuthentication _auth = LocalAuthentication();

  Locale get locale => _locale;
  bool get notifications => _notifications;
  bool get biometric => _biometric;
  bool get biometricSupported => _biometricSupported;
  ThemeMode get themeMode => _themeMode;

  /// True when the active language is Arabic (right to left).
  bool get isRtl => _locale.languageCode == 'ar';

  /// True when the effective theme is dark (system or explicit).
  bool get isDarkTheme {
    if (_themeMode == ThemeMode.light) return false;
    if (_themeMode == ThemeMode.dark) return true;
    // System: fall back to dark when brightness cannot be read.
    return _systemBrightness == Brightness.dark;
  }

  Brightness _systemBrightness = Brightness.dark;

  /// Loads saved settings and checks whether biometrics work on this device.
  /// Biometric support is resolved in the background so a slow or missing
  /// platform channel can never block app startup.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lang = prefs.getString(_prefLocale) ?? 'en';
      _locale = Locale(lang == 'ar' ? 'ar' : 'en');
      _notifications = prefs.getBool(_prefNotifications) ?? true;
      _biometric = prefs.getBool(_prefBiometric) ?? true;
      final themeIndex = prefs.getInt(_prefThemeMode) ?? 0;
      _themeMode = ThemeMode.values.firstWhere(
        (t) => t.index == themeIndex,
        orElse: () => ThemeMode.system,
      );
    } catch (_) {
      // Keep defaults when storage is not ready.
    }
    _systemBrightness = _detectSystemBrightness();
    notifyListeners();
  }

  /// Resolves whether this device supports biometric authentication.
  /// Called once at startup by [main] so tests and platforms without the
  /// plugin are never blocked.
  Future<void> refreshBiometricSupport() async {
    final supported = await _checkBiometricSupport();
    if (supported == _biometricSupported) return;
    _biometricSupported = supported;
    if (!supported) _biometric = false;
    notifyListeners();
  }

  Future<bool> _checkBiometricSupport() async {
    if (kIsWeb) return false;
    try {
      // True when the device has a screen lock (PIN, pattern, password)
      // or an enrolled fingerprint / face. This lets the phone lock work.
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Brightness _detectSystemBrightness() {
    try {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness;
    } catch (_) {
      return Brightness.dark;
    }
  }

  /// Updates the cached system brightness and notifies listeners.
  void updateSystemBrightness(Brightness brightness) {
    if (_systemBrightness == brightness) return;
    _systemBrightness = brightness;
    notifyListeners();
  }

  /// Shows the phone lock prompt (fingerprint, face, PIN or password).
  /// Returns true on success.
  Future<bool> authenticate(String reason) async {
    if (!_biometricSupported) return false;
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefLocale, locale.languageCode);
    } catch (_) {}
  }

  Future<void> setNotifications(bool value) async {
    if (_notifications == value) return;
    _notifications = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefNotifications, value);
    } catch (_) {}
  }

  /// Changes the biometric lock only after a real authentication succeeds:
  /// turning it on and turning it off both ask for the phone lock.
  /// Returns false when biometrics are not available or auth failed.
  Future<bool> setBiometric(bool value, String reason) async {
    if (_biometric == value) return true;
    if (value) {
      if (!_biometricSupported) return false;
      final ok = await authenticate(reason);
      if (!ok) return false;
    } else if (_biometricSupported) {
      final ok = await authenticate(reason);
      if (!ok) return false;
    }
    _biometric = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefBiometric, value);
    } catch (_) {}
    return true;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefThemeMode, mode.index);
    } catch (_) {}
  }
}

/// Provides [AppSettings] to the widget tree and rebuilds dependents on change.
class AppSettingsScope extends InheritedNotifier<AppSettings> {
  const AppSettingsScope({
    super.key,
    required AppSettings settings,
    required super.child,
  }) : super(notifier: settings);

  static AppSettings of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppSettingsScope>();
    assert(scope != null, 'AppSettingsScope not found in the widget tree');
    return scope!.notifier!;
  }
}
