import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/services/session.dart';
import 'package:herhealth/shared/appointment_details.dart';
import 'package:herhealth/widgets/common.dart';

/// One appointment row: who, when, fee, appointment status, payment status, chat status.
class AppointmentCard extends StatelessWidget {
  final Map<String, dynamic> appointment;
  final VoidCallback? onChanged;

  const AppointmentCard({super.key, required this.appointment, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    // A patient sees the doctor's name, a doctor sees the patient's name
    final title = Session.isDoctor ? (a['userName'] ?? 'Patient') : 'Dr. ${a['doctorName'] ?? ''}';
    final subtitle = Session.isDoctor ? (a['reason'] ?? '') : (a['specialization'] ?? '');

    return AppCard(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AppointmentDetailsScreen(appointmentPublicId: a['publicId'])),
        );
        onChanged?.call();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
              StatusChip(a['status'] ?? ''),
            ],
          ),
          if (subtitle.toString().isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(subtitle,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: colors.secondaryText)),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 14, color: colors.pink700),
              const SizedBox(width: 6),
              Text(formatDate(a['date'])),
              const SizedBox(width: 14),
              const Icon(Icons.schedule, size: 14, color: colors.pink700),
              const SizedBox(width: 6),
              Text('${formatTime(a['startTime'])} - ${formatTime(a['endTime'])}'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(money(a['consultationFee']), style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              StatusChip(a['paymentStatus'] == null ? 'NOT PAID' : 'PAYMENT ${a['paymentStatus']}'),
              const Spacer(),
              Flexible(
                child: Text(chatLabel(a['consultationState']),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: colors.secondaryText)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Short text for the chat status of an appointment.
String chatLabel(dynamic state) {
  switch (state) {
    case 'PAYMENT_PENDING':
      return 'Chat locked: pay first';
    case 'AWAITING_DOCTOR':
      return 'Waiting for the doctor to accept';
    case 'WAITING':
      return 'Chat opens at the start time';
    case 'LIVE':
      return 'Chat is LIVE now';
    case 'ENDED':
      return 'Consultation ended';
    case 'CANCELLED':
      return 'No chat';
    default:
      return '';
  }
}

/// Upcoming / Past appointments of the logged-in patient or doctor.
/// GET /api/appointments/my?period=UPCOMING|PAST
/// [onlyStatus] (optional) keeps only one status, e.g. 'PENDING' for the doctor's requests.
class AppointmentListScreen extends StatefulWidget {
  final String title;
  final bool showBack;
  final bool showAppBar; // false inside the Profile menu, which already shows the title
  final String? onlyStatus;

  const AppointmentListScreen({
    super.key,
    this.title = 'Appointments',
    this.showBack = true,
    this.showAppBar = true,
    this.onlyStatus,
  });

  @override
  State<AppointmentListScreen> createState() => _AppointmentListScreenState();
}

class _AppointmentListScreenState extends State<AppointmentListScreen> {
  final GlobalKey<AsyncViewState<List>> _upcoming = GlobalKey();
  final GlobalKey<AsyncViewState<List>> _past = GlobalKey();

  Future<List> _load(String period) async {
    final List list = await ApiService.get('appointments/my?period=$period');
    if (widget.onlyStatus == null) return list;
    return list.where((a) => a['status'] == widget.onlyStatus).toList();
  }

  void _reloadAll() {
    _upcoming.currentState?.reload();
    _past.currentState?.reload();
  }

  Widget _list(GlobalKey<AsyncViewState<List>> key, String period, String emptyText) {
    return AsyncView<List>(
      key: key,
      load: () => _load(period),
      builder: (context, list) {
        if (list.isEmpty) {
          return ListView(children: [
            const SizedBox(height: 120),
            EmptyView(icon: Icons.event_note, message: emptyText),
          ]);
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (context, index) => AppointmentCard(
            appointment: Map<String, dynamic>.from(list[index]),
            onChanged: _reloadAll,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // The doctor's "requests" screen has a single list
    if (widget.onlyStatus != null) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: Text(widget.title), automaticallyImplyLeading: widget.showBack),
        body: _list(_upcoming, 'UPCOMING', 'Nothing here right now.'),
      );
    }

    const TabBar tabBar = TabBar(
      labelColor: colors.pink700,
      indicatorColor: colors.pink700,
      tabs: [Tab(text: 'Upcoming'), Tab(text: 'Past')],
    );
    final Widget tabs = _tabViews;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: widget.showAppBar
            ? AppBar(title: Text(widget.title), automaticallyImplyLeading: widget.showBack, bottom: tabBar)
            : null,
        body: widget.showAppBar ? tabs : Column(children: [tabBar, Expanded(child: tabs)]),
      ),
    );
  }

  Widget get _tabViews => TabBarView(
          children: [
            _list(_upcoming, 'UPCOMING', 'No upcoming appointments.'),
            _list(_past, 'PAST', 'No past appointments.'),
          ],
        );
}
