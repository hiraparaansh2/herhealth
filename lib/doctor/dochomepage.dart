import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/doctor/docappointments.dart';
import 'package:herhealth/doctor/dochome.dart';
import 'package:herhealth/doctor/docpatients.dart';
import 'package:herhealth/doctor/docprofile.dart';



class dochomepage extends StatefulWidget {
  const dochomepage({super.key});

  @override
  State<dochomepage> createState() => dochomepagestate();
}

class dochomepagestate extends State<dochomepage> {
  int selectedindex = 0;

  final List<Widget> pages = [
    dochome(),
    docappointments(),
    docpatients(),
    docprofile(),
  ];

  @override
  Widget build(BuildContext context) {
    // Back on Appointment / Patient / Profile returns to Home; back on Home leaves the app.
    return PopScope(
      canPop: selectedindex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) setState(() => selectedindex = 0);
      },
      child: Scaffold(
      body: IndexedStack(
        index: selectedindex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedindex,
        selectedItemColor: colors.lightBlue400,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            selectedindex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: 'Appointment',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_pin_outlined),
            label: 'Patient',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
      ),
    );
  }
}