/// Data models matching the backend's JSON responses.
library;

double? _toDouble(dynamic v) => v == null ? null : (v as num).toDouble();

/// The clinics' / backend's time zone: India Standard Time, UTC+05:30 (no daylight saving).
/// Appointment dates and start times from the backend are wall-clock values in this zone.
const Duration clinicUtcOffset = Duration(hours: 5, minutes: 30);

/// The instant of a clinic-local wall-clock time.
DateTime clinicInstant(int year, int month, int day, [int hour = 0, int minute = 0]) =>
    DateTime.utc(year, month, day, hour, minute).subtract(clinicUtcOffset);

/// Today's calendar date in the clinic zone (as a date-only local DateTime, like DateUtils.dateOnly).
DateTime clinicToday() {
  final now = DateTime.now().toUtc().add(clinicUtcOffset);
  return DateTime(now.year, now.month, now.day);
}

final RegExp _hasUtcOffset = RegExp(r'(Z|[+-]\d{2}:?\d{2})$');

/// Backend timestamps (createdAt, lastLoginAt) carry an offset, e.g. 2026-12-11T10:00:00+05:30.
/// Older backends sent India time without one, so a missing offset is read as clinic time.
/// The result is in the device's zone, ready for display.
DateTime? _toDate(dynamic v) {
  if (v == null) return null;
  var s = v as String;
  if (!_hasUtcOffset.hasMatch(s)) s = '$s+05:30';
  return DateTime.tryParse(s)?.toLocal();
}

class Doctor {
  final String publicId;
  final String? name;
  final String specialization;
  final String? qualification;
  final int? experienceYears;
  final double? consultationFee;
  final String? clinicName;
  final String? clinicAddress;
  final String? city;
  final String? languages;
  final String? bio;
  final double? rating;
  final bool available; // the doctor's own "accepting appointments" toggle
  final bool hiddenByAdmin; // admin moderation flag (separate from [available])
  final String? accountRole; // the doctor's user account: DOCTOR unless an admin changed it
  final String? accountStatus; // ACTIVE or INACTIVE (suspended)

  Doctor({
    required this.publicId,
    required this.specialization,
    required this.available,
    this.hiddenByAdmin = false,
    this.accountRole,
    this.accountStatus,
    this.name,
    this.qualification,
    this.experienceYears,
    this.consultationFee,
    this.clinicName,
    this.clinicAddress,
    this.city,
    this.languages,
    this.bio,
    this.rating,
  });

  factory Doctor.fromJson(Map<String, dynamic> j) => Doctor(
        publicId: j['publicId'] as String,
        name: j['name'] as String?,
        specialization: j['specialization'] as String,
        qualification: j['qualification'] as String?,
        experienceYears: j['experienceYears'] as int?,
        consultationFee: _toDouble(j['consultationFee']),
        clinicName: j['clinicName'] as String?,
        clinicAddress: j['clinicAddress'] as String?,
        city: j['city'] as String?,
        languages: j['languages'] as String?,
        bio: j['bio'] as String?,
        rating: _toDouble(j['rating']),
        available: j['available'] as bool? ?? false,
        hiddenByAdmin: j['hiddenByAdmin'] as bool? ?? false,
        accountRole: j['accountRole'] as String?,
        accountStatus: j['accountStatus'] as String?,
      );
}

class Appointment {
  final String publicId;
  final DateTime date;
  final String startTime; // "HH:mm" or "HH:mm:ss"
  final int durationMinutes;
  final String type; // IN_PERSON | VIDEO
  final String status; // REQUESTED | CONFIRMED | COMPLETED | CANCELLED
  final String? reason;
  final String? doctorNotes;
  final double? fee;
  final String paymentStatus; // PENDING | PAID | REFUNDED
  final String doctorPublicId;
  final String? doctorName;
  final String? doctorSpecialization;
  final String? clinicName;
  final String patientPublicId;
  final String? patientName;
  final String? patientPhone;

  Appointment({
    required this.publicId,
    required this.date,
    required this.startTime,
    required this.durationMinutes,
    required this.type,
    required this.status,
    required this.paymentStatus,
    required this.doctorPublicId,
    required this.patientPublicId,
    this.reason,
    this.doctorNotes,
    this.fee,
    this.doctorName,
    this.doctorSpecialization,
    this.clinicName,
    this.patientName,
    this.patientPhone,
  });

  /// Start time without seconds, e.g. "10:30".
  String get time => startTime.length >= 5 ? startTime.substring(0, 5) : startTime;

  /// The moment the appointment starts. [date]/[startTime] are clinic-local (India) wall-clock values,
  /// so this is correct even when the device is set to another time zone. Show [date] and [time] as-is.
  DateTime get startsAt {
    final parts = time.split(':');
    return clinicInstant(date.year, date.month, date.day, int.parse(parts[0]), int.parse(parts[1]));
  }

  bool get isActive => status == 'REQUESTED' || status == 'CONFIRMED';

  bool get isUpcoming => isActive && !startsAt.isBefore(DateTime.now().subtract(const Duration(hours: 1)));

  factory Appointment.fromJson(Map<String, dynamic> j) {
    final d = (j['doctor'] as Map?)?.cast<String, dynamic>() ?? const {};
    final p = (j['patient'] as Map?)?.cast<String, dynamic>() ?? const {};
    return Appointment(
      publicId: j['publicId'] as String,
      date: DateTime.parse(j['date'] as String),
      startTime: j['startTime'] as String,
      durationMinutes: j['durationMinutes'] as int? ?? 30,
      type: j['type'] as String? ?? 'IN_PERSON',
      status: j['status'] as String,
      reason: j['reason'] as String?,
      doctorNotes: j['doctorNotes'] as String?,
      fee: _toDouble(j['fee']),
      paymentStatus: j['paymentStatus'] as String? ?? 'PENDING',
      doctorPublicId: d['publicId'] as String? ?? '',
      doctorName: d['name'] as String?,
      doctorSpecialization: d['specialization'] as String?,
      clinicName: d['clinicName'] as String?,
      patientPublicId: p['publicId'] as String? ?? '',
      patientName: p['name'] as String?,
      patientPhone: p['phone'] as String?,
    );
  }
}

class AdminStats {
  final int totalUsers;
  final int patients;
  final int doctors;
  final int admins;
  final int suspendedUsers;
  final int doctorProfiles;
  final int availableDoctors;
  final int totalAppointments;
  final int appointmentsToday;
  final Map<String, int> appointmentsByStatus;
  final double revenuePaid;

  AdminStats({
    required this.totalUsers,
    required this.patients,
    required this.doctors,
    required this.admins,
    required this.suspendedUsers,
    required this.doctorProfiles,
    required this.availableDoctors,
    required this.totalAppointments,
    required this.appointmentsToday,
    required this.appointmentsByStatus,
    required this.revenuePaid,
  });

  factory AdminStats.fromJson(Map<String, dynamic> j) => AdminStats(
        totalUsers: j['totalUsers'] as int,
        patients: j['patients'] as int,
        doctors: j['doctors'] as int,
        admins: j['admins'] as int,
        suspendedUsers: j['suspendedUsers'] as int,
        doctorProfiles: j['doctorProfiles'] as int,
        availableDoctors: j['availableDoctors'] as int,
        totalAppointments: j['totalAppointments'] as int,
        appointmentsToday: j['appointmentsToday'] as int,
        appointmentsByStatus: (j['appointmentsByStatus'] as Map)
            .map((k, v) => MapEntry(k as String, (v as num).toInt())),
        revenuePaid: _toDouble(j['revenuePaid']) ?? 0,
      );
}

class AdminUser {
  final String publicId;
  final String? name;
  final String? email;
  final String? phone;
  final String role;
  final String status;
  final DateTime? lastLoginAt;
  final DateTime? createdAt;

  AdminUser({
    required this.publicId,
    required this.role,
    required this.status,
    this.name,
    this.email,
    this.phone,
    this.lastLoginAt,
    this.createdAt,
  });

  factory AdminUser.fromJson(Map<String, dynamic> j) => AdminUser(
        publicId: j['publicId'] as String,
        name: j['name'] as String?,
        email: j['email'] as String?,
        phone: j['phone'] as String?,
        role: j['role'] as String,
        status: j['status'] as String,
        lastLoginAt: _toDate(j['lastLoginAt']),
        createdAt: _toDate(j['createdAt']),
      );
}

class PageResult<T> {
  final List<T> items;
  final int page;
  final int totalItems;
  final int totalPages;

  PageResult({required this.items, required this.page, required this.totalItems, required this.totalPages});

  factory PageResult.fromJson(Map<String, dynamic> j, T Function(Map<String, dynamic>) parse) => PageResult(
        items: (j['items'] as List).map((e) => parse((e as Map).cast<String, dynamic>())).toList(),
        page: j['page'] as int,
        totalItems: j['totalItems'] as int,
        totalPages: j['totalPages'] as int,
      );
}
