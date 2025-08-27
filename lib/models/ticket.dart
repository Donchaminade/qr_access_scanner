import 'package:hive/hive.dart';

part 'ticket.g.dart';

@HiveType(typeId: 1)
class Ticket extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String title;

  @HiveField(3)
  String qrData;

  @HiveField(4)
  TicketType type;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime? scannedAt;

  @HiveField(7)
  bool isCreatedByUser;

  @HiveField(8)
  Map<String, dynamic>? metadata;

  @HiveField(9)
  String? description;

  @HiveField(10)
  TicketStatus status;

  @HiveField(11)
  String? location;

  @HiveField(12)
  int scanCount;

  Ticket({
    required this.id,
    required this.userId,
    required this.title,
    required this.qrData,
    required this.type,
    required this.createdAt,
    this.scannedAt,
    this.isCreatedByUser = false,
    this.metadata,
    this.description,
    this.status = TicketStatus.active,
    this.location,
    this.scanCount = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'qrData': qrData,
      'type': type.toString(),
      'createdAt': createdAt.toIso8601String(),
      'scannedAt': scannedAt?.toIso8601String(),
      'isCreatedByUser': isCreatedByUser,
      'metadata': metadata,
      'description': description,
      'status': status.toString(),
      'location': location,
      'scanCount': scanCount,
    };
  }

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      qrData: json['qrData'],
      type: TicketType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => TicketType.text,
      ),
      createdAt: DateTime.parse(json['createdAt']),
      scannedAt: json['scannedAt'] != null ? DateTime.parse(json['scannedAt']) : null,
      isCreatedByUser: json['isCreatedByUser'] ?? false,
      metadata: json['metadata']?.cast<String, dynamic>(),
      description: json['description'],
      status: TicketStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => TicketStatus.active,
      ),
      location: json['location'],
      scanCount: json['scanCount'] ?? 0,
    );
  }

  Ticket copyWith({
    String? title,
    String? description,
    TicketStatus? status,
    DateTime? scannedAt,
    Map<String, dynamic>? metadata,
    String? location,
    int? scanCount,
  }) {
    return Ticket(
      id: id,
      userId: userId,
      title: title ?? this.title,
      qrData: qrData,
      type: type,
      createdAt: createdAt,
      scannedAt: scannedAt ?? this.scannedAt,
      isCreatedByUser: isCreatedByUser,
      metadata: metadata ?? this.metadata,
      description: description ?? this.description,
      status: status ?? this.status,
      location: location ?? this.location,
      scanCount: scanCount ?? this.scanCount,
    );
  }

  String get typeDisplayName {
    switch (type) {
      case TicketType.wifi:
        return 'WiFi';
      case TicketType.contact:
        return 'Contact';
      case TicketType.event:
        return 'Event';
      case TicketType.url:
        return 'URL';
      case TicketType.email:
        return 'Email';
      case TicketType.phone:
        return 'Phone';
      case TicketType.sms:
        return 'SMS';
      case TicketType.location:
        return 'Location';
      case TicketType.access:
        return 'Access Code';
      case TicketType.text:
        return 'Text';
    }
  }

  String get statusDisplayName {
    switch (status) {
      case TicketStatus.active:
        return 'Active';
      case TicketStatus.used:
        return 'Used';
      case TicketStatus.expired:
        return 'Expired';
      case TicketStatus.archived:
        return 'Archived';
    }
  }
}

@HiveType(typeId: 2)
enum TicketType {
  @HiveField(0)
  wifi,
  @HiveField(1)
  contact,
  @HiveField(2)
  event,
  @HiveField(3)
  url,
  @HiveField(4)
  email,
  @HiveField(5)
  phone,
  @HiveField(6)
  sms,
  @HiveField(7)
  location,
  @HiveField(8)
  access,
  @HiveField(9)
  text,
}

@HiveType(typeId: 3)
enum TicketStatus {
  @HiveField(0)
  active,
  @HiveField(1)
  used,
  @HiveField(2)
  expired,
  @HiveField(3)
  archived,
}
