import 'package:flutter/material.dart';
import 'package:herhealth/shared/appointment_list.dart';

/// All appointments of the doctor (opened from the home screen).
class viewappointment extends StatelessWidget {
  const viewappointment({super.key});

  @override
  Widget build(BuildContext context) => const AppointmentListScreen(title: 'My Appointments');
}
