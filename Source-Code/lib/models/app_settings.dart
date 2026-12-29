import 'package:material_ui/material_ui.dart';

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.currencySymbol = r'$',
    this.hasCompletedOnboarding = false,
    this.profileName = 'TREVIA Planter',
    this.profileChapter = 'Local Chapter',
    this.profileRole = 'Eco Volunteer',
    this.profileBio =
        'Helping grow greener neighborhoods one sapling at a time.',
  });

  final ThemeMode themeMode;
  final String currencySymbol;
  final bool hasCompletedOnboarding;
  final String profileName;
  final String profileChapter;
  final String profileRole;
  final String profileBio;

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? currencySymbol,
    bool? hasCompletedOnboarding,
    String? profileName,
    String? profileChapter,
    String? profileRole,
    String? profileBio,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      profileName: profileName ?? this.profileName,
      profileChapter: profileChapter ?? this.profileChapter,
      profileRole: profileRole ?? this.profileRole,
      profileBio: profileBio ?? this.profileBio,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'currencySymbol': currencySymbol,
        'hasCompletedOnboarding': hasCompletedOnboarding,
        'profileName': profileName,
        'profileChapter': profileChapter,
        'profileRole': profileRole,
        'profileBio': profileBio,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String?;
    final mode = ThemeMode.values.firstWhere(
      (value) => value.name == modeName,
      orElse: () => ThemeMode.system,
    );

    return AppSettings(
      themeMode: mode,
      currencySymbol: json['currencySymbol'] as String? ?? r'$',
      hasCompletedOnboarding: json['hasCompletedOnboarding'] as bool? ?? false,
      profileName: json['profileName'] as String? ?? 'TREVIA Planter',
      profileChapter: json['profileChapter'] as String? ?? 'Local Chapter',
      profileRole: json['profileRole'] as String? ?? 'Eco Volunteer',
      profileBio: json['profileBio'] as String? ??
          'Helping grow greener neighborhoods one sapling at a time.',
    );
  }
}
