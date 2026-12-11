import 'package:flutter/material.dart';
import 'package:herhealth/shared/reschedule_requests.dart';

/// Profile drawer: reschedule requests of the doctor's appointments (approve / reject).
class docrescheduleappointments extends StatelessWidget {
  const docrescheduleappointments({super.key});

  @override
  Widget build(BuildContext context) => const RescheduleRequestsScreen(showAppBar: false);
}
