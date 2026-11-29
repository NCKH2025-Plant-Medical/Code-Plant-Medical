import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeNotifier extends ChangeNotifier {
  static const _prefKey = 'theme_mode';
  static const _langKey = 'app_language';
  static const _fontScaleKey = 'app_font_scale';
  static const _autoFlashKey = 'camera_auto_flash';
  static const _saveGalleryKey = 'camera_save_gallery';

  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;

  String _languageCode = 'vi';
  String get languageCode => _languageCode;
  Locale get locale => Locale(_languageCode);

  double _fontScale = 1.0;
  double get fontScale => _fontScale;

  bool _autoFlash = true;
  bool get autoFlash => _autoFlash;

  bool _saveToGallery = true;
  bool get saveToGallery => _saveToGallery;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_prefKey);
    if (stored != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.name == stored,
        orElse: () => ThemeMode.light,
      );
    }

    _languageCode = prefs.getString(_langKey) ?? 'vi';
    _fontScale = prefs.getDouble(_fontScaleKey) ?? 1.0;
    _autoFlash = prefs.getBool(_autoFlashKey) ?? true;
    _saveToGallery = prefs.getBool(_saveGalleryKey) ?? true;

    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, mode.name);
  }

  Future<void> applySettings({
    required ThemeMode themeMode,
    required String languageCode,
    required double fontScale,
    required bool autoFlash,
    required bool saveToGallery,
  }) async {
    _themeMode = themeMode;
    _languageCode = languageCode;
    _fontScale = fontScale;
    _autoFlash = autoFlash;
    _saveToGallery = saveToGallery;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, themeMode.name);
    await prefs.setString(_langKey, languageCode);
    await prefs.setDouble(_fontScaleKey, fontScale);
    await prefs.setBool(_autoFlashKey, autoFlash);
    await prefs.setBool(_saveGalleryKey, saveToGallery);
  }

  Future<void> resetToDefaults() async {
    await applySettings(
      themeMode: ThemeMode.light,
      languageCode: 'vi',
      fontScale: 1.0,
      autoFlash: true,
      saveToGallery: true,
    );
  }
}
