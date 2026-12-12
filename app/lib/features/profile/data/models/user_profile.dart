import '../../../authentication/data/models/user_role.dart';

/// Initials from a name: "Amira Ben Salem" -> "AB".
String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts[1][0]).toUpperCase();
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.role,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.skills = '',
    this.companyName = '',
    this.avatarUrl,
  });

  final String id;
  final UserRole role;
  final String fullName;
  final String email;
  final String phone;
  final String skills; // job seekers
  final String companyName; // employers
  final String? avatarUrl;

  bool get isEmployer => role == UserRole.employer;
  String get initials => initialsOf(fullName);

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as String,
        role: UserRole.fromApi(json['role'] as String?),
        fullName: json['fullName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        skills: json['skills'] as String? ?? '',
        companyName: json['companyName'] as String? ?? '',
        avatarUrl: json['avatarUrl'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role.apiValue,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'skills': skills,
        'companyName': companyName,
        'avatarUrl': avatarUrl,
      };
}
