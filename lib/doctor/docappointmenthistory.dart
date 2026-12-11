import 'package:flutter/material.dart';
import 'package:herhealth/shared/appointment_list.dart';

/// Profile drawer: upcoming and past appointments of the doctor.
class docappointmenthistory extends StatelessWidget {
  const docappointmenthistory({super.key});

  @override
  Widget build(BuildContext context) => const AppointmentListScreen(title: 'Appointment History', showBack: false);
}
