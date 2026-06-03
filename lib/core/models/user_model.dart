import 'dart:convert';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? university;
  final String? profilePicture;
  final double? ratingScore;
  final int? studentsPassed;
  final List<String> beasiswaDiampu;
  final int progressPercentage;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.university,
    this.profilePicture,
    this.ratingScore,
    this.studentsPassed,
    this.beasiswaDiampu = const [],
    this.progressPercentage = 0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id']?.toString() ?? '',
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        role: json['role'] ?? 'student',
        university: json['university'],
        profilePicture: json['profile_picture'],
        ratingScore: (json['rating_score'] as num?)?.toDouble(),
        studentsPassed: json['students_passed'] as int?,
        beasiswaDiampu: _parseBeasiswaDiampu(json['beasiswa_diampu']),
        progressPercentage: json['progress_percentage'] as int? ?? 0,
      );

  static List<String> _parseBeasiswaDiampu(dynamic value) {
    if (value == null) return [];
    if (value is List) return value.map((e) => e.toString()).toList();
    if (value is String) {
      if (value.trim().isEmpty) return [];
      try {
        final decoded = jsonDecode(value);
        if (decoded is List) return decoded.map((e) => e.toString()).toList();
      } catch (_) {
        // If it's just a regular string, maybe return it as a single element?
        return [value];
      }
    }
    return [];
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'university': university,
        'profile_picture': profilePicture,
        'rating_score': ratingScore,
        'students_passed': studentsPassed,
        'beasiswa_diampu': beasiswaDiampu,
        'progress_percentage': progressPercentage,
      };
}
