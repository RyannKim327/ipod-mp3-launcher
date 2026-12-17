import 'package:flutter/material.dart';

class AppPalette {
  const AppPalette({
    required this.screenBackground,
    required this.screenText,
    required this.screenHighlight,
    required this.screenHighlightText,
    required this.wheelOuter,
    required this.wheelInner,
    required this.wheelIcon,
    required this.deviceBody,
    required this.accent,
  });

  final Color screenBackground;
  final Color screenText;
  final Color screenHighlight;
  final Color screenHighlightText;
  final Color wheelOuter;
  final Color wheelInner;
  final Color wheelIcon;
  final Color deviceBody;
  final Color accent;

  static const AppPalette retro = AppPalette(
    screenBackground: Color(0xFFB7C9A8), // classic LCD green
    screenText: Color(0xFF1F2A1C),
    screenHighlight: Color(0xFF2E3B2A),
    screenHighlightText: Color(0xFFDCE8D2),
    wheelOuter: Color(0xFFE6E6E2),
    wheelInner: Color(0xFFF7F7F5),
    wheelIcon: Color(0xFF6B6B6B),
    deviceBody: Color(0xFFDADAD6),
    accent: Color(0xFF6A8F5A),
  );

  static const AppPalette retroBlack = AppPalette(
    screenBackground: Color(0xFFB7C9A8), // classic LCD green
    screenText: Color(0xFF1F2A1C),
    screenHighlight: Color(0xFF2E3B2A),
    screenHighlightText: Color(0xFFDCE8D2),
    wheelOuter: Color(0xFF121212),
    wheelInner: Color(0xFF0A0A0A),
    wheelIcon: Color(0xFFE0E0E0),
    deviceBody: Color(0xFF0A0A0A),
    accent: Color(0xFF6A8F5A),
  );

  static const AppPalette silver = AppPalette(
    screenBackground: Color(0xFFD8DCD8),
    screenText: Color(0xFF1E1E1E),
    screenHighlight: Color(0xFF2F5FA8),
    screenHighlightText: Color(0xFFF5F7FA),
    wheelOuter: Color(0xFFE8E8E6),
    wheelInner: Color(0xFFF8F8F6),
    wheelIcon: Color(0xFF6A6A6A),
    deviceBody: Color(0xFFD2D2CE),
    accent: Color(0xFF4A78B8),
  );

  static const AppPalette black = AppPalette(
    screenBackground: Color(0xFF9AA7A0),
    screenText: Color(0xFF141816),
    screenHighlight: Color(0xFF1E2A24),
    screenHighlightText: Color(0xFFDCE6E0),
    wheelOuter: Color(0xFF141414),
    wheelInner: Color(0xFF1E1E1E),
    wheelIcon: Color(0xFFE0E0E0),
    deviceBody: Color(0xFF050505),
    accent: Color(0xFF6E8F7A),
  );

  static const AppPalette u2 = AppPalette(
    screenBackground: Color(0xFFB8C4C8),
    screenText: Color(0xFF1A2024),
    screenHighlight: Color(0xFFB03030),
    screenHighlightText: Color(0xFFF6F2F2),
    wheelOuter: Color(0xFF2B2B2B),
    wheelInner: Color(0xFFD93A3A),
    wheelIcon: Color(0xFFF0F0F0),
    deviceBody: Color(0xFF1F1F1F),
    accent: Color(0xFFD04A4A),
  );

  static const AppPalette pink = AppPalette(
    screenBackground: Color(0xFFE8D4D8),
    screenText: Color(0xFF3A2230),
    screenHighlight: Color(0xFFB85C7A),
    screenHighlightText: Color(0xFFFDF4F7),
    wheelOuter: Color(0xFFF0E6E8),
    wheelInner: Color(0xFFF9F4F5),
    wheelIcon: Color(0xFF8A5A6A),
    deviceBody: Color(0xFFE8DCE0),
    accent: Color(0xFFD07A96),
  );

  static const AppPalette blue = AppPalette(
    screenBackground: Color(0xFFBFD0DE),
    screenText: Color(0xFF162430),
    screenHighlight: Color(0xFF2E5F8A),
    screenHighlightText: Color(0xFFEAF2F8),
    wheelOuter: Color(0xFFDCE6EE),
    wheelInner: Color(0xFFF2F6FA),
    wheelIcon: Color(0xFF4E667A),
    deviceBody: Color(0xFFCCD8E2),
    accent: Color(0xFF4A84B8),
  );

  AppPalette copyWith({
    Color? screenBackground,
    Color? screenText,
    Color? screenHighlight,
    Color? screenHighlightText,
    Color? wheelOuter,
    Color? wheelInner,
    Color? wheelIcon,
    Color? deviceBody,
    Color? accent,
  }) {
    return AppPalette(
      screenBackground: screenBackground ?? this.screenBackground,
      screenText: screenText ?? this.screenText,
      screenHighlight: screenHighlight ?? this.screenHighlight,
      screenHighlightText: screenHighlightText ?? this.screenHighlightText,
      wheelOuter: wheelOuter ?? this.wheelOuter,
      wheelInner: wheelInner ?? this.wheelInner,
      wheelIcon: wheelIcon ?? this.wheelIcon,
      deviceBody: deviceBody ?? this.deviceBody,
      accent: accent ?? this.accent,
    );
  }

  Map<String, int> toJson() => {
    'screenBackground': screenBackground.toARGB32(),
    'screenText': screenText.toARGB32(),
    'screenHighlight': screenHighlight.toARGB32(),
    'screenHighlightText': screenHighlightText.toARGB32(),
    'wheelOuter': wheelOuter.toARGB32(),
    'wheelInner': wheelInner.toARGB32(),
    'wheelIcon': wheelIcon.toARGB32(),
    'deviceBody': deviceBody.toARGB32(),
    'accent': accent.toARGB32(),
  };

  static AppPalette fromJson(Map<String, dynamic> json) {
    Color c(String key, Color fallback) {
      final v = json[key];
      return v is int ? Color(v) : fallback;
    }

    const d = AppPalette.retro;
    return AppPalette(
      screenBackground: c('screenBackground', d.screenBackground),
      screenText: c('screenText', d.screenText),
      screenHighlight: c('screenHighlight', d.screenHighlight),
      screenHighlightText: c('screenHighlightText', d.screenHighlightText),
      wheelOuter: c('wheelOuter', d.wheelOuter),
      wheelInner: c('wheelInner', d.wheelInner),
      wheelIcon: c('wheelIcon', d.wheelIcon),
      deviceBody: c('deviceBody', d.deviceBody),
      accent: c('accent', d.accent),
    );
  }
}

class ThemePreset {
  const ThemePreset({
    required this.id,
    required this.label,
    required this.palette,
  });

  final String id;
  final String label;
  final AppPalette palette;
}

const List<ThemePreset> kThemePresets = [
  ThemePreset(id: 'retro', label: 'Retro Green', palette: AppPalette.retro),
  ThemePreset(
    id: 'retro_black',
    label: 'Retro Green (Black)',
    palette: AppPalette.retroBlack,
  ),
  ThemePreset(id: 'silver', label: 'Silver', palette: AppPalette.silver),
  ThemePreset(id: 'black', label: 'Black', palette: AppPalette.black),
  ThemePreset(id: 'u2', label: 'U2 Edition', palette: AppPalette.u2),
  ThemePreset(id: 'pink', label: 'Pink', palette: AppPalette.pink),
  ThemePreset(id: 'blue', label: 'Blue', palette: AppPalette.blue),
];

ThemePreset themePresetById(String? id) {
  for (final preset in kThemePresets) {
    if (preset.id == id) return preset;
  }
  return kThemePresets.first;
}

Color readableTextFor(Color background) {
  // Use luminance to auto-pick black or white for readability.
  return background.computeLuminance() > 0.45
      ? const Color(0xFF111111)
      : const Color(0xFFF2F2F2);
}

ThemeData buildAppTheme(AppPalette palette) {
  final onBg = readableTextFor(palette.screenBackground);
  final base = ThemeData(
    useMaterial3: true,
    brightness: palette.screenBackground.computeLuminance() > 0.45
        ? Brightness.light
        : Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: palette.screenBackground.computeLuminance() > 0.45
          ? Brightness.light
          : Brightness.dark,
      surface: palette.screenBackground,
      onSurface: onBg,
      primary: palette.accent,
    ),
    scaffoldBackgroundColor: palette.deviceBody,
    fontFamily: 'monospace',
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: onBg,
      displayColor: onBg,
      fontFamily: 'monospace',
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: palette.screenBackground,
      foregroundColor: onBg,
      elevation: 0,
      centerTitle: true,
    ),
  );
}
