import '../../../../shared/models/user_role.dart';
import 'company_model.dart';

class UserModel {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String employeeId;
  final UserRole role;
  final String companyId;
  final Company? company;
  final String? designation;
  final String? department;
  final String? avatarUrl;
  final List<String> permissions;

  const UserModel({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.employeeId,
    required this.role,
    required this.companyId,
    this.company,
    this.designation,
    this.department,
    this.avatarUrl,
    this.permissions = const [],
  });

  String get fullName => '$firstName $lastName';
  String get initials => '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'.toUpperCase();

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      employeeId: json['employeeId'] as String,
      role: UserRole.fromString(json['role'] as String? ?? 'EMPLOYEE'),
      companyId: json['companyId'] as String,
      company: json['company'] != null ? Company.fromJson(json['company'] as Map<String, dynamic>) : null,
      designation: json['designation'] as String?,
      department: json['department'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      permissions: (json['permissions'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'employeeId': employeeId,
      'role': role.toFormattedString(),
      'companyId': companyId,
      'company': company?.toJson(),
      'designation': designation,
      'department': department,
      'avatarUrl': avatarUrl,
      'permissions': permissions,
    };
  }
}
