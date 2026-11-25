import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';

class myappointments extends StatefulWidget {
  const myappointments({super.key});

  @override
  State<myappointments> createState() => _myappointmentsState();
}

class _myappointmentsState extends State<myappointments> {
  DateTime? _selectedFilterDate;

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

  Widget _buildEmptyState(bool isPast) {
    return Center(
      child: Text(
        isPast ? "Past" : "Upcoming",
        style: TextStyle(
          fontSize: 30,
          color: isPast ? Colors.black : Colors.black87,
        ),
      ),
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
                _buildEmptyState(false),
                _buildEmptyState(true),
              ],
            ),
          );
        }
      ),
    );
  }
}
