import 'package:flutter/material.dart';
import 'package:herhealth/shared/appointment_list.dart';

/// Patient "Appointment" tab in the bottom bar: upcoming and past appointments.
/// The list itself is shared with the doctor side (shared/appointment_list.dart).
class appointments extends StatelessWidget {
  final bool showBack;

  const appointments({super.key, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(title: 'My Appointments', showBack: showBack);
  }
}
