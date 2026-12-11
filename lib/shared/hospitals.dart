import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/shared/emergency.dart' show dial;
import 'package:herhealth/widgets/common.dart';
import 'package:url_launcher/url_launcher.dart';

/// NEARBY HOSPITALS (OpenStreetMap data, free, no Google Maps key).
///
/// 1. The phone's location is read (the user is asked for permission).
/// 2. Only latitude and longitude go to our backend:
///        GET /api/hospitals/nearby?lat=..&lng=..&radiusKm=..
///    The backend asks OpenStreetMap's Overpass service and returns the nearest first.
/// 3. "Directions" opens the phone's own maps app (or OpenStreetMap in the browser).
///
/// The location is used for this search only. It is not saved anywhere.
class NearbyHospitalsScreen extends StatefulWidget {
  const NearbyHospitalsScreen({super.key});

  @override
  State<NearbyHospitalsScreen> createState() => _NearbyHospitalsScreenState();
}

class _NearbyHospitalsScreenState extends State<NearbyHospitalsScreen> {
  final GlobalKey<AsyncViewState<List>> _view = GlobalKey();
  int _radiusKm = 5;

  /// Asks for permission if needed and returns the current position.
  /// Throws a readable message when the location cannot be used.
  Future<Position> _position() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw ApiException('Location is switched off. Please turn on GPS / location and try again.');
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw ApiException('Location permission is needed to find hospitals near you. '
          'Please allow it in the settings and try again.');
    }
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 20)),
      );
    } catch (_) {
      throw ApiException('Could not get your location. Please try again.');
    }
  }

  Future<List> _load() async {
    final position = await _position();
    return await ApiService.get(
        'hospitals/nearby?lat=${position.latitude}&lng=${position.longitude}&radiusKm=$_radiusKm') as List;
  }

  Future<void> _directions(Map<String, dynamic> h) async {
    final lat = h['latitude'];
    final lng = h['longitude'];
    final label = Uri.encodeComponent(h['name'] ?? 'Hospital');
    // Phones: the geo: link opens the installed maps app. Web: OpenStreetMap.
    final Uri phone = Uri.parse('geo:$lat,$lng?q=$lat,$lng($label)');
    final Uri web = Uri.parse('https://www.openstreetmap.org/?mlat=$lat&mlon=$lng#map=17/$lat/$lng');
    if (!kIsWeb && await canLaunchUrl(phone)) {
      await launchUrl(phone);
    } else if (!await launchUrl(web, mode: LaunchMode.externalApplication) && mounted) {
      showMessage(context, 'Could not open the map.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Nearby Hospitals'),
        actions: [
          PopupMenuButton<int>(
            initialValue: _radiusKm,
            tooltip: 'Search distance',
            icon: const Icon(Icons.tune),
            onSelected: (km) {
              setState(() => _radiusKm = km);
              _view.currentState?.reload();
            },
            itemBuilder: (_) => [
              for (final km in [2, 5, 10, 20]) PopupMenuItem(value: km, child: Text('Within $km km')),
            ],
          ),
        ],
      ),
      body: AsyncView<List>(
        key: _view,
        load: _load,
        builder: (context, list) {
          if (list.isEmpty) {
            return ListView(children: [
              const SizedBox(height: 120),
              EmptyView(
                icon: Icons.local_hospital_outlined,
                message: 'No hospital found within $_radiusKm km.\nTry a bigger distance (top right).',
              ),
            ]);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length + 1,
            itemBuilder: (context, index) {
              if (index == list.length) {
                return const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text('Map data © OpenStreetMap contributors',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: colors.secondaryText)),
                );
              }
              final h = Map<String, dynamic>.from(list[index]);
              final String phone = (h['phone'] ?? '').toString();
              return AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(h['name'] ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      ),
                      Text('${h['distanceKm']} km', style: const TextStyle(color: colors.pink700, fontWeight: FontWeight.w700)),
                    ]),
                    Text(h['type'] ?? '', style: const TextStyle(fontSize: 12, color: colors.secondaryText)),
                    if ((h['address'] ?? '').toString().isNotEmpty) Text(h['address']),
                    const SizedBox(height: 6),
                    Row(children: [
                      OutlinedButton.icon(
                        onPressed: () => _directions(h),
                        icon: const Icon(Icons.directions, size: 18),
                        label: const Text('Directions'),
                      ),
                      const SizedBox(width: 8),
                      if (phone.isNotEmpty)
                        OutlinedButton.icon(
                          // some places list several numbers separated by ";"
                          onPressed: () => dial(context, phone.split(';').first.trim()),
                          icon: const Icon(Icons.call, size: 18),
                          label: const Text('Call'),
                        ),
                    ]),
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
