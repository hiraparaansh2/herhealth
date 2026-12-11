import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/shared/hospitals.dart';
import 'package:herhealth/widgets/common.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the phone dialer with [number] filled in (the user still presses "call").
Future<void> dial(BuildContext context, String number) async {
  final ok = await launchUrl(Uri(scheme: 'tel', path: number));
  if (!ok && context.mounted) showMessage(context, 'Could not open the dialer. Please call $number.', error: true);
}

/// EMERGENCY SUPPORT.
///
/// - One-tap dialing of India's emergency numbers.
/// - Call the emergency contact saved in the profile (GET /api/users/me -> emergencyContact).
/// - Find hospitals near the phone (NearbyHospitalsScreen).
///
/// The app does not replace emergency services; it only helps to reach them faster.
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  // National helplines of India
  static const List<Map<String, dynamic>> helplines = [
    {'name': 'Emergency (police, fire, ambulance)', 'number': '112', 'icon': Icons.emergency},
    {'name': 'Ambulance', 'number': '108', 'icon': Icons.local_hospital},
    {'name': 'Women helpline', 'number': '181', 'icon': Icons.woman},
    {'name': 'Women helpline (police)', 'number': '1091', 'icon': Icons.local_police},
    {'name': 'Mental health helpline (Tele MANAS)', 'number': '14416', 'icon': Icons.psychology},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Emergency Support'),
        backgroundColor: colors.error,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 64,
            child: ElevatedButton.icon(
              onPressed: () => dial(context, '112'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.call, size: 28),
              label: const Text('Call 112 now', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 16),
          _emergencyContact(),
          AppCard(
            onTap: () =>
                Navigator.push(context, MaterialPageRoute(builder: (_) => const NearbyHospitalsScreen())),
            child: const Row(children: [
              CircleAvatar(backgroundColor: colors.pink100, child: Icon(Icons.map_outlined, color: colors.pink700)),
              SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Nearby hospitals', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text('Find hospitals and clinics around you', style: TextStyle(color: colors.secondaryText)),
                ]),
              ),
              Icon(Icons.chevron_right),
            ]),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Helplines', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          for (final h in helplines)
            AppCard(
              onTap: () => dial(context, h['number']),
              child: Row(children: [
                Icon(h['icon'] as IconData, color: colors.error),
                const SizedBox(width: 12),
                Expanded(child: Text(h['name'])),
                Text(h['number'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                const Icon(Icons.call, color: colors.success),
              ]),
            ),
          const SizedBox(height: 8),
          const Text(
            'HerHealth consultations are booked in advance and are not for emergencies. '
            'If someone is in danger, call 112 or go to the nearest hospital.',
            style: TextStyle(fontSize: 12, color: colors.secondaryText),
          ),
        ],
      ),
    );
  }

  /// The contact saved on the profile screen, loaded fresh from the backend.
  Widget _emergencyContact() {
    return FutureBuilder<dynamic>(
      future: ApiService.get('users/me'),
      builder: (context, snapshot) {
        final String number = snapshot.hasData ? (snapshot.data['emergencyContact'] ?? '') : '';
        return AppCard(
          onTap: number.isEmpty ? null : () => dial(context, number),
          child: Row(children: [
            const CircleAvatar(
                backgroundColor: colors.pink100, child: Icon(Icons.family_restroom, color: colors.pink700)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('My emergency contact', style: TextStyle(fontWeight: FontWeight.w700)),
                Text(
                  number.isEmpty ? 'Not saved yet. Add it in Profile > Emergency contact number.' : number,
                  style: const TextStyle(color: colors.secondaryText),
                ),
              ]),
            ),
            if (number.isNotEmpty) const Icon(Icons.call, color: colors.success),
          ]),
        );
      },
    );
  }
}
