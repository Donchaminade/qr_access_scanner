import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 0)
class User extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String email;

  @HiveField(2)
  String username;

  @HiveField(3)
  String firstName;

  @HiveField(4)
  String lastName;

  @HiveField(5)
  String? profilePicturePath;

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  DateTime updatedAt;

  @HiveField(8)
  bool isActive;

  @HiveField(9)
  String? bio;

  @HiveField(10)
  String? phoneNumber;

  @HiveField(11)
  Map<String, dynamic>? settings;

  User({
    required this.id,
    required this.email,
    required this.username,
    required this.firstName,
    required this.lastName,
    this.profilePicturePath,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.bio,
    this.phoneNumber,
    this.settings,
  });

  String get fullName => '$firstName $lastName';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'firstName': firstName,
      'lastName': lastName,
      'profilePicturePath': profilePicturePath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isActive': isActive,
      'bio': bio,
      'phoneNumber': phoneNumber,
      'settings': settings,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      username: json['username'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      profilePicturePath: json['profilePicturePath'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      isActive: json['isActive'] ?? true,
      bio: json['bio'],
      phoneNumber: json['phoneNumber'],
      settings: json['settings']?.cast<String, dynamic>(),
    );
  }

  User copyWith({
    String? email,
    String? username,
    String? firstName,
    String? lastName,
    String? profilePicturePath,
    DateTime? updatedAt,
    bool? isActive,
    String? bio,
    String? phoneNumber,
    Map<String, dynamic>? settings,
  }) {
    return User(
      id: id,
      email: email ?? this.email,
      username: username ?? this.username,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      profilePicturePath: profilePicturePath ?? this.profilePicturePath,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isActive: isActive ?? this.isActive,
      bio: bio ?? this.bio,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      settings: settings ?? this.settings,
    );
  }
}
