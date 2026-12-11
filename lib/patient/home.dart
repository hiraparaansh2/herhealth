import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/patient/appointments.dart';
import 'package:herhealth/patient/chatwithdoctor.dart';
import 'package:herhealth/patient/feedback.dart';
import 'package:herhealth/patient/finddoctors.dart';
import 'package:herhealth/patient/healthtips.dart';
import 'package:herhealth/patient/paymenthistory.dart';
import 'package:herhealth/patient/prescriptions.dart';
import 'package:herhealth/patient/raisecomplain.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/services/session.dart';
import 'package:herhealth/shared/appointment_list.dart';
import 'package:herhealth/shared/assistant.dart';
import 'package:herhealth/shared/emergency.dart';
import 'package:herhealth/shared/hospitals.dart';
import 'package:herhealth/shared/notifications_screen.dart';
import 'package:herhealth/shared/stories.dart';
import 'package:herhealth/widgets/common.dart';

/// PATIENT HOME (dashboard).
///
/// GET /api/dashboard/user gives the numbers and the next appointments.
/// Pull down to refresh.
class home extends StatefulWidget {
  const home({super.key});

  @override
  State<home> createState() => _homeState();
}

class _homeState extends State<home> {
  final GlobalKey<AsyncViewState<Map<String, dynamic>>> _view = GlobalKey();

  Future<Map<String, dynamic>> _load() async =>
      Map<String, dynamic>.from(await ApiService.get('dashboard/user'));

  /// Opens a screen and refreshes the dashboard when the user comes back.
  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.pink400,
        leading: const Icon(Icons.home, size: 30, color: colors.black),
        title: const Text('Home', style: TextStyle(fontSize: 24)),
        actions: [
          IconButton(
            tooltip: 'Emergency',
            icon: const Icon(Icons.emergency, color: colors.error),
            onPressed: () => _open(const EmergencyScreen()),
          ),
          const NotificationBell(),
        ],
      ),
      body: AsyncView<Map<String, dynamic>>(
        key: _view,
        load: _load,
        builder: (context, data) {
          final List next = data['nextAppointments'] ?? [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Hello ${data['name'] ?? Session.name}',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(children: [
                _StatBox(label: 'Upcoming', value: data['upcomingAppointments']),
                const SizedBox(width: 10),
                _StatBox(label: 'Completed', value: data['completedAppointments']),
                const SizedBox(width: 10),
                _StatBox(label: 'Total', value: data['totalAppointments']),
              ]),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Expanded(
                    child: Text('Upcoming appointments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  TextButton(
                    onPressed: () => _open(const appointments(showBack: true)),
                    child: const Text('View all', style: TextStyle(color: colors.pink700)),
                  ),
                ],
              ),
              if (next.isEmpty)
                AppCard(
                  onTap: () => _open(const finddoctors()),
                  child: const Row(children: [
                    Icon(Icons.event_available, color: colors.pink700),
                    SizedBox(width: 12),
                    Expanded(child: Text('No upcoming appointment. Tap to find a doctor and book one.')),
                  ]),
                ),
              for (final a in next)
                AppointmentCard(
                  appointment: Map<String, dynamic>.from(a),
                  onChanged: () => _view.currentState?.reload(),
                ),
              const SizedBox(height: 12),
              const Text('Quick Access', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                crossAxisSpacing: 11,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
                children: [
                  _tile('Find Doctor', Icons.person_search, const finddoctors()),
                  _tile('Appointments', Icons.calendar_month, const appointments(showBack: true)),
                  _tile('Prescriptions', Icons.description, const prescriptions()),
                  _tile('Payments', Icons.payment, const paymenthistory(showAppBar: true)),
                  _tile('Health Tips', Icons.health_and_safety, const healthtips()),
                  _tile('Feedback', Icons.feedback, const feedback()),
                ],
              ),
              const SizedBox(height: 20),
              const Text('Wellness & Support', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.85,
                children: [
                  _tile('Health Assistant', Icons.smart_toy_outlined, const AssistantScreen()),
                  _tile('Community Stories', Icons.forum_outlined, const CommunityStoriesScreen()),
                  _tile('Nearby Hospitals', Icons.local_hospital_outlined, const NearbyHospitalsScreen()),
                  _tile('Emergency', Icons.emergency, const EmergencyScreen(), color: colors.error),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _wideTile('Chat with Doctor', Icons.chat, const chatwithdoctor(showAppBar: true)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _wideTile('Raise complaint', Icons.report_problem_outlined, const raisecomplain()),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _tile(String title, IconData icon, Widget screen, {Color color = colors.pink300}) {
    return GestureDetector(
      onTap: () => _open(screen),
      child: Container(
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, height: 1.1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wideTile(String title, IconData icon, Widget screen) {
    return GestureDetector(
      onTap: () => _open(screen),
      child: Container(
        height: 85,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: colors.pink100, borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: colors.black),
            const SizedBox(width: 8),
            Flexible(
              child: Text(title,
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final dynamic value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: colors.pink100, borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Text('${value ?? 0}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}
