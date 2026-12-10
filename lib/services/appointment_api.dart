import 'package:herhealth/services/api_client.dart';
import 'package:herhealth/services/models.dart';

class AppointmentApi {
  AppointmentApi._();

  /// Patient books. [date] is a calendar day; [time] is "HH:mm".
  static Future<Appointment> book({
    required String doctorPublicId,
    required DateTime date,
    required String time,
    required String type,
    String? reason,
  }) async {
    final res = await ApiClient.dio.post('/api/appointments', data: {
      'doctorPublicId': doctorPublicId,
      'date': _isoDate(date),
      'startTime': time,
      'type': type,
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
    });
    return Appointment.fromJson((res.data as Map).cast<String, dynamic>());
  }

  /// Patient: own bookings. Doctor: bookings made with them. Optional status filter.
  static Future<List<Appointment>> mine({String? status}) async {
    final res = await ApiClient.dio.get('/api/appointments/me', queryParameters: {
      'status': ?status,
    });
    return (res.data as List).map((e) => Appointment.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  /// Doctor: CONFIRMED / COMPLETED / CANCELLED. Patient: CANCELLED only.
  /// [doctorNotes]: null leaves the notes unchanged; an empty string clears them.
  static Future<Appointment> updateStatus(String publicId, String status, {String? doctorNotes}) async {
    final res = await ApiClient.dio.patch('/api/appointments/$publicId/status', data: {
      'status': status,
      if (doctorNotes != null) 'doctorNotes': doctorNotes.trim(),
    });
    return Appointment.fromJson((res.data as Map).cast<String, dynamic>());
  }

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
