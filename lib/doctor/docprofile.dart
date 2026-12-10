import 'package:flutter/material.dart';
import 'package:herhealth/doctor/docaboutus.dart';
import 'package:herhealth/doctor/docappointmenthistory.dart';
import 'package:herhealth/doctor/doccontactus.dart';
import 'package:herhealth/doctor/docfaq.dart';
import 'package:herhealth/doctor/doclogout.dart';
import 'package:herhealth/doctor/docpaymenthistory.dart';
import 'package:herhealth/doctor/docprofiledetails.dart';
import 'package:herhealth/doctor/docrescheduleappointments.dart';
import 'package:herhealth/doctor/docviewcomplains.dart';
import 'package:herhealth/utils/shared_prefs_helper.dart'; // Import SharedPrefsHelper

class docprofile extends StatefulWidget {
  const docprofile({super.key});

  @override
  State<docprofile> createState() => _docprofileState();
}

class _docprofileState extends State<docprofile> {
  int selectedMenu = 1;
  String _doctorName = 'Loading...';
  String _doctorEmail = 'Loading...';

  @override
  void initState() {
    super.initState();
    _loadDoctorData();
  }

  Future<void> _loadDoctorData() async {
    String? name = await SharedPrefsHelper.getFullName();
    String? email = await SharedPrefsHelper.getEmail();
    
    if (mounted) {
      setState(() {
        _doctorName = name ?? 'Doctor Name';
        _doctorEmail = email ?? 'doctor@gmail.com';
      });
    }
  }

  final List<Map<String, dynamic>> menus = [
    {'title': 'Profile', 'icon': Icons.person, 'index': 1},
    {'title': 'Appointment History', 'icon': Icons.calendar_month, 'index': 2},
    {'title': 'Payment History', 'icon': Icons.payment_outlined, 'index': 3},
    {'title': 'Reschedule Appointments', 'icon': Icons.calendar_month, 'index': 4,},
    {'title': 'View Complains', 'icon': Icons.feedback, 'index': 5},
    {'title': 'About Us', 'icon': Icons.info, 'index': 6},
    {'title': 'Contact Us', 'icon': Icons.contact_mail, 'index': 7},
    {'title': 'FAQ', 'icon': Icons.question_mark, 'index': 8},
    {'title': 'Logout', 'icon': Icons.exit_to_app_outlined, 'index': 9},
  ];

  Widget openScreen(int index) {
    switch (index) {
      case 1:
        return const docprofiledetails();

      case 2:
        return const docappointmenthistory();

      case 3:
        return const docpaymenthistory();

      case 4:
        return const docrescheduleappointments();

      case 5:
        return const docviewcomplains();

      case 6:
        return const docaboutus();

      case 7:
        return const doccontactus();

      case 8:
        return const docfaq();

      case 9:
        return const doclogout();

      default:
        return const docprofiledetails();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(menus[selectedMenu - 1]['title'],style: TextStyle(fontSize: 20,color: Colors.lightBlue,fontWeight: FontWeight.bold),)),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.lightBlue),
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const CircleAvatar(
                    radius: 40,
                    child: Icon(Icons.person, size: 45),
                  ),
                  const SizedBox(width: 15),

                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _doctorName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 8),

                        Text(
                          _doctorEmail,
                          style: const TextStyle(fontSize: 13, color: Colors.white), // Reduced font size to 13
                          maxLines: 2, // Allowed to wrap to a second line
                          overflow: TextOverflow.visible, // Removed ellipsis to show full email
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            ...menus.map((menu) {
              final bool isSelected = selectedMenu == menu['index'];

              return ListTile(
                leading: Icon(
                  menu['icon'],
                  color: isSelected ? Colors.blue : Colors.grey,
                ),

                title: Text(
                  menu['title'],
                  style: TextStyle(
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected ? Colors.blue : Colors.black,
                  ),
                ),

                selected: isSelected,

                onTap: () {
                  Navigator.pop(context);

                  setState(() {
                    selectedMenu = menu['index'];
                  });
                },
              );
            }),
          ],
        ),
      ),

      body: openScreen(selectedMenu),
    );
  }
}


