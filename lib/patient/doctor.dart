import 'package:flutter/material.dart';
import 'package:herhealth/patient/finddoctors.dart';

/// "Doctor" tab of the patient home: the doctor search list, without a back button.
class doctor extends StatelessWidget {
  const doctor({super.key});

  @override
  Widget build(BuildContext context) => const finddoctors(showBack: false);
}
