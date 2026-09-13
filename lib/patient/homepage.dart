import 'package:flutter/material.dart';
import 'package:herhealth/patient/doctor.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/patient/appointments.dart';
import 'package:herhealth/patient/doctor.dart';
import 'package:herhealth/patient/home.dart';
import 'package:herhealth/patient/profile.dart';


class homepage extends StatefulWidget {
  const homepage({super.key});

  @override
  State<homepage> createState() => _homepageState();
}

class _homepageState extends State<homepage> {
  int selectedIndex = 0;

  final List<Widget> pages = const [
    home(),
    doctor(),
    appointments(),
    profile(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[selectedIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: colors.pink400,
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
            icon: Icon(Icons.person),
            label: "Doctor",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: "Appointment",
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