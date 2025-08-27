// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TicketAdapter extends TypeAdapter<Ticket> {
  @override
  final int typeId = 1;

  @override
  Ticket read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Ticket(
      id: fields[0] as String,
      userId: fields[1] as String,
      title: fields[2] as String,
      qrData: fields[3] as String,
      type: fields[4] as TicketType,
      createdAt: fields[5] as DateTime,
      scannedAt: fields[6] as DateTime?,
      isCreatedByUser: fields[7] as bool,
      metadata: (fields[8] as Map?)?.cast<String, dynamic>(),
      description: fields[9] as String?,
      status: fields[10] as TicketStatus,
      location: fields[11] as String?,
      scanCount: fields[12] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Ticket obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.qrData)
      ..writeByte(4)
      ..write(obj.type)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.scannedAt)
      ..writeByte(7)
      ..write(obj.isCreatedByUser)
      ..writeByte(8)
      ..write(obj.metadata)
      ..writeByte(9)
      ..write(obj.description)
      ..writeByte(10)
      ..write(obj.status)
      ..writeByte(11)
      ..write(obj.location)
      ..writeByte(12)
      ..write(obj.scanCount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TicketAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TicketTypeAdapter extends TypeAdapter<TicketType> {
  @override
  final int typeId = 2;

  @override
  TicketType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TicketType.wifi;
      case 1:
        return TicketType.contact;
      case 2:
        return TicketType.event;
      case 3:
        return TicketType.url;
      case 4:
        return TicketType.email;
      case 5:
        return TicketType.phone;
      case 6:
        return TicketType.sms;
      case 7:
        return TicketType.location;
      case 8:
        return TicketType.access;
      case 9:
        return TicketType.text;
      default:
        return TicketType.wifi;
    }
  }

  @override
  void write(BinaryWriter writer, TicketType obj) {
    switch (obj) {
      case TicketType.wifi:
        writer.writeByte(0);
        break;
      case TicketType.contact:
        writer.writeByte(1);
        break;
      case TicketType.event:
        writer.writeByte(2);
        break;
      case TicketType.url:
        writer.writeByte(3);
        break;
      case TicketType.email:
        writer.writeByte(4);
        break;
      case TicketType.phone:
        writer.writeByte(5);
        break;
      case TicketType.sms:
        writer.writeByte(6);
        break;
      case TicketType.location:
        writer.writeByte(7);
        break;
      case TicketType.access:
        writer.writeByte(8);
        break;
      case TicketType.text:
        writer.writeByte(9);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TicketTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TicketStatusAdapter extends TypeAdapter<TicketStatus> {
  @override
  final int typeId = 3;

  @override
  TicketStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TicketStatus.active;
      case 1:
        return TicketStatus.used;
      case 2:
        return TicketStatus.expired;
      case 3:
        return TicketStatus.archived;
      default:
        return TicketStatus.active;
    }
  }

  @override
  void write(BinaryWriter writer, TicketStatus obj) {
    switch (obj) {
      case TicketStatus.active:
        writer.writeByte(0);
        break;
      case TicketStatus.used:
        writer.writeByte(1);
        break;
      case TicketStatus.expired:
        writer.writeByte(2);
        break;
      case TicketStatus.archived:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TicketStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
