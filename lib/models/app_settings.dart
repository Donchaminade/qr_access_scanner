import 'package:hive/hive.dart';

part 'app_settings.g.dart';

@HiveType(typeId: 4)
class AppSettings extends HiveObject {
  @HiveField(0)
  String? currentUserId;

  @HiveField(1)
  bool notificationsEnabled;

  @HiveField(2)
  bool autoSaveEnabled;

  @HiveField(3)
  bool hapticFeedbackEnabled;

  @HiveField(4)
  String theme;

  @HiveField(5)
  bool biometricEnabled;

  @HiveField(6)
  bool soundEnabled;

  @HiveField(7)
  double scanSensitivity;

  @HiveField(8)
  bool autoArchiveEnabled;

  @HiveField(9)
  int autoArchiveDays;

  @HiveField(10)
  Map<String, dynamic>? additionalSettings;

  AppSettings({
    this.currentUserId,
    this.notificationsEnabled = true,
    this.autoSaveEnabled = true,
    this.hapticFeedbackEnabled = true,
    this.theme = 'dark',
    this.biometricEnabled = false,
    this.soundEnabled = true,
    this.scanSensitivity = 0.8,
    this.autoArchiveEnabled = false,
    this.autoArchiveDays = 30,
    this.additionalSettings,
  });

  AppSettings copyWith({
    String? currentUserId,
    bool? notificationsEnabled,
    bool? autoSaveEnabled,
    bool? hapticFeedbackEnabled,
    String? theme,
    bool? biometricEnabled,
    bool? soundEnabled,
    double? scanSensitivity,
    bool? autoArchiveEnabled,
    int? autoArchiveDays,
    Map<String, dynamic>? additionalSettings,
  }) {
    return AppSettings(
      currentUserId: currentUserId ?? this.currentUserId,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      autoSaveEnabled: autoSaveEnabled ?? this.autoSaveEnabled,
      hapticFeedbackEnabled: hapticFeedbackEnabled ?? this.hapticFeedbackEnabled,
      theme: theme ?? this.theme,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      scanSensitivity: scanSensitivity ?? this.scanSensitivity,
      autoArchiveEnabled: autoArchiveEnabled ?? this.autoArchiveEnabled,
      autoArchiveDays: autoArchiveDays ?? this.autoArchiveDays,
      additionalSettings: additionalSettings ?? this.additionalSettings,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentUserId': currentUserId,
      'notificationsEnabled': notificationsEnabled,
      'autoSaveEnabled': autoSaveEnabled,
      'hapticFeedbackEnabled': hapticFeedbackEnabled,
      'theme': theme,
      'biometricEnabled': biometricEnabled,
      'soundEnabled': soundEnabled,
      'scanSensitivity': scanSensitivity,
      'autoArchiveEnabled': autoArchiveEnabled,
      'autoArchiveDays': autoArchiveDays,
      'additionalSettings': additionalSettings,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      currentUserId: json['currentUserId'],
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      autoSaveEnabled: json['autoSaveEnabled'] ?? true,
      hapticFeedbackEnabled: json['hapticFeedbackEnabled'] ?? true,
      theme: json['theme'] ?? 'dark',
      biometricEnabled: json['biometricEnabled'] ?? false,
      soundEnabled: json['soundEnabled'] ?? true,
      scanSensitivity: (json['scanSensitivity'] ?? 0.8).toDouble(),
      autoArchiveEnabled: json['autoArchiveEnabled'] ?? false,
      autoArchiveDays: json['autoArchiveDays'] ?? 30,
      additionalSettings: json['additionalSettings']?.cast<String, dynamic>(),
    );
  }
}
