import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_error.dart';
import 'package:herhealth/services/appointment_api.dart';
import 'package:herhealth/services/models.dart';
import 'package:herhealth/widgets/common.dart';

/// Patient's appointments from the backend: Upcoming and Past tabs, with cancel.
class appointments extends StatefulWidget {
  /// true when opened from another screen (shows a back button).
  final bool showBack;
  const appointments({super.key, this.showBack = false});

  @override
  State<appointments> createState() => _appointmentsState();
}

class _appointmentsState extends State<appointments> {
  late Future<List<Appointment>> _future;

  @override
  void initState() {
    super.initState();
    _future = AppointmentApi.mine();
  }

  void _reload() => setState(() => _future = AppointmentApi.mine());

  Future<void> _cancel(Appointment a) async {
    final ok = await confirmDialog(context, 'Cancel appointment?',
        'Cancel your appointment with ${a.doctorName ?? 'the doctor'} on ${formatDate(a.date)} at ${a.time}?',
        confirmLabel: 'Cancel it');
    if (!ok || !mounted) return;
    try {
      await AppointmentApi.updateStatus(a.publicId, 'CANCELLED');
      if (!mounted) return;
      showSnack(context, 'Appointment cancelled.');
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
          backgroundColor: colors.pink400,
          foregroundColor: colors.white,
          automaticallyImplyLeading: widget.showBack,
          title: const Text('My Appointments'),
          bottom: const TabBar(
            labelColor: colors.white,
            unselectedLabelColor: colors.pink100,
            indicatorColor: colors.white,
            tabs: [
              Tab(text: 'Upcoming', icon: Icon(Icons.calendar_month)),
              Tab(text: 'Past', icon: Icon(Icons.history)),
            ],
          ),
        ),
        body: FutureBuilder<List<Appointment>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator(color: colors.pink500));
            }
            if (snap.hasError) {
              return ErrorState(message: apiErrorMessage(snap.error!), onRetry: _reload);
            }
            final all = snap.data!;
            final upcoming = all.where((a) => a.isUpcoming).toList()
              ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
            final past = all.where((a) => !a.isUpcoming).toList();
            return TabBarView(children: [
              _list(upcoming, 'No upcoming appointments.\nBook one from "Find Doctor".'),
              _list(past, 'No past appointments yet.'),
            ]);
          },
        ),
      ),
    );
  }

  Widget _list(List<Appointment> items, String emptyText) {
    return RefreshIndicator(
      onRefresh: () async {
        _reload();
        await _future.catchError((_) => <Appointment>[]);
      },
      child: items.isEmpty
          ? EmptyState(icon: Icons.event_busy, message: emptyText)
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final a = items[i];
                return AppointmentCard(
                  title: a.doctorName ?? 'Doctor',
                  subtitle: [a.doctorSpecialization, a.clinicName].whereType<String>().join(' · '),
                  status: a.status,
                  date: a.date,
                  time: a.time,
                  type: a.type,
                  reason: a.reason,
                  notes: a.doctorNotes,
                  fee: a.fee,
                  paymentStatus: a.paymentStatus,
                  actions: [
                    if (a.isActive)
                      TextButton.icon(
                        onPressed: () => _cancel(a),
                        icon: const Icon(Icons.close, color: colors.error),
                        label: const Text('Cancel', style: TextStyle(color: colors.error)),
                      ),
                  ],
                );
              },
            ),
    );
  }
}
