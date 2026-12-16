import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

enum VibrationLevel { off, low, medium, high }

extension VibrationLevelX on VibrationLevel {
  String get label {
    switch (this) {
      case VibrationLevel.off:
        return 'Off';
      case VibrationLevel.low:
        return 'Low';
      case VibrationLevel.medium:
        return 'Medium';
      case VibrationLevel.high:
        return 'High';
    }
  }

  VibrationLevel get next {
    switch (this) {
      case VibrationLevel.off:
        return VibrationLevel.low;
      case VibrationLevel.low:
        return VibrationLevel.medium;
      case VibrationLevel.medium:
        return VibrationLevel.high;
      case VibrationLevel.high:
        return VibrationLevel.off;
    }
  }

  static VibrationLevel fromName(String? name) {
    for (final level in VibrationLevel.values) {
      if (level.name == name) return level;
    }
    return VibrationLevel.off;
  }
}

class AppSettings extends ChangeNotifier {
  AppSettings(this._prefs) {
    _load();
  }

  static const _kPalette = 'palette';
  static const _kThemePresetId = 'theme_preset_id';
  static const _kWallpaperOpacity = 'wallpaper_opacity';
  static const _kWallpaperPath = 'wallpaper_path';
  static const _kClickSounds = 'click_sounds';
  static const _kVibrationLevel = 'vibration_level';

  final SharedPreferences _prefs;

  AppPalette _palette = AppPalette.retro;
  String _themePresetId = 'retro';
  double _wallpaperOpacity = 0.18;
  String? _wallpaperPath;
  bool _clickSounds = false;
  VibrationLevel _vibrationLevel = VibrationLevel.off;

  AppPalette get palette => _palette;
  String get themePresetId => _themePresetId;
  ThemePreset get themePreset => themePresetById(_themePresetId);
  double get wallpaperOpacity => _wallpaperOpacity;
  String? get wallpaperPath => _wallpaperPath;
  bool get clickSounds => _clickSounds;
  VibrationLevel get vibrationLevel => _vibrationLevel;

  ThemeData get theme => buildAppTheme(_palette);

  void _load() {
    final presetId = _prefs.getString(_kThemePresetId);
    if (presetId != null) {
      final preset = themePresetById(presetId);
      _themePresetId = preset.id;
      _palette = preset.palette;
    } else {
      final paletteRaw = _prefs.getString(_kPalette);
      if (paletteRaw != null) {
        try {
          final decoded = jsonDecode(paletteRaw) as Map<String, dynamic>;
          _palette = AppPalette.fromJson(decoded);
          _themePresetId = 'custom';
        } catch (_) {
          _palette = AppPalette.retro;
          _themePresetId = 'retro';
        }
      }
    }
    _wallpaperOpacity = _prefs.getDouble(_kWallpaperOpacity) ?? 0.18;
    _wallpaperPath = _prefs.getString(_kWallpaperPath);
    _clickSounds = _prefs.getBool(_kClickSounds) ?? false;
    _vibrationLevel = VibrationLevelX.fromName(
      _prefs.getString(_kVibrationLevel),
    );
    notifyListeners();
  }

  Future<void> setPalette(
    AppPalette palette, {
    String presetId = 'custom',
  }) async {
    _palette = palette;
    _themePresetId = presetId;
    notifyListeners();
    await _prefs.setString(_kPalette, jsonEncode(palette.toJson()));
    await _prefs.setString(_kThemePresetId, presetId);
  }

  Future<void> setThemePreset(String presetId) async {
    final preset = themePresetById(presetId);
    await setPalette(preset.palette, presetId: preset.id);
  }

  Future<void> resetPalette() => setThemePreset('retro');

  Future<void> setWallpaperOpacity(double value) async {
    _wallpaperOpacity = value.clamp(0.0, 1.0);
    notifyListeners();
    await _prefs.setDouble(_kWallpaperOpacity, _wallpaperOpacity);
  }

  Future<void> setWallpaperPath(String? path) async {
    _wallpaperPath = path;
    notifyListeners();
    if (path == null) {
      await _prefs.remove(_kWallpaperPath);
    } else {
      await _prefs.setString(_kWallpaperPath, path);
    }
  }

  Future<void> setClickSounds(bool value) async {
    _clickSounds = value;
    notifyListeners();
    await _prefs.setBool(_kClickSounds, value);
  }

  Future<void> setVibrationLevel(VibrationLevel value) async {
    _vibrationLevel = value;
    notifyListeners();
    await _prefs.setString(_kVibrationLevel, value.name);
  }

  Future<void> cycleVibrationLevel() async {
    await setVibrationLevel(_vibrationLevel.next);
  }

  /// Triggers haptic feedback based on the current vibration setting.
  void triggerFeedback() {
    switch (_vibrationLevel) {
      case VibrationLevel.off:
        return;
      case VibrationLevel.low:
        HapticFeedback.selectionClick();
        break;
      case VibrationLevel.medium:
        HapticFeedback.mediumImpact();
        break;
      case VibrationLevel.high:
        HapticFeedback.heavyImpact();
        break;
    }
  }
}

class AppSettingsScope extends InheritedNotifier<AppSettings> {
  const AppSettingsScope({
    super.key,
    required AppSettings notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppSettings of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppSettingsScope>();
    assert(scope != null, 'AppSettingsScope not found in context');
    return scope!.notifier!;
  }

  static AppSettings maybeOf(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppSettingsScope>();
    return scope?.notifier ?? (throw StateError('AppSettingsScope missing'));
  }
}
