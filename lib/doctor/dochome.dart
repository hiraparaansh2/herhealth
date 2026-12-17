import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/doctor/addschedule.dart';
import 'package:herhealth/doctor/aptrequest.dart';
import 'package:herhealth/doctor/docfeedback.dart';
import 'package:herhealth/doctor/docprescriptions.dart';
import 'package:herhealth/doctor/docprofiledetails.dart';
import 'package:herhealth/doctor/patchats.dart';
import 'package:herhealth/doctor/viewappointment.dart';
import 'package:herhealth/doctor/viewpayment.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/services/session.dart';
import 'package:herhealth/patient/healthtips.dart';
import 'package:herhealth/shared/appointment_list.dart';
import 'package:herhealth/shared/assistant.dart';
import 'package:herhealth/shared/stories.dart';
import 'package:herhealth/shared/notifications_screen.dart';
import 'package:herhealth/widgets/common.dart';

/// DOCTOR HOME (dashboard).
///
/// GET /api/dashboard/doctor gives the numbers, the pending requests and the next appointments.
/// A new doctor first has to fill in the professional profile and wait for the admin to verify it;
/// until then patients cannot find or book the doctor.
class dochome extends StatefulWidget {
  const dochome({super.key});

  @override
  State<dochome> createState() => _dochomeState();
}

class _dochomeState extends State<dochome> {
  final GlobalKey<AsyncViewState<Map<String, dynamic>>> _view = GlobalKey();

  Future<Map<String, dynamic>> _load() async =>
      Map<String, dynamic>.from(await ApiService.get('dashboard/doctor'));

  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: colors.lightBlue,
        leading: const Icon(Icons.home, size: 30, color: colors.black),
        title: const Text('Home', style: TextStyle(fontSize: 24)),
        actions: const [NotificationBell()],
      ),
      body: AsyncView<Map<String, dynamic>>(
        key: _view,
        load: _load,
        builder: (context, data) {
          final bool profileCompleted = data['profileCompleted'] == true;
          final String verification = data['verificationStatus'] ?? 'PENDING';
          final List requests = data['recentPendingRequests'] ?? [];
          final List next = data['nextAppointments'] ?? [];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Hello, Dr. ${data['name'] ?? Session.name}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              if (!profileCompleted)
                _banner(
                  Icons.assignment_ind,
                  'Complete your doctor profile',
                  'Patients can find you only after you fill in your profile and the admin verifies it.',
                  action: 'Fill profile',
                  onTap: () => _open(const docprofiledetails(showAppBar: true)),
                )
              else if (verification == 'PENDING')
                _banner(Icons.hourglass_top, 'Waiting for admin verification',
                    'Your profile was sent to the admin. Upload your documents in Profile to speed this up.')
              else if (verification == 'REJECTED')
                _banner(Icons.error_outline, 'Profile rejected',
                    'The admin rejected your profile. Please correct your details or documents in Profile.'),
              Row(children: [
                _StatBox(label: 'Requests', value: '${data['pendingRequests'] ?? 0}'),
                const SizedBox(width: 10),
                _StatBox(label: 'Upcoming', value: '${data['upcomingAppointments'] ?? 0}'),
                const SizedBox(width: 10),
                _StatBox(label: 'Completed', value: '${data['completedAppointments'] ?? 0}'),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                _StatBox(label: 'Total earnings', value: money(data['totalEarnings'])),
                const SizedBox(width: 10),
                _StatBox(
                  label: '${data['totalFeedback'] ?? 0} reviews',
                  value: '★ ${((data['averageRating'] ?? 0) as num).toStringAsFixed(1)}',
                ),
              ]),
              const SizedBox(height: 20),
              const Text('Quick access', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                crossAxisSpacing: 11,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
                children: [
                  _tile('Requests', Icons.calendar_month, const aptrequest()),
                  _tile('Chats', Icons.chat_bubble_outline, const patchats()),
                  _tile('My schedule', Icons.calendar_today, const addschedule()),
                  _tile('Payments', Icons.account_balance_outlined, const viewpayment()),
                  _tile('Prescriptions', Icons.medication_outlined, const docprescriptions()),
                  _tile('Feedback', Icons.reviews_outlined, const docfeedback()),
                  _tile('Health Tips', Icons.health_and_safety, const healthtips()),
                  _tile('Community Stories', Icons.forum_outlined, const CommunityStoriesScreen()),
                  _tile('Health Assistant', Icons.smart_toy_outlined, const AssistantScreen()),
                ],
              ),
              const SizedBox(height: 20),
              if (requests.isNotEmpty) ...[
                const Text('New requests', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (final a in requests)
                  AppointmentCard(
                    appointment: Map<String, dynamic>.from(a),
                    onChanged: () => _view.currentState?.reload(),
                  ),
              ],
              Row(
                children: [
                  const Expanded(
                    child: Text('Next appointments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  TextButton(onPressed: () => _open(const viewappointment()), child: const Text('View all')),
                ],
              ),
              if (next.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('No upcoming appointments.', style: TextStyle(color: colors.secondaryText)),
                ),
              for (final a in next)
                AppointmentCard(
                  appointment: Map<String, dynamic>.from(a),
                  onChanged: () => _view.currentState?.reload(),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _banner(IconData icon, String title, String text, {String? action, VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.orange.shade800),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(text, style: const TextStyle(fontSize: 12)),
            ]),
          ),
          if (action != null) TextButton(onPressed: onTap, child: Text(action)),
        ],
      ),
    );
  }

  Widget _tile(String title, IconData icon, Widget screen) {
    return GestureDetector(
      onTap: () => _open(screen),
      child: Container(
        decoration: BoxDecoration(color: colors.lightBlue, borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, height: 1.1),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: colors.lightBlue50, borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}
