// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final int typeId = 4;

  @override
  AppSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettings(
      currentUserId: fields[0] as String?,
      notificationsEnabled: fields[1] as bool,
      autoSaveEnabled: fields[2] as bool,
      hapticFeedbackEnabled: fields[3] as bool,
      theme: fields[4] as String,
      biometricEnabled: fields[5] as bool,
      soundEnabled: fields[6] as bool,
      scanSensitivity: fields[7] as double,
      autoArchiveEnabled: fields[8] as bool,
      autoArchiveDays: fields[9] as int,
      additionalSettings: (fields[10] as Map?)?.cast<String, dynamic>(),
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.currentUserId)
      ..writeByte(1)
      ..write(obj.notificationsEnabled)
      ..writeByte(2)
      ..write(obj.autoSaveEnabled)
      ..writeByte(3)
      ..write(obj.hapticFeedbackEnabled)
      ..writeByte(4)
      ..write(obj.theme)
      ..writeByte(5)
      ..write(obj.biometricEnabled)
      ..writeByte(6)
      ..write(obj.soundEnabled)
      ..writeByte(7)
      ..write(obj.scanSensitivity)
      ..writeByte(8)
      ..write(obj.autoArchiveEnabled)
      ..writeByte(9)
      ..write(obj.autoArchiveDays)
      ..writeByte(10)
      ..write(obj.additionalSettings);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
