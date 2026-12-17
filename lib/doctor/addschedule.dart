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
/// BOOKING HOURS: appointments exist only between 9:00 AM and 11:55 PM. A time outside
/// these hours is refused here and again by the backend. A doctor who has not added
/// any time at all can be booked during the whole booking hours.
///
/// GET    /api/doctors/booking-hours           {startTime, endTime, slotMinutes}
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

  // Booking hours of the whole app. The real values are read from the backend in _load().
  TimeOfDay _dayStart = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _dayEnd = const TimeOfDay(hour: 23, minute: 55);

  /// "09:00:00" -> TimeOfDay
  TimeOfDay _time(String text) {
    final parts = text.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  int _minutes(TimeOfDay t) => t.hour * 60 + t.minute;

  Future<List> _load() async {
    final me = await ApiService.get('doctors/profile'); // 404 when the profile is not created yet
    try {
      final hours = await ApiService.get('doctors/booking-hours');
      _dayStart = _time(hours['startTime']);
      _dayEnd = _time(hours['endTime']);
    } catch (_) {
      // keep 9:00 AM - 11:55 PM; the backend checks every time again anyway
    }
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
      initialTime: _dayStart,
      helpText: 'START TIME (${day.substring(0, 3)})',
    );
    if (start == null || !mounted) return;
    if (_minutes(start) < _minutes(_dayStart) || _minutes(start) >= _minutes(_dayEnd)) {
      showMessage(context, 'The start time must be between ${_dayStart.format(context)} and ${_dayEnd.format(context)}.',
          error: true);
      return;
    }
    final TimeOfDay? end = await showTimePicker(
      context: context,
      initialTime: start.hour + 4 > _dayEnd.hour ? _dayEnd : TimeOfDay(hour: start.hour + 4, minute: start.minute),
      helpText: 'END TIME (${day.substring(0, 3)})',
    );
    if (end == null || !mounted) return;
    if (_minutes(end) <= _minutes(start)) {
      showMessage(context, 'The end time must be after the start time.', error: true);
      return;
    }
    if (_minutes(end) > _minutes(_dayEnd)) {
      showMessage(context, 'The end time cannot be later than ${_dayEnd.format(context)}.', error: true);
      return;
    }
    if (_minutes(end) - _minutes(start) < 30) {
      showMessage(context, 'Add at least 30 minutes, so that one appointment fits.', error: true);
      return;
    }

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
              Text(
                'Patients can book 30-minute slots inside these times. '
                'Appointments are possible only between ${_dayStart.format(context)} and '
                '${_dayEnd.format(context)}. Times are in India time (IST).',
                style: const TextStyle(color: colors.secondaryText),
              ),
              if (list.isEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: colors.lightBlue50, borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    'You have not added any time yet, so patients can book you on every day from '
                    '${_dayStart.format(context)} to ${_dayEnd.format(context)}. '
                    'Add your own times below to limit this.',
                  ),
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
              child: Text('No time added', style: TextStyle(color: colors.secondaryText)),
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
