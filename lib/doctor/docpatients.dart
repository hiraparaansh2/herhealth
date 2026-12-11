import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/shared/appointment_details.dart';
import 'package:herhealth/widgets/common.dart';

/// MY PATIENTS (doctor).
///
/// The backend has no separate "patients" table for a doctor: a patient is simply
/// somebody who booked an appointment. So this screen groups the doctor's
/// appointments by patient.   GET /api/appointments/my
class docpatients extends StatefulWidget {
  const docpatients({super.key});

  @override
  State<docpatients> createState() => _docpatientsState();
}

class _docpatientsState extends State<docpatients> {
  /// One entry per patient: {name, appointments: [...newest first]}
  Future<List<Map<String, dynamic>>> _load() async {
    final List upcoming = await ApiService.get('appointments/my?period=UPCOMING');
    final List past = await ApiService.get('appointments/my?period=PAST');

    final Map<String, Map<String, dynamic>> byPatient = {};
    for (final a in [...upcoming, ...past]) {
      final patient = byPatient.putIfAbsent(
        a['userPublicId'],
        () => {'name': a['userName'], 'appointments': <Map<String, dynamic>>[]},
      );
      (patient['appointments'] as List).add(Map<String, dynamic>.from(a));
    }
    for (final patient in byPatient.values) {
      (patient['appointments'] as List)
          .sort((x, y) => '${y['date']} ${y['startTime']}'.compareTo('${x['date']} ${x['startTime']}'));
    }
    return byPatient.values.toList()
      ..sort((x, y) => x['name'].toString().toLowerCase().compareTo(y['name'].toString().toLowerCase()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('My Patients'), automaticallyImplyLeading: false),
      body: AsyncView<List<Map<String, dynamic>>>(
        load: _load,
        builder: (context, patients) {
          if (patients.isEmpty) {
            return ListView(children: const [
              SizedBox(height: 120),
              EmptyView(icon: Icons.people_outline, message: 'Patients who book you will appear here.'),
            ]);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: patients.length,
            itemBuilder: (context, index) {
              final patient = patients[index];
              final List visits = patient['appointments'];
              final String name = patient['name'] ?? '';
              return AppCard(
                padding: EdgeInsets.zero,
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: colors.lightBlue50,
                      child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
                          style: const TextStyle(color: colors.lightBlue800, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${visits.length} appointment(s) • last ${formatDate(visits.first['date'])}'),
                    children: [
                      for (final a in visits)
                        ListTile(
                          dense: true,
                          title: Text('${formatDate(a['date'])} • ${formatTime(a['startTime'])}'),
                          subtitle: (a['reason'] ?? '').toString().isEmpty ? null : Text(a['reason']),
                          trailing: StatusChip(a['status']),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => AppointmentDetailsScreen(appointmentPublicId: a['publicId'])),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
