import 'package:flutter/material.dart';
import 'package:herhealth/shared/appointment_list.dart';

/// "My Appointments" entry of the patient's profile drawer.
/// It is shown inside the drawer screen, which already has an app bar with the menu button.
class myappointments extends StatelessWidget {
  const myappointments({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppointmentListScreen(title: 'My Appointments', showBack: false);
  }
}
