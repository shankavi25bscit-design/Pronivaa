import 'package:flutter/material.dart';

/// User-configurable appearance and accessibility preferences.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.largeTextEnabled = false,
    this.highContrastEnabled = false,
    this.hasCompletedTutorial = false,
  });

  final ThemeMode themeMode;
  final bool largeTextEnabled;
  final bool highContrastEnabled;
  final bool hasCompletedTutorial;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? largeTextEnabled,
    bool? highContrastEnabled,
    bool? hasCompletedTutorial,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      largeTextEnabled: largeTextEnabled ?? this.largeTextEnabled,
      highContrastEnabled: highContrastEnabled ?? this.highContrastEnabled,
      hasCompletedTutorial: hasCompletedTutorial ?? this.hasCompletedTutorial,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'largeTextEnabled': largeTextEnabled,
      'highContrastEnabled': highContrastEnabled,
      'hasCompletedTutorial': hasCompletedTutorial,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawTheme = json['themeMode'] as String?;
    final themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == rawTheme,
      orElse: () => ThemeMode.system,
    );
    return AppSettings(
      themeMode: themeMode,
      largeTextEnabled: json['largeTextEnabled'] as bool? ?? false,
      highContrastEnabled: json['highContrastEnabled'] as bool? ?? false,
      hasCompletedTutorial: json['hasCompletedTutorial'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.themeMode == themeMode &&
        other.largeTextEnabled == largeTextEnabled &&
        other.highContrastEnabled == highContrastEnabled &&
        other.hasCompletedTutorial == hasCompletedTutorial;
  }

  @override
  int get hashCode => Object.hash(
        themeMode,
        largeTextEnabled,
        highContrastEnabled,
        hasCompletedTutorial,
      );
}
