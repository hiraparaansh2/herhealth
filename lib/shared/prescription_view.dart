import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/services/session.dart';
import 'package:herhealth/widgets/common.dart';

/// One prescription: diagnosis, notes and the medicines.
class PrescriptionViewScreen extends StatelessWidget {
  final Map<String, dynamic> prescription;

  const PrescriptionViewScreen({super.key, required this.prescription});

  @override
  Widget build(BuildContext context) {
    final p = prescription;
    final List medicines = p['medicines'] ?? [];
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Prescription')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Session.isDoctor ? 'Patient: ${p['userName']}' : 'Dr. ${p['doctorName']}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                if (!Session.isDoctor)
                  Text(p['specialization'] ?? '', style: const TextStyle(color: colors.secondaryText)),
                Text('Appointment: ${formatDate(p['appointmentDate'])}',
                    style: const TextStyle(color: colors.secondaryText)),
                const Divider(height: 24),
                const Text('Diagnosis', style: TextStyle(color: colors.secondaryText, fontSize: 12)),
                Text(p['diagnosis'] ?? '-', style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                const Text("Doctor's notes", style: TextStyle(color: colors.secondaryText, fontSize: 12)),
                Text((p['notes'] ?? '').toString().isEmpty ? '-' : p['notes']),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Medicines', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          if (medicines.isEmpty)
            const Text('No medicines were added.', style: TextStyle(color: colors.secondaryText)),
          for (final m in medicines)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.medication, color: colors.pink700, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(m['medicineName'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700))),
                  ]),
                  const SizedBox(height: 6),
                  Text('Dosage: ${m['dosage'] ?? '-'}'),
                  Text('Frequency: ${m['frequency'] ?? '-'}'),
                  Text('Duration: ${m['duration'] ?? '-'}'),
                  if ((m['instructions'] ?? '').toString().isNotEmpty) Text('Instructions: ${m['instructions']}'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// My prescriptions: received (patient) or written (doctor).  GET /api/prescriptions/my
class PrescriptionListScreen extends StatelessWidget {
  final bool showBack;
  final bool showAppBar; // false inside the Profile menu, which already shows the title

  const PrescriptionListScreen({super.key, this.showBack = true, this.showAppBar = true});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: showAppBar ? AppBar(title: const Text('Prescriptions'), automaticallyImplyLeading: showBack) : null,
      body: AsyncView<List>(
        load: () async => await ApiService.get('prescriptions/my') as List,
        builder: (context, list) {
          if (list.isEmpty) {
            return ListView(children: const [
              SizedBox(height: 120),
              EmptyView(icon: Icons.description_outlined, message: 'No prescriptions yet.'),
            ]);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final p = Map<String, dynamic>.from(list[index]);
              return AppCard(
                onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => PrescriptionViewScreen(prescription: p))),
                child: Row(children: [
                  const CircleAvatar(
                      backgroundColor: colors.pink100, child: Icon(Icons.description, color: colors.pink700)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(Session.isDoctor ? (p['userName'] ?? '') : 'Dr. ${p['doctorName']}',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(p['diagnosis'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text('${formatDate(p['appointmentDate'])} • ${(p['medicines'] as List).length} medicine(s)',
                          style: const TextStyle(color: colors.secondaryText, fontSize: 12)),
                    ]),
                  ),
                  const Icon(Icons.chevron_right),
                ]),
              );
            },
          );
        },
      ),
    );
  }
}
