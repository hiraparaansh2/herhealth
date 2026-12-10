import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_error.dart';
import 'package:herhealth/services/appointment_api.dart';
import 'package:herhealth/services/models.dart';
import 'package:herhealth/widgets/common.dart';

/// Patient picks a date, time slot and visit type, then sends the booking request.
/// Pops with `true` when the appointment was created.
class BookAppointmentScreen extends StatefulWidget {
  final Doctor doctor;
  const BookAppointmentScreen({super.key, required this.doctor});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  /// 30-minute slots in clinic hours, 08:00 to 19:30 (the backend enforces the same grid and hours).
  static final List<String> _slots = [
    for (var h = 8; h < 20; h++) ...['${h.toString().padLeft(2, '0')}:00', '${h.toString().padLeft(2, '0')}:30'],
  ];

  final _reasonController = TextEditingController();
  // Dates and slots are clinic (India) time, whatever the device's time zone is.
  DateTime _date = _daysFromToday(1);

  static DateTime _daysFromToday(int days) {
    final today = clinicToday();
    return DateTime(today.year, today.month, today.day + days);
  }
  String? _time;
  String _type = 'IN_PERSON';
  bool _submitting = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  bool _isPast(String slot) {
    final parts = slot.split(':');
    final t = clinicInstant(_date.year, _date.month, _date.day, int.parse(parts[0]), int.parse(parts[1]));
    return t.isBefore(DateTime.now());
  }

  Future<void> _pickDate() async {
    final today = clinicToday();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: today,
      lastDate: _daysFromToday(90),
    );
    if (picked != null && mounted) {
      setState(() {
        _date = picked;
        if (_time != null && _isPast(_time!)) _time = null;
      });
    }
  }

  Future<void> _submit() async {
    if (_time == null) {
      showSnack(context, 'Please choose a time slot.', error: true);
      return;
    }
    setState(() => _submitting = true);
    try {
      await AppointmentApi.book(
        doctorPublicId: widget.doctor.publicId,
        date: _date,
        time: _time!,
        type: _type,
        reason: _reasonController.text,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showSnack(context, apiErrorMessage(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.doctor;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.pink400,
        foregroundColor: colors.white,
        title: const Text('Book Appointment'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(backgroundColor: colors.pink100, child: Icon(Icons.person, color: colors.pink700)),
            title: Text(d.name ?? 'Doctor', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${d.specialization} · Fee ${formatMoney(d.consultationFee)}'),
          ),
          const Divider(),
          const Text('Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today),
            label: Text(formatDate(_date)),
          ),
          const SizedBox(height: 16),
          const Text('Time', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _slots.map((s) {
              final past = _isPast(s);
              return ChoiceChip(
                label: Text(s),
                selected: _time == s,
                selectedColor: colors.pink200,
                onSelected: past ? null : (_) => setState(() => _time = s),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const Text('Visit type', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'IN_PERSON', label: Text('In person'), icon: Icon(Icons.local_hospital)),
              ButtonSegment(value: 'VIDEO', label: Text('Video'), icon: Icon(Icons.videocam)),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _reasonController,
            maxLength: 500,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Reason for visit (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            style: FilledButton.styleFrom(backgroundColor: colors.pink500, minimumSize: const Size.fromHeight(50)),
            child: _submitting
                ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Request appointment', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
