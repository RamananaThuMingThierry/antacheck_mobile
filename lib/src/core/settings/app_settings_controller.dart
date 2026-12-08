import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppSettingsController extends ChangeNotifier {
  AppSettingsController({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _themeModeKey = 'app_theme_mode';
  static const _soundEnabledKey = 'app_sound_enabled';
  static const _soundVolumeKey = 'app_sound_volume';
  static const _languageCodeKey = 'app_language_code';

  final FlutterSecureStorage _storage;

  ThemeMode _themeMode = ThemeMode.light;
  bool _soundEnabled = true;
  double _soundVolume = 0.80;
  Locale _locale = const Locale('fr', 'FR');
  bool _loaded = false;

  ThemeMode get themeMode => _themeMode;
  bool get soundEnabled => _soundEnabled;
  double get soundVolume => _soundVolume;
  Locale get locale => _locale;
  bool get loaded => _loaded;

  Future<void> load() async {
    final values = await Future.wait([
      _storage.read(key: _themeModeKey),
      _storage.read(key: _soundEnabledKey),
      _storage.read(key: _soundVolumeKey),
      _storage.read(key: _languageCodeKey),
    ]);

    _themeMode = _themeModeFromStorage(values[0]);
    _soundEnabled = values[1] != 'false';
    _soundVolume = _volumeFromStorage(values[2]);
    _locale = _localeFromStorage(values[3]);
    _loaded = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) {
      return;
    }

    _themeMode = mode;
    notifyListeners();
    await _storage.write(key: _themeModeKey, value: mode.name);
  }

  Future<void> setSoundEnabled(bool enabled) async {
    if (_soundEnabled == enabled) {
      return;
    }

    _soundEnabled = enabled;
    notifyListeners();
    await _storage.write(
      key: _soundEnabledKey,
      value: enabled ? 'true' : 'false',
    );
  }

  Future<void> setSoundVolume(double volume) async {
    final normalized = volume.clamp(0.0, 1.0).toDouble();

    if ((_soundVolume - normalized).abs() < 0.01) {
      return;
    }

    _soundVolume = normalized;
    notifyListeners();
    await _storage.write(
      key: _soundVolumeKey,
      value: normalized.toStringAsFixed(2),
    );
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale.languageCode == locale.languageCode) {
      return;
    }

    _locale = locale;
    notifyListeners();
    await _storage.write(key: _languageCodeKey, value: locale.languageCode);
  }

  static ThemeMode _themeModeFromStorage(String? value) {
    return switch (value) {
      'dark' => ThemeMode.dark,
      _ => ThemeMode.light,
    };
  }

  static double _volumeFromStorage(String? value) {
    final parsed = double.tryParse(value ?? '');

    if (parsed == null) {
      return 0.80;
    }

    return parsed.clamp(0.0, 1.0).toDouble();
  }

  static Locale _localeFromStorage(String? value) {
    return switch (value) {
      'en' => const Locale('en', 'US'),
      'mg' => const Locale('mg', 'MG'),
      _ => const Locale('fr', 'FR'),
    };
  }
}
