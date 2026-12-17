import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/shared/emergency.dart' show dial;
import 'package:herhealth/widgets/common.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

/// NEARBY HOSPITALS (OpenStreetMap, free, no Google Maps key and no billing).
///
/// 1. The phone's location is read (the user is asked for permission).
/// 2. Only latitude and longitude go to our backend:
///        GET /api/hospitals/nearby?lat=..&lng=..&radiusKm=..
///    The backend asks OpenStreetMap (Overpass, then Nominatim) and returns real
///    places, the nearest first. When no map source answers, an error is shown.
///    Places are NEVER invented.
/// 3. The map shows "you" (blue) and every hospital (red). The map pictures come from
///    OpenStreetMap's free tile server.
/// 4. "Directions" opens the phone's own maps app (or OpenStreetMap in the browser).
///
/// The location is used for this search only. It is not saved anywhere.
class NearbyHospitalsScreen extends StatefulWidget {
  const NearbyHospitalsScreen({super.key});

  @override
  State<NearbyHospitalsScreen> createState() => _NearbyHospitalsScreenState();
}

/// Why the location could not be read. Each one gets its own message and button.
enum _LocationProblem { gpsOff, denied, deniedForever, timeout }

class _LocationFailure implements Exception {
  final _LocationProblem problem;
  _LocationFailure(this.problem);
}

class _NearbyHospitalsScreenState extends State<NearbyHospitalsScreen> {
  final MapController _map = MapController();
  int _radiusKm = 5;

  bool _loading = true;
  _LocationProblem? _locationProblem; // set when the location could not be read
  String? _serverError; // set when the location is known but the hospital search failed
  LatLng? _me;
  List<Map<String, dynamic>> _hospitals = [];
  int? _selected; // index of the hospital tapped on the map or in the list

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Asks for permission if needed and returns the current position.
  Future<Position> _position() async {
    // 1. Is GPS / location switched on?
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw _LocationFailure(_LocationProblem.gpsOff);
    }
    // 2. Did the user allow this app to use it? Ask when not decided yet.
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw _LocationFailure(_LocationProblem.deniedForever);
    }
    if (permission == LocationPermission.denied) {
      throw _LocationFailure(_LocationProblem.denied);
    }
    // 3. Read the position. Indoors a GPS fix can take long, so there is a time limit
    //    and then a second, less exact try (mobile network / Wi-Fi position).
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 15)),
      );
    } on PermissionDeniedException {
      throw _LocationFailure(_LocationProblem.denied);
    } on LocationServiceDisabledException {
      throw _LocationFailure(_LocationProblem.gpsOff);
    } catch (_) {
      // timeout or no fix: continue below
    }
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 15)),
      );
    } catch (_) {
      // 4. Last help: the position the phone knew a moment ago (not available in a browser)
      if (!kIsWeb) {
        try {
          final Position? last = await Geolocator.getLastKnownPosition();
          if (last != null) return last;
        } catch (_) {}
      }
      throw _LocationFailure(_LocationProblem.timeout);
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _locationProblem = null;
      _serverError = null;
      _selected = null;
    });

    // Step 1: where is the user?
    try {
      final Position position = await _position();
      _me = LatLng(position.latitude, position.longitude);
    } on _LocationFailure catch (e) {
      if (mounted) {
        setState(() {
          _locationProblem = e.problem;
          _loading = false;
        });
      }
      return;
    } catch (_) {
      if (mounted) {
        setState(() {
          _locationProblem = _LocationProblem.timeout;
          _loading = false;
        });
      }
      return;
    }

    // Step 2: ask our backend for the real hospitals around that point
    try {
      final List list =
          await ApiService.get('hospitals/nearby?lat=${_me!.latitude}&lng=${_me!.longitude}&radiusKm=$_radiusKm') as List;
      _hospitals = [for (final h in list) Map<String, dynamic>.from(h)];
    } on ApiException catch (e) {
      _hospitals = [];
      _serverError = e.message;
    } catch (_) {
      _hospitals = [];
      _serverError = 'Could not load the hospitals. Please try again.';
    }
    if (!mounted) return;
    setState(() => _loading = false);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showEverything());
  }

  /// Zooms the map so that the user and all hospitals are visible.
  void _showEverything() {
    if (!mounted || _me == null) return;
    try {
      if (_hospitals.isEmpty) {
        _map.move(_me!, 14);
      } else {
        _map.fitCamera(CameraFit.coordinates(
          coordinates: [_me!, for (final h in _hospitals) _point(h)],
          padding: const EdgeInsets.all(40),
          maxZoom: 16,
        ));
      }
    } catch (_) {
      // the map is not on the screen yet
    }
  }

  LatLng _point(Map<String, dynamic> h) =>
      LatLng((h['latitude'] as num).toDouble(), (h['longitude'] as num).toDouble());

  void _select(int index) {
    setState(() => _selected = index);
    try {
      _map.move(_point(_hospitals[index]), 16);
    } catch (_) {}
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
          IconButton(onPressed: _loading ? null : _load, tooltip: 'Search again', icon: const Icon(Icons.refresh)),
          PopupMenuButton<int>(
            initialValue: _radiusKm,
            tooltip: 'Search distance',
            icon: const Icon(Icons.tune),
            onSelected: (km) {
              _radiusKm = km;
              _load();
            },
            itemBuilder: (_) => [
              for (final km in [2, 5, 10, 20]) PopupMenuItem(value: km, child: Text('Within $km km')),
            ],
          ),
        ],
      ),
      body: _loading
          ? const LoadingView()
          : _locationProblem != null
              ? _locationHelp(_locationProblem!)
              : _content(),
    );
  }

  /// Shown when the location could not be read: what is wrong and how to fix it.
  Widget _locationHelp(_LocationProblem problem) {
    final String title;
    final String text;
    String? settingsLabel;
    Future<bool> Function()? openSettings;
    switch (problem) {
      case _LocationProblem.gpsOff:
        title = 'Location is switched off';
        text = 'Turn on GPS / location on your phone, then tap "Try again".';
        settingsLabel = 'Open location settings';
        openSettings = Geolocator.openLocationSettings;
      case _LocationProblem.denied:
        title = 'Location permission is needed';
        text = 'HerHealth uses your location only to find hospitals near you. It is not saved. '
            'Tap "Try again" and choose "Allow".';
      case _LocationProblem.deniedForever:
        title = 'Location permission is blocked';
        text = kIsWeb
            ? 'Allow "Location" for this site in your browser (the lock icon next to the address), '
                'then tap "Try again".'
            : 'Open the app settings, allow "Location" for HerHealth, then come back and tap "Try again".';
        settingsLabel = 'Open app settings';
        openSettings = Geolocator.openAppSettings;
      case _LocationProblem.timeout:
        title = 'Could not find your location';
        text = 'The phone did not get a position in time. Check that GPS / location is on, '
            'go near a window or outdoors, and tap "Try again".';
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_off_outlined, size: 56, color: colors.pink300),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: colors.secondaryText)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
            if (!kIsWeb && openSettings != null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: openSettings,
                icon: const Icon(Icons.settings_outlined),
                label: Text(settingsLabel!),
              ),
            ],
            const SizedBox(height: 16),
            const Text('In an emergency call 112 (or 108 for an ambulance).',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: colors.secondaryText)),
          ],
        ),
      ),
    );
  }

  /// The map on top and the list under it.
  Widget _content() {
    return RefreshIndicator(
      color: colors.pink700,
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(height: 280, child: _mapView()),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 4, bottom: 10),
            child: Text('Map data © OpenStreetMap contributors',
                textAlign: TextAlign.right, style: TextStyle(fontSize: 11, color: colors.secondaryText)),
          ),
          if (_serverError != null)
            ErrorView(message: _serverError!, onRetry: _load)
          else if (_hospitals.isEmpty)
            EmptyView(
              icon: Icons.local_hospital_outlined,
              message: 'No hospital found within $_radiusKm km.\nTry a bigger distance (top right).',
            )
          else ...[
            Text('${_hospitals.length} found within $_radiusKm km, nearest first',
                style: const TextStyle(fontSize: 12, color: colors.secondaryText)),
            const SizedBox(height: 6),
            for (int i = 0; i < _hospitals.length; i++) _hospitalCard(i),
          ],
        ],
      ),
    );
  }

  Widget _mapView() {
    return FlutterMap(
      mapController: _map,
      options: MapOptions(initialCenter: _me!, initialZoom: 14, minZoom: 3, maxZoom: 18),
      children: [
        // Free OpenStreetMap pictures. Their rules ask every app to say who it is.
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.herhealth',
          maxZoom: 19,
        ),
        MarkerLayer(markers: [
          for (int i = 0; i < _hospitals.length; i++)
            Marker(
              point: _point(_hospitals[i]),
              width: 40,
              height: 40,
              alignment: Alignment.topCenter, // the tip of the pin is on the place
              child: GestureDetector(
                onTap: () {
                  setState(() => _selected = i);
                  showMessage(context, '${_hospitals[i]['name']} - ${_hospitals[i]['distanceKm']} km');
                },
                child: Icon(Icons.location_on, size: 40, color: i == _selected ? colors.darkPink : colors.error),
              ),
            ),
          Marker(
            point: _me!,
            width: 22,
            height: 22,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
              ),
            ),
          ),
        ]),
        Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: FloatingActionButton.small(
              heroTag: 'hospitals-my-location',
              backgroundColor: Colors.white,
              foregroundColor: Colors.blue,
              tooltip: 'Show everything',
              onPressed: () {
                setState(() => _selected = null);
                _showEverything();
              },
              child: const Icon(Icons.my_location),
            ),
          ),
        ),
      ],
    );
  }

  Widget _hospitalCard(int index) {
    final Map<String, dynamic> h = _hospitals[index];
    final String phone = (h['phone'] ?? '').toString();
    return AppCard(
      onTap: () => _select(index), // shows the place on the map
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.location_on, size: 18, color: index == _selected ? colors.darkPink : colors.error),
            const SizedBox(width: 4),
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
  }
}
