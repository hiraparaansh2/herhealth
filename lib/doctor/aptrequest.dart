import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_error.dart';
import 'package:herhealth/services/appointment_api.dart';
import 'package:herhealth/services/models.dart';
import 'package:herhealth/widgets/common.dart';

/// Doctor: new booking requests (status REQUESTED) to accept or decline.
class aptrequest extends StatefulWidget {
  const aptrequest({super.key});

  @override
  State<aptrequest> createState() => _aptrequestState();
}

class _aptrequestState extends State<aptrequest> {
  late Future<List<Appointment>> _future;
  final Set<String> _busy = {};

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Appointment>> _load() async {
    final list = await AppointmentApi.mine(status: 'REQUESTED');
    list.sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return list;
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _decide(Appointment a, String status) async {
    if (status == 'CANCELLED') {
      final ok = await confirmDialog(context, 'Decline request?',
          'Decline ${a.patientName ?? 'this patient'} on ${formatDate(a.date)} at ${a.time}?',
          confirmLabel: 'Decline');
      if (!ok || !mounted) return;
    }
    setState(() => _busy.add(a.publicId));
    try {
      await AppointmentApi.updateStatus(a.publicId, status);
      if (!mounted) return;
      showSnack(context, status == 'CONFIRMED' ? 'Appointment confirmed.' : 'Request declined.');
      _reload();
    } catch (e) {
      if (mounted) showSnack(context, apiErrorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _busy.remove(a.publicId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Appointment Requests'),
        backgroundColor: Colors.lightBlue,
        foregroundColor: colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _reload();
          await _future.catchError((_) => <Appointment>[]);
        },
        child: FutureBuilder<List<Appointment>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ErrorState(message: apiErrorMessage(snap.error!), onRetry: _reload);
            }
            final items = snap.data!;
            if (items.isEmpty) {
              return const EmptyState(icon: Icons.inbox, message: 'No pending requests.');
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final a = items[i];
                final busy = _busy.contains(a.publicId);
                return AppointmentCard(
                  title: a.patientName ?? 'Patient',
                  subtitle: a.patientPhone ?? '',
                  status: a.status,
                  date: a.date,
                  time: a.time,
                  type: a.type,
                  reason: a.reason,
                  fee: a.fee,
                  paymentStatus: a.paymentStatus,
                  actions: busy
                      ? const [SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2))]
                      : [
                          TextButton(
                            onPressed: () => _decide(a, 'CANCELLED'),
                            child: const Text('Decline', style: TextStyle(color: colors.error)),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () => _decide(a, 'CONFIRMED'),
                            style: FilledButton.styleFrom(backgroundColor: colors.success),
                            child: const Text('Accept'),
                          ),
                        ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
