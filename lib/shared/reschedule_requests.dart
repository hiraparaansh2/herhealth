import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/services/session.dart';
import 'package:herhealth/shared/appointment_details.dart';
import 'package:herhealth/widgets/common.dart';

/// RESCHEDULE REQUESTS of my appointments (patient or doctor).
///
/// A request made by the OTHER person and still PENDING shows Approve / Reject.
/// When approved, the backend moves the appointment to the new slot (it checks again
/// that the slot is still free).
/// GET /api/reschedule-requests/my     PUT /api/reschedule-requests/{id} {status}
class RescheduleRequestsScreen extends StatefulWidget {
  final bool showAppBar;

  const RescheduleRequestsScreen({super.key, this.showAppBar = true});

  @override
  State<RescheduleRequestsScreen> createState() => _RescheduleRequestsScreenState();
}

class _RescheduleRequestsScreenState extends State<RescheduleRequestsScreen> {
  final GlobalKey<AsyncViewState<List>> _view = GlobalKey();

  Future<void> _decide(Map<String, dynamic> request, String status) async {
    final approve = status == 'APPROVED';
    final ok = await confirm(
      context,
      approve ? 'Approve new time?' : 'Reject request?',
      approve
          ? 'The appointment will move to ${formatDate(request['newDate'])} at ${formatTime(request['newStartTime'])}.'
          : 'The appointment stays on ${formatDate(request['oldDate'])} at ${formatTime(request['oldStartTime'])}.',
    );
    if (!ok) return;
    try {
      await ApiService.put('reschedule-requests/${request['publicId']}', {'status': status});
      if (mounted) showMessage(context, approve ? 'Request approved' : 'Request rejected');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final String myRole = Session.isDoctor ? 'DOCTOR' : 'USER';
    return Scaffold(
      backgroundColor: colors.background,
      appBar: widget.showAppBar ? AppBar(title: const Text('Reschedule Requests')) : null,
      body: AsyncView<List>(
        key: _view,
        load: () async => await ApiService.get('reschedule-requests/my') as List,
        builder: (context, list) {
          if (list.isEmpty) {
            return ListView(children: const [
              SizedBox(height: 120),
              EmptyView(icon: Icons.event_repeat, message: 'No reschedule requests.'),
            ]);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final r = Map<String, dynamic>.from(list[index]);
              final bool mine = r['requestedBy'] == myRole;
              final bool canDecide = !mine && r['status'] == 'PENDING';
              final String other = Session.isDoctor ? (r['userName'] ?? '') : 'Dr. ${r['doctorName']}';
              return AppCard(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => AppointmentDetailsScreen(appointmentPublicId: r['appointmentPublicId'])),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(other, style: const TextStyle(fontWeight: FontWeight.w700))),
                      StatusChip(r['status']),
                    ]),
                    const SizedBox(height: 4),
                    Text(mine ? 'Requested by you' : 'Requested by $other',
                        style: const TextStyle(fontSize: 12, color: colors.secondaryText)),
                    const SizedBox(height: 6),
                    Text('From: ${formatDate(r['oldDate'])} • ${formatTime(r['oldStartTime'])}'),
                    Text('To:      ${formatDate(r['newDate'])} • ${formatTime(r['newStartTime'])}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    if ((r['reason'] ?? '').toString().isNotEmpty) Text('Reason: ${r['reason']}'),
                    if (canDecide)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => _decide(r, 'REJECTED'),
                            child: const Text('Reject', style: TextStyle(color: colors.error)),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => _decide(r, 'APPROVED'),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: colors.success, foregroundColor: Colors.white),
                            child: const Text('Approve'),
                          ),
                        ],
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
