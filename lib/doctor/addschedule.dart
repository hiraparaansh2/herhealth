import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/widgets/common.dart';

/// MY WEEKLY SCHEDULE (doctor).
///
/// The doctor says on which days and between which times patients can book,
/// for example MONDAY 09:00 - 13:00 and MONDAY 17:00 - 20:00. The backend cuts
/// every range into 30-minute slots that patients see on the booking screen.
///
/// GET    /api/doctors/{myId}/availability
/// POST   /api/doctors/availability            {dayOfWeek, startTime, endTime}
/// PUT    /api/doctors/availability/{id}       (switch a range on / off)
/// DELETE /api/doctors/availability/{id}
class addschedule extends StatefulWidget {
  const addschedule({super.key});

  @override
  State<addschedule> createState() => addschedulestate();
}

class addschedulestate extends State<addschedule> {
  static const List<String> days = [
    'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY' // keep this order
  ];

  final GlobalKey<AsyncViewState<List>> _view = GlobalKey();

  Future<List> _load() async {
    final me = await ApiService.get('doctors/profile'); // 404 when the profile is not created yet
    return await ApiService.get('doctors/${me['publicId']}/availability') as List;
  }

  /// TimeOfDay -> "09:00:00" (the format the backend expects)
  String _apiTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';

  /// Runs one API call, shows the backend's message when it refuses, then reloads the list.
  Future<void> _run(Future<dynamic> Function() call, String done) async {
    try {
      await call();
      if (mounted) showMessage(context, done);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    _view.currentState?.reload();
  }

  Future<void> _add(String day) async {
    final TimeOfDay? start = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      helpText: 'START TIME (${day.substring(0, 3)})',
    );
    if (start == null || !mounted) return;
    final TimeOfDay? end = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: (start.hour + 4).clamp(0, 23), minute: start.minute),
      helpText: 'END TIME (${day.substring(0, 3)})',
    );
    if (end == null) return;

    await _run(
      () => ApiService.post('doctors/availability', {
        'dayOfWeek': day,
        'startTime': _apiTime(start),
        'endTime': _apiTime(end),
      }),
      'Time added',
    );
  }

  Future<void> _toggle(Map<String, dynamic> range, bool on) async {
    await _run(
      () => ApiService.put('doctors/availability/${range['publicId']}', {
        'dayOfWeek': range['dayOfWeek'],
        'startTime': range['startTime'],
        'endTime': range['endTime'],
        'available': on,
      }),
      on ? 'Switched on' : 'Switched off',
    );
  }

  Future<void> _delete(Map<String, dynamic> range) async {
    final ok = await confirm(context, 'Remove this time?',
        '${range['dayOfWeek']} ${formatTime(range['startTime'])} - ${formatTime(range['endTime'])}');
    if (!ok) return;
    await _run(() => ApiService.delete('doctors/availability/${range['publicId']}'), 'Time removed');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('My Weekly Schedule')),
      body: AsyncView<List>(
        key: _view,
        load: _load,
        builder: (context, list) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Patients can book 30-minute slots inside these times. '
                'Times are in India time (IST).',
                style: TextStyle(color: colors.secondaryText),
              ),
              const SizedBox(height: 12),
              for (final day in days) _dayCard(day, list.where((r) => r['dayOfWeek'] == day).toList()),
            ],
          );
        },
      ),
    );
  }

  Widget _dayCard(String day, List ranges) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text('${day[0]}${day.substring(1).toLowerCase()}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            TextButton.icon(
              onPressed: () => _add(day),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add time'),
            ),
          ]),
          if (ranges.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Text('Not available', style: TextStyle(color: colors.secondaryText)),
            ),
          for (final r in ranges)
            Row(children: [
              const Icon(Icons.schedule, size: 18, color: colors.lightBlue700),
              const SizedBox(width: 8),
              Expanded(child: Text('${formatTime(r['startTime'])} - ${formatTime(r['endTime'])}')),
              Switch(
                value: r['available'] == true,
                activeThumbColor: colors.lightBlue700,
                onChanged: (on) => _toggle(Map<String, dynamic>.from(r), on),
              ),
              IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.delete_outline, color: colors.error),
                onPressed: () => _delete(Map<String, dynamic>.from(r)),
              ),
            ]),
        ],
      ),
    );
  }
}
