import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/doctor/docprescriptions.dart';
import 'package:herhealth/patient/feedback.dart';
import 'package:herhealth/patient/payment.dart';
import 'package:herhealth/patient/raisecomplain.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/services/session.dart';
import 'package:herhealth/shared/appointment_list.dart';
import 'package:herhealth/shared/consultation_chat.dart';
import 'package:herhealth/shared/prescription_view.dart';
import 'package:herhealth/shared/reschedule.dart';
import 'package:herhealth/widgets/common.dart';

/// Everything about ONE appointment, for the patient or the doctor of that appointment.
/// The buttons shown depend on the role and on the appointment's status.
///
///   Patient: pay, join chat, cancel, ask to reschedule, see prescription, give feedback, complain
///   Doctor : accept / reject, join chat, mark completed, write prescription, ask to reschedule
///
/// GET /api/appointments/{publicId}  +  GET /api/appointments/{publicId}/reschedule-requests
class AppointmentDetailsScreen extends StatefulWidget {
  final String appointmentPublicId;

  const AppointmentDetailsScreen({super.key, required this.appointmentPublicId});

  @override
  State<AppointmentDetailsScreen> createState() => _AppointmentDetailsScreenState();
}

class _AppointmentDetailsScreenState extends State<AppointmentDetailsScreen> {
  final GlobalKey<AsyncViewState<Map<String, dynamic>>> _view = GlobalKey();
  bool _busy = false;

  String get _id => widget.appointmentPublicId;

  Future<Map<String, dynamic>> _load() async {
    final appointment = Map<String, dynamic>.from(await ApiService.get('appointments/$_id'));
    final List requests = await ApiService.get('appointments/$_id/reschedule-requests');
    // Is there a prescription for this appointment?
    final List prescriptions = await ApiService.get('prescriptions/my');
    final prescription = prescriptions.where((p) => p['appointmentPublicId'] == _id).firstOrNull;
    // Did the patient already give feedback?
    bool feedbackGiven = false;
    if (Session.isPatient && appointment['status'] == 'COMPLETED') {
      final List mine = await ApiService.get('feedback/my');
      feedbackGiven = mine.any((f) => f['appointmentPublicId'] == _id);
    }
    return {
      'appointment': appointment,
      'requests': requests,
      'prescription': prescription,
      'feedbackGiven': feedbackGiven,
    };
  }

  void _reload() => _view.currentState?.reload();

  // Runs one backend action, shows the result, and reloads the screen
  Future<void> _run(Future<dynamic> Function() action, String success) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) showMessage(context, success);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    if (mounted) setState(() => _busy = false);
    _reload();
  }

  Future<void> _setStatus(String status, String question, String success) async {
    if (!await confirm(context, 'Please confirm', question)) return;
    await _run(() => ApiService.put('appointments/$_id/status', {'status': status}), success);
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Appointment Details')),
      body: AsyncView<Map<String, dynamic>>(
        key: _view,
        load: _load,
        builder: (context, data) => _content(data),
      ),
    );
  }

  Widget _content(Map<String, dynamic> data) {
    final Map<String, dynamic> a = data['appointment'];
    final List requests = data['requests'];
    final Map? prescription = data['prescription'];
    final bool feedbackGiven = data['feedbackGiven'];

    final status = a['status'];
    final state = a['consultationState'];
    final paid = a['paymentStatus'] == 'SUCCESS';
    final active = status == 'PENDING' || status == 'ACCEPTED';
    final notOver = state != 'ENDED';
    final started = !DateTime.now().isBefore(DateTime.parse(a['startsAt']).toLocal());

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ----- Who, when, fee -----
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      Session.isDoctor ? (a['userName'] ?? 'Patient') : 'Dr. ${a['doctorName']}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                  StatusChip(status),
                ],
              ),
              if (!Session.isDoctor)
                Text(a['specialization'] ?? '', style: const TextStyle(color: colors.secondaryText)),
              const Divider(height: 24),
              _row(Icons.calendar_today, 'Date', formatDate(a['date'])),
              _row(Icons.schedule, 'Time', '${formatTime(a['startTime'])} - ${formatTime(a['endTime'])}'),
              _row(Icons.currency_rupee, 'Consultation fee', money(a['consultationFee'])),
              _row(Icons.notes, 'Reason', a['reason'] ?? '-'),
            ],
          ),
        ),

        // ----- Payment and chat -----
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Expanded(child: Text('Payment', style: TextStyle(fontWeight: FontWeight.w700))),
                StatusChip(a['paymentStatus'] ?? 'NOT PAID'),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                const Expanded(child: Text('Consultation chat', style: TextStyle(fontWeight: FontWeight.w700))),
                StatusChip(state ?? ''),
              ]),
              const SizedBox(height: 4),
              Text(chatLabel(state), style: const TextStyle(color: colors.secondaryText, fontSize: 12)),
              const SizedBox(height: 12),
              if (Session.isPatient && active && !paid && notOver)
                _button('Pay ${money(a['consultationFee'])} (demo payment)', Icons.payment,
                    () => _open(payment(appointment: a)),
                    filled: true),
              if (a['chatRoomPublicId'] != null || state == 'WAITING' || state == 'LIVE')
                _button(
                  state == 'LIVE'
                      ? 'Join consultation chat'
                      : state == 'ENDED'
                          ? 'View chat history'
                          : 'Open consultation chat',
                  Icons.chat,
                  () => _open(ConsultationChatScreen(appointmentPublicId: _id)),
                  filled: state == 'LIVE',
                ),
            ],
          ),
        ),

        // ----- Reschedule requests -----
        if (requests.isNotEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Reschedule requests', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (final r in requests) _rescheduleRow(Map<String, dynamic>.from(r)),
              ],
            ),
          ),

        // ----- Prescription -----
        if (prescription != null)
          AppCard(
            onTap: () => _open(PrescriptionViewScreen(prescription: Map<String, dynamic>.from(prescription))),
            child: Row(children: [
              const Icon(Icons.description, color: colors.pink700),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Prescription', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text(prescription['diagnosis'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                ]),
              ),
              const Icon(Icons.chevron_right),
            ]),
          ),

        // ----- Actions -----
        if (_busy) const Padding(padding: EdgeInsets.all(12), child: LoadingView()),
        if (!_busy) ...[
          if (Session.isDoctor && status == 'PENDING') ...[
            _button('Accept appointment', Icons.check_circle,
                () => _setStatus('ACCEPTED', 'Accept this appointment?', 'Appointment accepted'),
                filled: true),
            _button(
                'Reject appointment',
                Icons.cancel,
                () => _setStatus(
                    'REJECTED', 'Reject this appointment? A paid fee is refunded.', 'Appointment rejected'),
                danger: true),
          ],
          if (Session.isDoctor && status == 'ACCEPTED' && started)
            _button(
                'Mark as completed',
                Icons.task_alt,
                () => _setStatus('COMPLETED', 'Mark this consultation as completed? The chat will close.',
                    'Marked as completed')),
          if (Session.isDoctor && (status == 'ACCEPTED' || status == 'COMPLETED') && prescription == null)
            _button('Write prescription', Icons.edit_note, () => _open(docprescriptions(appointment: a))),
          if (active && !started)
            _button('Request reschedule', Icons.event_repeat, () async {
              final sent = await showRescheduleDialog(context, a);
              if (sent) _reload();
            }),
          if (Session.isPatient && active && !started)
            _button('Cancel appointment', Icons.event_busy, () async {
              if (!await confirm(
                  context, 'Cancel appointment', 'Cancel this appointment? A paid fee is refunded.')) {
                return;
              }
              await _run(() => ApiService.put('appointments/$_id/cancel'), 'Appointment cancelled');
            }, danger: true),
          if (Session.isPatient && status == 'COMPLETED' && !feedbackGiven)
            _button('Give feedback', Icons.star_rate, () => _open(feedback(appointment: a))),
          if (Session.isPatient && feedbackGiven)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text('You have given feedback for this appointment. Thank you!',
                  style: TextStyle(color: colors.secondaryText)),
            ),
          _button('Raise a complaint about this appointment', Icons.report_problem_outlined,
              () => _open(raisecomplain(appointmentPublicId: _id))),
        ],
      ],
    );
  }

  Widget _rescheduleRow(Map<String, dynamic> r) {
    // Only the OTHER person can answer a pending request
    final iRequested = (r['requestedBy'] == 'DOCTOR') == Session.isDoctor;
    final pending = r['status'] == 'PENDING';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text(
                '${formatDate(r['oldDate'])} ${formatTime(r['oldStartTime'])}  →  '
                '${formatDate(r['newDate'])} ${formatTime(r['newStartTime'])}',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            StatusChip(r['status']),
          ]),
          Text(
            'Asked by ${r['requestedBy'] == 'DOCTOR' ? 'doctor' : 'patient'}'
            '${(r['reason'] ?? '').toString().isEmpty ? '' : ': ${r['reason']}'}',
            style: const TextStyle(color: colors.secondaryText, fontSize: 12),
          ),
          if (pending && !iRequested)
            Row(children: [
              TextButton(
                onPressed: () => _run(
                    () => ApiService.put('reschedule-requests/${r['publicId']}', {'status': 'APPROVED'}),
                    'Reschedule approved. The appointment has the new time.'),
                child: const Text('Approve'),
              ),
              TextButton(
                onPressed: () => _run(
                    () => ApiService.put('reschedule-requests/${r['publicId']}', {'status': 'REJECTED'}),
                    'Reschedule rejected'),
                child: const Text('Reject', style: TextStyle(color: colors.error)),
              ),
            ]),
          if (pending && iRequested)
            const Text('Waiting for the other person to answer.', style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: colors.pink700),
          const SizedBox(width: 8),
          SizedBox(width: 120, child: Text(label, style: const TextStyle(color: colors.secondaryText))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  Widget _button(String label, IconData icon, VoidCallback onPressed, {bool filled = false, bool danger = false}) {
    final color = danger ? colors.error : colors.pink700;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: double.infinity,
        child: filled
            ? ElevatedButton.icon(
                onPressed: onPressed,
                icon: Icon(icon, size: 18),
                label: Text(label),
                style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white),
              )
            : OutlinedButton.icon(
                onPressed: onPressed,
                icon: Icon(icon, size: 18),
                label: Text(label),
                style: OutlinedButton.styleFrom(
                  foregroundColor: color,
                  side: BorderSide(color: color),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
      ),
    );
  }
}
