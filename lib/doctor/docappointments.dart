import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/doctor/aptrequest.dart';
import 'package:herhealth/services/api_error.dart';
import 'package:herhealth/services/appointment_api.dart';
import 'package:herhealth/services/models.dart';
import 'package:herhealth/widgets/common.dart';

/// Doctor's appointments tab: Upcoming (confirmed) and History, with complete/cancel.
class docappointments extends StatefulWidget {
  const docappointments({super.key});

  @override
  State<docappointments> createState() => _docappointmentsState();
}

class _docappointmentsState extends State<docappointments> {
  late Future<List<Appointment>> _future;

  @override
  void initState() {
    super.initState();
    _future = AppointmentApi.mine();
  }

  void _reload() => setState(() => _future = AppointmentApi.mine());

  Future<void> _complete(Appointment a) async {
    // The dialog owns (and disposes) its text controller, so it is never disposed while the
    // dialog's closing animation still uses it.
    final notes = await showDialog<String>(
      context: context,
      builder: (_) => _CompleteDialog(initialNotes: a.doctorNotes ?? ''),
    );
    if (notes == null || !mounted) return;
    // An empty string clears earlier notes.
    await _update(a, 'COMPLETED', notes: notes, done: 'Marked as completed.');
  }

  Future<void> _cancel(Appointment a) async {
    final ok = await confirmDialog(context, 'Cancel appointment?',
        'Cancel ${a.patientName ?? 'this patient'} on ${formatDate(a.date)} at ${a.time}?',
        confirmLabel: 'Cancel it');
    if (ok && mounted) await _update(a, 'CANCELLED', done: 'Appointment cancelled.');
  }

  Future<void> _update(Appointment a, String status, {String? notes, required String done}) async {
    try {
      await AppointmentApi.updateStatus(a.publicId, status, doctorNotes: notes);
      if (!mounted) return;
      showSnack(context, done);
      _reload();
    } catch (e) {
      if (mounted) showSnack(context, apiErrorMessage(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          backgroundColor: Colors.lightBlue,
          foregroundColor: colors.white,
          automaticallyImplyLeading: false,
          title: const Text('Appointments'),
          actions: [
            IconButton(
              tooltip: 'Requests',
              icon: const Icon(Icons.inbox),
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const aptrequest()));
                if (mounted) _reload();
              },
            ),
          ],
          bottom: const TabBar(
            labelColor: colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: colors.white,
            tabs: [Tab(text: 'Upcoming'), Tab(text: 'History')],
          ),
        ),
        body: FutureBuilder<List<Appointment>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ErrorState(message: apiErrorMessage(snap.error!), onRetry: _reload);
            }
            final all = snap.data!;
            final pending = all.where((a) => a.status == 'REQUESTED').length;
            final upcoming = all.where((a) => a.status == 'CONFIRMED').toList()
              ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
            final history = all.where((a) => a.status == 'COMPLETED' || a.status == 'CANCELLED').toList();
            return Column(
              children: [
                if (pending > 0)
                  MaterialBanner(
                    content: Text('$pending new request${pending == 1 ? '' : 's'} waiting for you'),
                    leading: const Icon(Icons.notifications_active, color: Colors.orange),
                    actions: [
                      TextButton(
                        onPressed: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => const aptrequest()));
                          if (mounted) _reload();
                        },
                        child: const Text('Review'),
                      ),
                    ],
                  ),
                Expanded(
                  child: TabBarView(children: [
                    _list(upcoming, 'No confirmed appointments.', active: true),
                    _list(history, 'No past appointments.', active: false),
                  ]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _list(List<Appointment> items, String emptyText, {required bool active}) {
    return RefreshIndicator(
      onRefresh: () async {
        _reload();
        await _future.catchError((_) => <Appointment>[]);
      },
      child: items.isEmpty
          ? EmptyState(icon: Icons.event_available, message: emptyText)
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final a = items[i];
                return AppointmentCard(
                  title: a.patientName ?? 'Patient',
                  subtitle: a.patientPhone ?? '',
                  status: a.status,
                  date: a.date,
                  time: a.time,
                  type: a.type,
                  reason: a.reason,
                  notes: a.doctorNotes,
                  fee: a.fee,
                  paymentStatus: a.paymentStatus,
                  actions: active
                      ? [
                          TextButton(
                            onPressed: () => _cancel(a),
                            child: const Text('Cancel', style: TextStyle(color: colors.error)),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () => _complete(a),
                            style: FilledButton.styleFrom(backgroundColor: colors.success),
                            child: const Text('Complete'),
                          ),
                        ]
                      : const [],
                );
              },
            ),
    );
  }
}

/// "Mark as completed" dialog. Pops with the notes text (possibly empty, which clears the notes) or null.
class _CompleteDialog extends StatefulWidget {
  final String initialNotes;
  const _CompleteDialog({required this.initialNotes});

  @override
  State<_CompleteDialog> createState() => _CompleteDialogState();
}

class _CompleteDialogState extends State<_CompleteDialog> {
  late final TextEditingController _notes = TextEditingController(text: widget.initialNotes);

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Mark as completed'),
      content: TextField(
        controller: _notes,
        maxLines: 4,
        maxLength: 1000,
        decoration: const InputDecoration(labelText: 'Notes for the patient (optional)', border: OutlineInputBorder()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back')),
        FilledButton(onPressed: () => Navigator.pop(context, _notes.text), child: const Text('Complete')),
      ],
    );
  }
}
