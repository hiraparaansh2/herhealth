import 'dart:async';

import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/patient/bookappointment.dart';
import 'package:herhealth/services/api_error.dart';
import 'package:herhealth/services/category_api.dart';
import 'package:herhealth/services/doctor_api.dart';
import 'package:herhealth/services/models.dart';
import 'package:herhealth/widgets/common.dart';

/// Lists available doctors from the backend; tap one to book an appointment.
class finddoctors extends StatefulWidget {
  /// false when used as a bottom-navigation tab (no back button).
  final bool showBack;
  const finddoctors({super.key, this.showBack = true});

  @override
  State<finddoctors> createState() => _finddoctorsState();
}

class _finddoctorsState extends State<finddoctors> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _categoriesList = [];
  bool _isLoadingCategories = true;
  String? _selectedCategory; // Holds the selected category ID

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    setState(() {
      _isLoadingCategories = true;
    });

    try {
      // Calls GET http://10.0.2.2:9090/api/categories
      final response = await ApiService.getRequest('categories');
      
      if (mounted) {
        setState(() {
          if (response != null && response['success'] == true && response['data'] != null) {
            _categoriesList = response['data'] is List ? response['data'] : [];
          } else {
            _categoriesList = [];
          }
          _isLoadingCategories = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching categories: $e");
      if (mounted) {
        setState(() {
          _categoriesList = [];
          _isLoadingCategories = false;
        });
      }
    }
  }

  void _onCategorySelected(String? categoryId) {
    setState(() {
      // Toggle off if clicking the already selected category
      _selectedCategory = (_selectedCategory == categoryId) ? null : categoryId;
    });
    // You can call _fetchDoctors() here when you implement the doctor list again
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Replaced by the admin-managed list from the backend once it loads.
  List<String> _categories = const ['Gynecologist', 'Obstetrician', 'Endocrinologist', 'Fertility Specialist'];

  final _searchController = TextEditingController();
  Timer? _debounce;
  String? _category;
  late Future<List<Doctor>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
    CategoryApi.activeNames().then((names) {
      if (mounted && names.isNotEmpty) setState(() => _categories = names);
    }).catchError((_) {});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Doctor>> _load() => DoctorApi.search(specialization: _category ?? _searchController.text);

  void _reload() => setState(() => _future = _load());

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() {
        _category = null;
        _future = _load();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      backgroundColor: colors.background,
      appBar: AppBar(
        automaticallyImplyLeading: widget.showBack,
        backgroundColor: colors.pink400,
        foregroundColor: colors.white,
        title: const Text('Find a Doctor'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Search by specialization',
              leading: const Icon(Icons.search),
              onChanged: _onSearchChanged,
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: _categories.map((c) {
                final selected = _category == c;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: selected,
                    selectedColor: colors.pink200,
                    onSelected: (on) {
                      _searchController.clear();
                      setState(() {
                        _category = on ? c : null;
                        _future = _load();
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                _reload();
                await _future.catchError((_) => <Doctor>[]);
              },
              child: FutureBuilder<List<Doctor>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator(color: colors.pink500));
                  }
                  if (snap.hasError) {
                    return ErrorState(message: apiErrorMessage(snap.error!), onRetry: _reload);
                  }
                  final doctors = snap.data!;
                  if (doctors.isEmpty) {
                    return const EmptyState(icon: Icons.person_search, message: 'No doctors found.');
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: doctors.length,
                    itemBuilder: (context, i) => _DoctorCard(doctor: doctors[i]),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  final Doctor doctor;
  const _DoctorCard({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: colors.pink100,
                  child: Icon(Icons.person, size: 32, color: colors.pink700),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doctor.name ?? 'Doctor', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      Text(doctor.specialization, style: const TextStyle(color: colors.pink700)),
                      if (doctor.qualification != null)
                        Text(doctor.qualification!, style: const TextStyle(color: colors.secondaryText, fontSize: 12)),
                    ],
                  ),
                ),
                if (doctor.rating != null)
                  Row(children: [
                    const Icon(Icons.star, color: Colors.amber, size: 18),
                    Text(doctor.rating!.toStringAsFixed(1)),
                  ]),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 14, runSpacing: 4, children: [
              if (doctor.experienceYears != null) Text('${doctor.experienceYears} yrs experience'),
              if (doctor.city != null) Text('📍 ${doctor.city}'),
              Text('Fee: ${formatMoney(doctor.consultationFee)}'),
            ]),
            if (doctor.clinicName != null) ...[
              const SizedBox(height: 4),
              Text(doctor.clinicName!, style: const TextStyle(color: colors.secondaryText)),
            ],
            if (doctor.bio != null) ...[
              const SizedBox(height: 4),
              Text(doctor.bio!, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: colors.pink500),
                icon: const Icon(Icons.calendar_month),
                label: const Text('Book appointment'),
                onPressed: () async {
                  final booked = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(builder: (_) => BookAppointmentScreen(doctor: doctor)),
                  );
                  if (booked == true && context.mounted) {
                    showSnack(context, 'Appointment requested. You will see it under My Appointments.');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
