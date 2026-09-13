import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/doctor/docappointments.dart';
import 'package:herhealth/doctor/dochome.dart';
import 'package:herhealth/doctor/docpatients.dart';
import 'package:herhealth/doctor/docprofile.dart';

class dochomepage extends StatefulWidget {
  const dochomepage({super.key});

  @override
  State<dochomepage> createState() => _dochomepageState();
}

class _dochomepageState extends State<dochomepage> {
  int selectedIndex = 0;

  final List<Widget> pages = const [
    dochome(),
    docappointments(),
    docpatients(),
    docprofile(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack preserves state across bottom tabs cleanly
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: colors.lightBlue,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: "Appointments",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_pin_outlined),
            label: "Patient",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}