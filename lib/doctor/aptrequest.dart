import 'package:flutter/material.dart';
import 'package:herhealth/shared/appointment_list.dart';

/// Appointment requests waiting for the doctor's answer (accept / reject inside the appointment).
class aptrequest extends StatelessWidget {
  const aptrequest({super.key});

  @override
  Widget build(BuildContext context) => const AppointmentListScreen(title: 'Appointment Requests', onlyStatus: 'PENDING');
}
