import 'package:herhealth/services/api_client.dart';

/// Complaints raised from the app; admins answer them in the admin panel.
class ComplaintApi {
  ComplaintApi._();

  /// [reason] is one of: doctor_late, wrong_prescription, payment_issue, app_glitch, poor_behaviour, other.
  static Future<void> create({required String reason, required String description, String? appointmentPublicId}) async {
    await ApiClient.dio.post('/api/complaints', data: {
      'reason': reason,
      'description': description,
      'appointmentPublicId': ?appointmentPublicId,
    });
  }
}
