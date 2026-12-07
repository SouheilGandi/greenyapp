import 'dart:convert';

class User {
  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? imageUrl;
  final String? phoneNumber;
  final String role;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int tokenVersion;

  const User({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.imageUrl,
    this.phoneNumber,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
    required this.tokenVersion,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    // Helper to safely parse DateTime strings
    DateTime? parseDateTime(String? dateString) {
      if (dateString == null) return null;
      try {
        return DateTime.parse(dateString);
      } catch (e) {
        print('Error parsing date: $dateString, Error: $e');
        return null;
      }
    }

    return User(
      id: json['_id'] as String,
      email: json['email'] as String,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      imageUrl: json['imageUrl'] as String?,
      role: json['role'] as String? ?? 'user', // Default role if missing
      phoneNumber: json['phoneNumber'] as String?,
      createdAt: parseDateTime(json['createdAt'] as String?),
      updatedAt: parseDateTime(json['updatedAt'] as String?),
      tokenVersion: (json['tokenVersion'] ?? 0) as int,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'email': email,
    'firstName': firstName,
    'lastName': lastName,
    'imageUrl': imageUrl,
    'phoneNumber': phoneNumber,
    'role': role,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'tokenVersion': tokenVersion,
  };

  // Helper to create User from JSON string (used when reading from secure storage)
  static User? fromJsonString(String? jsonString) {
    if (jsonString == null) return null;
    try {
      return User.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
    } catch (e) {
      print('Error decoding user from JSON string: $e');
      return null;
    }
  }
}
