import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_error.dart';
import 'package:herhealth/services/appointment_api.dart';
import 'package:herhealth/services/models.dart';
import 'package:herhealth/widgets/common.dart';

/// Doctor's patients: everyone who has booked with this doctor, with visit counts.
class docpatients extends StatefulWidget {
  const docpatients({super.key});

  @override
  State<docpatients> createState() => _docpatientsState();
}

class _PatientSummary {
  final String name;
  final String? phone;
  int visits = 0;
  DateTime? lastVisit;
  _PatientSummary(this.name, this.phone);
}

class _docpatientsState extends State<docpatients> {
  late Future<List<Appointment>> _future;

  @override
  void initState() {
    super.initState();
    _future = AppointmentApi.mine();
  }

  void _reload() => setState(() => _future = AppointmentApi.mine());

  List<_PatientSummary> _group(List<Appointment> all) {
    final map = <String, _PatientSummary>{};
    for (final a in all) {
      final p = map.putIfAbsent(a.patientPublicId, () => _PatientSummary(a.patientName ?? 'Patient', a.patientPhone));
      if (a.status == 'COMPLETED') {
        p.visits++;
        if (p.lastVisit == null || a.date.isAfter(p.lastVisit!)) p.lastVisit = a.date;
      }
    }
    return map.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: Colors.lightBlue,
        foregroundColor: colors.white,
        automaticallyImplyLeading: false,
        title: const Text('My Patients'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _reload();
          await _future.catchError((_) => <Appointment>[]);
        },
        child: FutureBuilder<List<Appointment>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ErrorState(message: apiErrorMessage(snap.error!), onRetry: _reload);
            }
            final patients = _group(snap.data!);
            if (patients.isEmpty) {
              return const EmptyState(icon: Icons.people_outline, message: 'No patients yet.');
            }
            return ListView.separated(
              itemCount: patients.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final p = patients[i];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.lightBlue100,
                    child: Text(p.name.isNotEmpty ? p.name[0].toUpperCase() : '?'),
                  ),
                  title: Text(p.name),
                  subtitle: Text([
                    if (p.phone != null) p.phone!,
                    '${p.visits} completed visit${p.visits == 1 ? '' : 's'}',
                    if (p.lastVisit != null) 'last ${formatDate(p.lastVisit!)}',
                  ].join(' · ')),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
