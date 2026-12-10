import 'package:flutter/material.dart';
import 'package:herhealth/patient/appointments.dart';
import 'package:intl/intl.dart';
import 'package:herhealth/services/api_service.dart'; // Import API Service

/// Opened from the profile menu: the same appointment list, with a back button.
class myappointments extends StatelessWidget {
  const myappointments({super.key});

  @override
  State<myappointments> createState() => _myappointmentsState();
}

class _myappointmentsState extends State<myappointments> {
  DateTime? _selectedFilterDate;
  bool _isLoading = true;
  
  List<dynamic> upcomingAppointments = [];
  List<dynamic> pastAppointments = [];

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final upcomingRes = await ApiService.getRequest('appointments/my?period=UPCOMING');
      final pastRes = await ApiService.getRequest('appointments/my?period=PAST');

      if (mounted) {
        setState(() {
          if (upcomingRes['success'] == true) {
            upcomingAppointments = upcomingRes['data'] is List ? upcomingRes['data'] : [];
          }
          if (pastRes['success'] == true) {
            pastAppointments = pastRes['data'] is List ? pastRes['data'] : [];
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching appointments: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load appointments: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _selectDateFilter(BuildContext context) async {
    // Determine which tab is currently active (0 = Upcoming, 1 = Past)
    final tabController = DefaultTabController.of(context);
    final bool isUpcomingTab = tabController.index == 0;
    
    final DateTime now = DateTime.now();
    // For 'Upcoming' tab: disable past dates (can't select dates before today)
    // For 'Past' tab: disable future dates (can't select dates after today)
    final DateTime firstDate = isUpcomingTab ? now : DateTime(2020);
    final DateTime lastDate = isUpcomingTab ? DateTime(2030) : now;

    // Ensure the initially shown date is within bounds
    DateTime initialDate = _selectedFilterDate ?? now;
    if (initialDate.isBefore(firstDate)) initialDate = firstDate;
    if (initialDate.isAfter(lastDate)) initialDate = lastDate;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: colors.pink500, // header background color
              onPrimary: Colors.white, // header text color
              onSurface: Colors.black, // body text color
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedFilterDate = picked;
      });
    }
  }

  void _clearDateFilter() {
    setState(() {
      _selectedFilterDate = null;
    });
  }

  Widget _buildAppointmentList(List<dynamic> appointments, bool isPast) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: colors.pink400));
    }

    // Filter appointments by selected date if present
    List<dynamic> filteredAppointments = appointments;
    if (_selectedFilterDate != null) {
      filteredAppointments = appointments.where((apt) {
        if (apt['date'] == null) return false;
        // Backend returns date as YYYY-MM-DD
        final aptDate = DateTime.tryParse(apt['date'].toString());
        if (aptDate == null) return false;
        return aptDate.year == _selectedFilterDate!.year &&
               aptDate.month == _selectedFilterDate!.month &&
               aptDate.day == _selectedFilterDate!.day;
      }).toList();
    }

    if (filteredAppointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 60, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              _selectedFilterDate != null 
                  ? "No appointments on this date." 
                  : (isPast ? "No past appointments found." : "No upcoming appointments."),
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredAppointments.length,
      itemBuilder: (context, index) {
        final apt = filteredAppointments[index];
        final String doctorName = apt['doctorName'] ?? 'Doctor Name';
        final String specialty = apt['specialization'] ?? 'Specialty';
        final String status = apt['status'] ?? 'PENDING';
        
        final String dateStr = apt['date'] ?? '';
        final String timeStr = apt['startTime'] ?? '';
        
        String formattedDate = dateStr;
        String formattedTime = timeStr;
        
        try {
          final dt = DateTime.parse(dateStr);
          formattedDate = DateFormat('MMM dd, yyyy').format(dt);
        } catch (_) {}

        try {
          // Time comes as HH:mm:ss
          final timeParts = timeStr.split(':');
          final timeDt = DateTime(2020, 1, 1, int.parse(timeParts[0]), int.parse(timeParts[1]));
          formattedTime = DateFormat('hh:mm a').format(timeDt);
        } catch (_) {}

        Color statusColor;
        if (status == 'CONFIRMED' || status == 'ACCEPTED' || status == 'COMPLETED') {
          statusColor = Colors.green;
        } else if (status == 'PENDING') {
          statusColor = Colors.orange;
        } else if (status == 'CANCELLED' || status == 'REJECTED') {
          statusColor = Colors.red;
        } else {
          statusColor = Colors.grey;
        }

        return Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_month, size: 18, color: colors.pink500),
                        const SizedBox(width: 6),
                        Text(
                          formattedDate,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: colors.pink700),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24, thickness: 1, color: Color(0xFFEEEEEE)),
                Row(
                  children: [
                    Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        color: colors.pink50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.medical_services_outlined, color: colors.pink500, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doctorName,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            specialty,
                            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.access_time_filled, color: Colors.black54, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            formattedTime,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                          ),
                        ],
                      ),
                      if (!isPast && status == 'ACCEPTED')
                        const Row(
                          children: [
                            Text(
                              "Chat",
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: colors.pink500),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.chat, size: 14, color: colors.pink500),
                          ],
                        )
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      initialIndex: 0,
      length: 2,
      child: Builder( // Added Builder to provide a TabController context to the AppBar
        builder: (context) {
          return Scaffold(
            backgroundColor: const Color(0xFFF8F9FA),
            appBar: AppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.white,
              elevation: 0.5,
              actions: [
                if (_selectedFilterDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear, color: Colors.red),
                    tooltip: "Clear Filter",
                    onPressed: _clearDateFilter,
                  ),
                IconButton(
                  icon: Icon(
                    Icons.calendar_month, 
                    size: 28, 
                    color: _selectedFilterDate != null ? colors.pink700 : colors.pink400
                  ),
                  tooltip: "Filter by Date",
                  onPressed: () => _selectDateFilter(context),
                ),
                const SizedBox(width: 8),
              ],
              bottom: TabBar(
                onTap: (index) {
                  // Clear filter automatically when switching tabs
                  if (_selectedFilterDate != null) {
                     _clearDateFilter();
                  }
                },
                labelColor: colors.pink700,
                unselectedLabelColor: Colors.grey,
                indicatorColor: colors.pink700,
                indicatorWeight: 3,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                tabs: const [
                  Tab(text: "Upcoming"),
                  Tab(text: "Past"),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _buildAppointmentList(upcomingAppointments, false),
                _buildAppointmentList(pastAppointments, true),
              ],
            ),
          );
        }
      ),
    );
  }
  Widget build(BuildContext context) => const appointments(showBack: true);
}
