import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/patient/finddoctors.dart';
import 'package:herhealth/patient/payment.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/shared/appointment_details.dart';
import 'package:herhealth/widgets/common.dart';
import 'package:intl/intl.dart';

/// DOCTOR PROFILE + BOOKING.
///
///   1. shows the doctor's details, weekly availability and reviews
///   2. the patient picks a date -> the backend returns the free 30-minute slots
///   3. the patient picks a slot, writes the reason and books
///   4. the app goes straight to the (demo) payment for that appointment
///
/// GET  /api/doctors/{id}   /availability   /feedback   /available-slots?date=
/// POST /api/appointments   {doctorPublicId, date, time, reason}
class DoctorDetailsScreen extends StatefulWidget {
  final String doctorPublicId;

  const DoctorDetailsScreen({super.key, required this.doctorPublicId});

  @override
  State<DoctorDetailsScreen> createState() => _DoctorDetailsScreenState();
}

class _DoctorDetailsScreenState extends State<DoctorDetailsScreen> {
  final TextEditingController _reason = TextEditingController();

  DateTime _date = DateTime.now();
  List _slots = []; // the free slots of the chosen day
  int _slotsOfDay = 0; // all slots of that day, free or not
  String? _time;
  bool _loadingSlots = false;
  String? _slotError;
  bool _booking = false;

  String get _id => widget.doctorPublicId;

  @override
  void initState() {
    super.initState();
    _loadSlots();
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _load() async {
    final doctor = Map<String, dynamic>.from(await ApiService.get('doctors/$_id'));
    final List availability = await ApiService.get('doctors/$_id/availability');
    final List feedback = await ApiService.get('doctors/$_id/feedback');
    return {'doctor': doctor, 'availability': availability, 'feedback': feedback};
  }

  Future<void> _loadSlots() async {
    setState(() {
      _loadingSlots = true;
      _slotError = null;
      _time = null;
    });
    try {
      final day = DateFormat('yyyy-MM-dd').format(_date);
      // The backend sends every slot of the day (9:00 AM - 11:55 PM, inside the doctor's
      // hours) with "available": false for a booked or past one. Only the free ones are
      // shown. The backend checks again when the appointment is booked.
      final List all = await ApiService.get('doctors/$_id/available-slots?date=$day');
      _slotsOfDay = all.length;
      _slots = all.where((slot) => slot['available'] == true).toList();
    } on ApiException catch (e) {
      _slotsOfDay = 0;
      _slots = [];
      _slotError = e.message;
    }
    if (mounted) setState(() => _loadingSlots = false);
  }

  Future<void> _book(Map<String, dynamic> doctor) async {
    if (_time == null) {
      showMessage(context, 'Please choose a time slot.', error: true);
      return;
    }
    if (_reason.text.trim().length < 3) {
      showMessage(context, 'Please write the reason for the consultation.', error: true);
      return;
    }
    final ok = await confirm(
      context,
      'Book appointment',
      'Dr. ${doctor['name']}\n${DateFormat('dd MMM yyyy').format(_date)} at ${formatTime(_time)}\n'
          'Fee: ${money(doctor['consultationFee'])}',
      yes: 'Book',
      no: 'Back',
    );
    if (!ok) return;

    setState(() => _booking = true);
    try {
      final appointment = Map<String, dynamic>.from(await ApiService.post('appointments', {
        'doctorPublicId': _id,
        'date': DateFormat('yyyy-MM-dd').format(_date),
        'time': _time,
        'reason': _reason.text.trim(),
      }));
      if (!mounted) return;
      showMessage(context, 'Appointment booked. Please complete the payment.');
      // Payment first, then the appointment details
      await Navigator.push(context, MaterialPageRoute(builder: (_) => payment(appointment: appointment)));
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => AppointmentDetailsScreen(appointmentPublicId: appointment['publicId'])),
      );
    } on ApiException catch (e) {
      if (mounted) {
        showMessage(context, e.message, error: true);
        setState(() => _booking = false);
        _loadSlots(); // the slot may just have been taken by someone else
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Doctor Profile')),
      body: AsyncView<Map<String, dynamic>>(
        load: _load,
        builder: (context, data) => _content(data),
      ),
    );
  }

  Widget _content(Map<String, dynamic> data) {
    final Map<String, dynamic> d = data['doctor'];
    final List availability = data['availability'];
    final List reviews = data['feedback'];
    final rating = (d['averageRating'] ?? 0).toDouble();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                DoctorAvatar(imageUrl: d['profileImageUrl'], radius: 34),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Flexible(
                        child: Text('Dr. ${d['name']}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.verified, size: 18, color: colors.success),
                    ]),
                    Text(d['specialization'] ?? '', style: const TextStyle(color: colors.secondaryText)),
                    Text(d['qualification'] ?? '', style: const TextStyle(fontSize: 12)),
                  ]),
                ),
              ]),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _fact('${d['experienceYears'] ?? 0} yrs', 'Experience'),
                  _fact('${rating.toStringAsFixed(1)} ★', '${d['totalFeedback'] ?? 0} reviews'),
                  _fact(money(d['consultationFee']), 'Fee / 30 min'),
                ],
              ),
              if ((d['bio'] ?? '').toString().isNotEmpty) ...[
                const Divider(height: 24),
                Text(d['bio']),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final c in d['categories'] as List)
                    Chip(
                      label: Text(c['name'], style: const TextStyle(fontSize: 12)),
                      backgroundColor: colors.pink50,
                      side: BorderSide.none,
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ),
        ),

        // ----- Weekly availability -----
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Weekly availability', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              if (availability.isEmpty)
                const Text('Every day, 9:00 AM - 11:55 PM', style: TextStyle(color: colors.secondaryText)),
              for (final row in availability)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(children: [
                    SizedBox(width: 110, child: Text(_dayName(row['dayOfWeek']))),
                    Text('${formatTime(row['startTime'])} - ${formatTime(row['endTime'])}'),
                  ]),
                ),
            ],
          ),
        ),

        // ----- Booking -----
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Book an appointment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              SizedBox(
                height: 64,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 14, // the next two weeks
                  itemBuilder: (context, index) {
                    final day = DateTime.now().add(Duration(days: index));
                    final selected = DateUtils.isSameDay(day, _date);
                    return GestureDetector(
                      onTap: () {
                        setState(() => _date = day);
                        _loadSlots();
                      },
                      child: Container(
                        width: 54,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: selected ? colors.pink600 : colors.pink50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(DateFormat('EEE').format(day),
                                style: TextStyle(fontSize: 11, color: selected ? Colors.white : colors.secondaryText)),
                            Text(DateFormat('d').format(day),
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: selected ? Colors.white : colors.primaryText)),
                            Text(DateFormat('MMM').format(day),
                                style: TextStyle(fontSize: 10, color: selected ? Colors.white : colors.secondaryText)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Text('Time slots on ${DateFormat('dd MMM yyyy').format(_date)}',
                  style: const TextStyle(color: colors.secondaryText, fontSize: 12)),
              const SizedBox(height: 6),
              if (_loadingSlots) const Padding(padding: EdgeInsets.all(12), child: LoadingView()),
              if (!_loadingSlots && _slotError != null) Text(_slotError!, style: const TextStyle(color: colors.error)),
              if (!_loadingSlots && _slotError == null && _slots.isEmpty)
                Text(
                    _slotsOfDay == 0
                        ? 'The doctor is not available on this day.'
                        : 'No free slot is left on this day. Please choose another day.',
                    style: const TextStyle(color: colors.secondaryText)),
              if (!_loadingSlots)
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final slot in _slots)
                      ChoiceChip(
                        label: Text(formatTime(slot['startTime'])),
                        selected: _time == slot['startTime'],
                        selectedColor: colors.pink200,
                        onSelected: (_) => setState(() => _time = slot['startTime']),
                      ),
                  ],
                ),
              const SizedBox(height: 12),
              TextField(
                controller: _reason,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Reason for consultation',
                  hintText: 'Describe your concern briefly',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _booking ? null : () => _book(d),
                  style: ElevatedButton.styleFrom(backgroundColor: colors.pink700, foregroundColor: Colors.white),
                  child: Text(_booking
                      ? 'Booking...'
                      : _time == null
                          ? 'Choose a slot to book'
                          : 'Book ${formatTime(_time)} • ${money(d['consultationFee'])}'),
                ),
              ),
            ],
          ),
        ),

        // ----- Reviews -----
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text('Patient feedback', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
        if (reviews.isEmpty) const Text('No feedback yet.', style: TextStyle(color: colors.secondaryText)),
        for (final r in reviews)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(r['userName'] ?? 'Patient', style: const TextStyle(fontWeight: FontWeight.w600))),
                  for (int i = 0; i < 5; i++)
                    Icon(i < (r['rating'] ?? 0) ? Icons.star : Icons.star_border, size: 15, color: Colors.amber),
                ]),
                if ((r['comment'] ?? '').toString().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(r['comment']),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _fact(String value, String label) {
    return Column(children: [
      Text(value, style: const TextStyle(fontWeight: FontWeight.w700, color: colors.pink700, fontSize: 15)),
      Text(label, style: const TextStyle(fontSize: 11, color: colors.secondaryText)),
    ]);
  }

  // MONDAY -> Monday
  String _dayName(dynamic day) {
    final s = day.toString().toLowerCase();
    return s.isEmpty ? '' : s[0].toUpperCase() + s.substring(1);
  }
}
