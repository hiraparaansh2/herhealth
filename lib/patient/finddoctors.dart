import 'dart:async';

import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/patient/doctordetails.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/widgets/common.dart';

/// FIND A DOCTOR: choose a health category and/or search by name.
/// Only doctors verified by the admin are returned by the backend.
///
/// GET /api/categories
/// GET /api/doctors?query=...&categoryPublicId=...
class finddoctors extends StatefulWidget {
  final bool showBack;
  final String? initialCategoryId;

  const finddoctors({super.key, this.showBack = true, this.initialCategoryId});

  @override
  State<finddoctors> createState() => _finddoctorsState();
}

class _finddoctorsState extends State<finddoctors> {
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;

  List _categories = [];
  List _doctors = [];
  String? _categoryId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.initialCategoryId;
    _loadCategories();
    _loadDoctors();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final List list = await ApiService.get('categories');
      if (mounted) setState(() => _categories = list);
    } on ApiException {
      // the doctor list shows the error
    }
  }

  Future<void> _loadDoctors() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final params = <String>[
        if (_search.text.trim().isNotEmpty) 'query=${Uri.encodeQueryComponent(_search.text.trim())}',
        if (_categoryId != null) 'categoryPublicId=$_categoryId',
      ];
      final List list = await ApiService.get('doctors${params.isEmpty ? '' : '?${params.join('&')}'}');
      // The backend uses the search text OR the category. When both are set, apply the category here too.
      _doctors = _categoryId == null
          ? list
          : list.where((d) => (d['categories'] as List).any((c) => c['publicId'] == _categoryId)).toList();
    } on ApiException catch (e) {
      _error = e.message;
    }
    if (mounted) setState(() => _loading = false);
  }

  // Wait until the user stops typing before searching
  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _loadDoctors);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Find Doctor'), automaticallyImplyLeading: widget.showBack),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search by doctor name or specialization',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: colors.pink100),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: colors.pink100),
                ),
              ),
            ),
          ),
          if (_categories.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _chip('All', null),
                  for (final c in _categories) _chip(c['name'], c['publicId']),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Expanded(child: _list()),
        ],
      ),
    );
  }

  Widget _chip(String label, String? id) {
    final selected = _categoryId == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: colors.pink200,
        backgroundColor: Colors.white,
        onSelected: (_) {
          setState(() => _categoryId = id);
          _loadDoctors();
        },
      ),
    );
  }

  Widget _list() {
    if (_loading) return const LoadingView();
    if (_error != null) return ErrorView(message: _error!, onRetry: _loadDoctors);
    if (_doctors.isEmpty) {
      return const EmptyView(
        icon: Icons.person_search,
        message: 'No verified doctors found.\nTry another category or search text.',
      );
    }
    return RefreshIndicator(
      color: colors.pink700,
      onRefresh: _loadDoctors,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _doctors.length,
        itemBuilder: (context, index) => DoctorCard(doctor: Map<String, dynamic>.from(_doctors[index])),
      ),
    );
  }
}

/// One doctor in the list.
class DoctorCard extends StatelessWidget {
  final Map<String, dynamic> doctor;

  const DoctorCard({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    final d = doctor;
    final rating = (d['averageRating'] ?? 0).toDouble();
    return AppCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DoctorDetailsScreen(doctorPublicId: d['publicId'])),
      ),
      child: Row(
        children: [
          DoctorAvatar(imageUrl: d['profileImageUrl'], radius: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Flexible(
                    child: Text('Dr. ${d['name']}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.verified, size: 16, color: colors.success),
                ]),
                Text(d['specialization'] ?? '', style: const TextStyle(color: colors.secondaryText)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.star, size: 14, color: Colors.amber),
                  Text(' ${rating.toStringAsFixed(1)} (${d['totalFeedback'] ?? 0})', style: const TextStyle(fontSize: 12)),
                  const SizedBox(width: 10),
                  Text('${d['experienceYears'] ?? 0} yrs exp', style: const TextStyle(fontSize: 12)),
                ]),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(money(d['consultationFee']), style: const TextStyle(fontWeight: FontWeight.w700, color: colors.pink700)),
              const Text('per slot', style: TextStyle(fontSize: 11, color: colors.secondaryText)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Doctor photo, or a default icon when there is none.
class DoctorAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;

  const DoctorAvatar({super.key, this.imageUrl, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;
    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.pink100,
      // Uploaded files need the login header, so use AuthImage for them
      child: hasImage
          ? ClipOval(child: AuthImage(path: imageUrl!, size: radius * 2))
          : Icon(Icons.person, color: colors.pink700, size: radius),
    );
  }
}

/// Shows an image stored on our backend (GET /api/files/... needs the login token).
class AuthImage extends StatelessWidget {
  final String path;
  final double size;

  const AuthImage({super.key, required this.path, required this.size});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, String>>(
      future: ApiService.authHeaders(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return SizedBox(width: size, height: size);
        return Image.network(
          ApiService.fileUrl(path),
          headers: snapshot.data,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Icon(Icons.person, color: colors.pink700, size: size / 2),
        );
      },
    );
  }
}
