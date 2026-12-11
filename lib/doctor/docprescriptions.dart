import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/shared/prescription_view.dart';
import 'package:herhealth/widgets/common.dart';

/// PRESCRIPTIONS (doctor).
///
/// - With an [appointment]: the form to write the prescription for that appointment.
/// - Without: appointments that still need a prescription + the prescriptions already written.
///
/// The backend accepts one prescription per appointment, only for the doctor's own
/// ACCEPTED or COMPLETED appointments.
/// POST /api/prescriptions {appointmentPublicId, diagnosis, notes, medicines[]}   GET /api/prescriptions/my
class docprescriptions extends StatefulWidget {
  final Map<String, dynamic>? appointment;

  const docprescriptions({super.key, this.appointment});

  @override
  State<docprescriptions> createState() => docprescriptionsstate();
}

class docprescriptionsstate extends State<docprescriptions> {
  final GlobalKey<AsyncViewState<Map<String, dynamic>>> _view = GlobalKey();

  Future<Map<String, dynamic>> _load() async {
    final List written = await ApiService.get('prescriptions/my');
    final List upcoming = await ApiService.get('appointments/my?period=UPCOMING');
    final List past = await ApiService.get('appointments/my?period=PAST');
    final done = written.map((p) => p['appointmentPublicId']).toSet();
    final waiting = [...upcoming, ...past]
        .where((a) => (a['status'] == 'ACCEPTED' || a['status'] == 'COMPLETED') && !done.contains(a['publicId']))
        .toList();
    return {'written': written, 'waiting': waiting};
  }

  Future<void> _write(Map<String, dynamic> appointment) async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => _PrescriptionForm(appointment: appointment)));
    _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.appointment != null) {
      return _PrescriptionForm(appointment: widget.appointment!);
    }
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Prescriptions')),
      body: AsyncView<Map<String, dynamic>>(
        key: _view,
        load: _load,
        builder: (context, data) {
          final List waiting = data['waiting'];
          final List written = data['written'];
          if (waiting.isEmpty && written.isEmpty) {
            return ListView(children: const [
              SizedBox(height: 120),
              EmptyView(
                icon: Icons.medication_outlined,
                message: 'No prescriptions yet.\nYou can write one for an accepted or completed appointment.',
              ),
            ]);
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (waiting.isNotEmpty) _heading('Write a prescription'),
              for (final a in waiting)
                AppCard(
                  onTap: () => _write(Map<String, dynamic>.from(a)),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(a['userName'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text('${formatDate(a['date'])} • ${formatTime(a['startTime'])}',
                            style: const TextStyle(color: colors.secondaryText)),
                      ]),
                    ),
                    const Icon(Icons.edit_note, color: colors.pink700),
                  ]),
                ),
              if (written.isNotEmpty) _heading('Written by you'),
              for (final p in written)
                AppCard(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => PrescriptionViewScreen(prescription: Map<String, dynamic>.from(p))),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p['userName'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(p['diagnosis'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('${formatDate(p['appointmentDate'])} • ${(p['medicines'] as List).length} medicine(s)',
                        style: const TextStyle(fontSize: 12, color: colors.secondaryText)),
                  ]),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
      );
}

/// The text fields of one medicine row.
class medicineitem {
  final TextEditingController name = TextEditingController();
  final TextEditingController dosage = TextEditingController();
  final TextEditingController frequency = TextEditingController();
  final TextEditingController duration = TextEditingController();
  final TextEditingController instructions = TextEditingController();

  void dispose() {
    name.dispose();
    dosage.dispose();
    frequency.dispose();
    duration.dispose();
    instructions.dispose();
  }

  Map<String, dynamic> toJson() => {
        'medicineName': name.text.trim(),
        'dosage': dosage.text.trim(),
        'frequency': frequency.text.trim(),
        'duration': duration.text.trim(),
        'instructions': instructions.text.trim(),
      };
}

class _PrescriptionForm extends StatefulWidget {
  final Map<String, dynamic> appointment;

  const _PrescriptionForm({required this.appointment});

  @override
  State<_PrescriptionForm> createState() => _PrescriptionFormState();
}

class _PrescriptionFormState extends State<_PrescriptionForm> {
  final GlobalKey<FormState> _form = GlobalKey();
  final TextEditingController _diagnosis = TextEditingController();
  final TextEditingController _notes = TextEditingController();
  final List<medicineitem> _medicines = [medicineitem()];
  bool _saving = false;

  @override
  void dispose() {
    _diagnosis.dispose();
    _notes.dispose();
    for (final m in _medicines) {
      m.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ApiService.post('prescriptions', {
        'appointmentPublicId': widget.appointment['publicId'],
        'diagnosis': _diagnosis.text.trim(),
        'notes': _notes.text.trim(),
        'medicines': [for (final m in _medicines) m.toJson()],
      });
      if (!mounted) return;
      showMessage(context, 'Prescription saved. The patient can see it now.');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) {
        showMessage(context, e.message, error: true);
        setState(() => _saving = false);
      }
    }
  }

  String? _required(String? value) => (value ?? '').trim().isEmpty ? 'Required' : null;

  InputDecoration _decoration(String label, [String? hint]) => InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
      );

  @override
  Widget build(BuildContext context) {
    final a = widget.appointment;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Write Prescription')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Patient: ${a['userName']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                Text('${formatDate(a['date'])} • ${formatTime(a['startTime'])}',
                    style: const TextStyle(color: colors.secondaryText)),
              ]),
            ),
            TextFormField(
              controller: _diagnosis,
              maxLines: 2,
              decoration: _decoration('Diagnosis'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              decoration: _decoration('Advice / notes (optional)'),
            ),
            const SizedBox(height: 16),
            const Text('Medicines', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (int i = 0; i < _medicines.length; i++) _medicineCard(i),
            OutlinedButton.icon(
              onPressed: () => setState(() => _medicines.add(medicineitem())),
              icon: const Icon(Icons.add),
              label: const Text('Add another medicine'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.lightBlue700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(_saving ? 'Saving...' : 'Save prescription'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _medicineCard(int index) {
    final m = _medicines[index];
    return AppCard(
      child: Column(
        children: [
          Row(children: [
            Expanded(child: Text('Medicine ${index + 1}', style: const TextStyle(fontWeight: FontWeight.w600))),
            if (_medicines.length > 1)
              IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.delete_outline, color: colors.error),
                onPressed: () => setState(() => _medicines.removeAt(index).dispose()),
              ),
          ]),
          TextFormField(controller: m.name, decoration: _decoration('Name'), validator: _required),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: TextFormField(
                  controller: m.dosage, decoration: _decoration('Dosage', '500 mg'), validator: _required),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                  controller: m.duration, decoration: _decoration('Duration', '5 days'), validator: _required),
            ),
          ]),
          const SizedBox(height: 8),
          TextFormField(
              controller: m.frequency, decoration: _decoration('Frequency', 'Twice a day'), validator: _required),
          const SizedBox(height: 8),
          TextFormField(controller: m.instructions, decoration: _decoration('Instructions (optional)', 'After food')),
        ],
      ),
    );
  }
}
