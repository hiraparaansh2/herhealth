import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/patient/aboutus.dart';
import 'package:herhealth/patient/chatwithdoctor.dart';
import 'package:herhealth/patient/contactus.dart';
import 'package:herhealth/patient/faq.dart';
import 'package:herhealth/patient/home.dart';
import 'package:herhealth/patient/logout.dart';
import 'package:herhealth/patient/myappointments.dart';
import 'package:herhealth/patient/paymenthistory.dart';
import 'package:herhealth/patient/prescriptions.dart';
import 'package:herhealth/patient/raisecomplain.dart';

class profile extends StatefulWidget {
  const profile({super.key});

  @override
  State<profile> createState() => _profileState();
}

class _profileState extends State<profile> {
  int selectedMenu = 1;

  final List<Map<String, dynamic>> menus = [
    {'title': 'Home', 'icon': Icons.home, 'index': 1},
    {'title': 'My Appointments', 'icon': Icons.calendar_month, 'index': 2},
    {'title': 'Payment History', 'icon': Icons.payment_outlined, 'index': 3},
    {'title': 'Prescriptions', 'icon': Icons.receipt_long, 'index': 4,},
    {'title': 'Chat With Doctor', 'icon': Icons.chat, 'index': 5},
    {'title': 'Raise complain', 'icon': Icons.report_problem, 'index': 6},
    {'title': 'Contact Us', 'icon': Icons.contact_mail, 'index': 7},
    {'title': 'About Us', 'icon': Icons.contact_support, 'index': 8},
    {'title': 'FAQ', 'icon': Icons.help_center, 'index': 9},
    {'title': 'Logout', 'icon': Icons.exit_to_app_outlined, 'index': 10},
  ];

  Widget openScreen(int index) {
    switch (index) {
      case 1:
        return const home();

      case 2:
        return const myappointments();

      case 3:
        return const paymenthistory();

      case 4:
        return const prescriptions();

      case 5:
        return const chatwithdoctor();

      case 6:
        return const raisecomplain();

      case 7:
        return const contactus();

      case 8:
         return const aboutus();

      case 9:
        return const faq();

      case 10:
        return const logout();

      default:
        return const home();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(menus[selectedMenu - 1]['title'])),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.pink),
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
                      children: const [
                        Text(
                          'Patient Name',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        SizedBox(height: 8),

                        Text(
                          'ansh@gmail.com',
                          style: TextStyle(fontSize: 14, color: Colors.white),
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
                  color: isSelected ? colors.pink400 : Colors.grey,
                ),

                title: Text(
                  menu['title'],
                  style: TextStyle(
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected ? colors.pink400 : Colors.black,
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


