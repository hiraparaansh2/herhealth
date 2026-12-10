import 'package:dio/dio.dart';
import 'package:herhealth/services/api_client.dart';
import 'package:herhealth/services/models.dart';

class DoctorApi {
  DoctorApi._();

  /// Available doctors, best rated first. Both filters are optional.
  static Future<List<Doctor>> search({String? specialization, String? city}) async {
    final res = await ApiClient.dio.get('/api/doctors', queryParameters: {
      if (specialization != null && specialization.trim().isNotEmpty) 'specialization': specialization.trim(),
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
    });
    return (res.data as List).map((e) => Doctor.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  /// The signed-in doctor's own profile, or null if not created yet.
  static Future<Doctor?> myProfile() async {
    try {
      final res = await ApiClient.dio.get('/api/doctors/me');
      return Doctor.fromJson((res.data as Map).cast<String, dynamic>());
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  static Future<Doctor> saveMyProfile(Map<String, dynamic> profile) async {
    final res = await ApiClient.dio.put('/api/doctors/me', data: profile);
    return Doctor.fromJson((res.data as Map).cast<String, dynamic>());
  }
}
