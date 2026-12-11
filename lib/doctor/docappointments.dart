import 'package:flutter/material.dart';
import 'package:herhealth/shared/appointment_list.dart';

/// Bottom tab: upcoming and past appointments of the doctor.
class docappointments extends StatelessWidget {
  const docappointments({super.key});

  @override
  Widget build(BuildContext context) => const AppointmentListScreen(title: 'Appointments', showBack: false);
}
