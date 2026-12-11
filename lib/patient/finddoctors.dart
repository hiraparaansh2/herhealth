import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';

class finddoctors extends StatefulWidget {
  const finddoctors({super.key});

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          "Find Doctors",
          style: TextStyle(fontSize: 20, color: Colors.black87, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Only Search Bar
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search by name or specialty...",
                prefixIcon: const Icon(Icons.search, color: colors.pink400),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: colors.pink400),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Categories Header
            if (!_isLoadingCategories && _categoriesList.isNotEmpty) ...[
              const Text(
                "Categories",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 12),
              
              // Horizontal Category Chips List
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categoriesList.length,
                  itemBuilder: (context, index) {
                    final category = _categoriesList[index];
                    final String catId = category['publicId'] ?? category['id'] ?? '';
                    final String catName = category['name'] ?? 'Unknown';
                    final bool isSelected = _selectedCategory == catId;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        label: Text(catName),
                        selected: isSelected,
                        onSelected: (bool selected) {
                          _onCategorySelected(catId);
                        },
                        selectedColor: colors.pink400.withValues(alpha: 0.2), // Light pink background
                        checkmarkColor: colors.pink400, // Pink checkmark
                        labelStyle: TextStyle(
                          color: isSelected ? colors.pink400 : Colors.black87, // Pink text when selected
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected ? colors.pink400 : Colors.grey.shade300,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ] else if (_isLoadingCategories) ...[
               // Loading Indicator for Categories
               const Center(child: CircularProgressIndicator(color: colors.pink400)),
            ],
          ],
        ),
      ),
    );
  }
}
