import 'package:herhealth/services/api_client.dart';

/// The backend's view of a user (matches UserResponse.java).
class BackendUser {
  final String publicId;
  final String? name;
  final String? displayName;
  final String? email;
  final String? phone;
  final String role;
  final String status;
  final bool emailVerified;

  BackendUser({
    required this.publicId,
    required this.role,
    required this.status,
    required this.emailVerified,
    this.name,
    this.displayName,
    this.email,
    this.phone,
  });

  factory BackendUser.fromJson(Map<String, dynamic> json) => BackendUser(
        publicId: json['publicId'] as String,
        name: json['name'] as String?,
        displayName: json['displayName'] as String?,
        email: json['email'] as String?,
        phone: json['phone'] as String?,
        role: json['role'] as String,
        status: json['status'] as String,
        emailVerified: json['emailVerified'] as bool? ?? false,
      );
}

class UserApi {
  UserApi._();

  /// Call right after Firebase sign-in. Creates the user in MySQL on first
  /// login (role/name/phone are only used then) and updates last login.
  /// [role] is 'PATIENT' or 'DOCTOR'.
  static Future<BackendUser> sync({
    required String role,
    String? name,
    String? phone,
  }) async {
    final res = await ApiClient.dio.post('/api/users/sync', data: {
      'role': role,
      if (name != null && name.isNotEmpty) 'name': name,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
    });
    return BackendUser.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<BackendUser> me() async {
    final res = await ApiClient.dio.get('/api/users/me');
    return BackendUser.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<BackendUser> updateMe({
    String? name,
    String? displayName,
  }) async {
    final res = await ApiClient.dio.put('/api/users/me', data: {
      'name': ?name,
      'displayName': ?displayName,
    });
    return BackendUser.fromJson(res.data as Map<String, dynamic>);
  }
}
