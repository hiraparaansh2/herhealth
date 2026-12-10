import 'package:flutter/material.dart';
import 'package:herhealth/patient/appointments.dart';

/// Opened from the profile menu: the same appointment list, with a back button.
class myappointments extends StatelessWidget {
  const myappointments({super.key});

  @override
  Widget build(BuildContext context) => const appointments(showBack: true);
}
