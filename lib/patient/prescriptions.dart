import 'package:flutter/material.dart';
import 'package:herhealth/shared/prescription_view.dart';

/// Prescriptions the patient received from doctors (shared/prescription_view.dart).
class prescriptions extends StatelessWidget {
  final bool showBack;

  const prescriptions({super.key, this.showBack = true});

  @override
  Widget build(BuildContext context) {
    return PrescriptionListScreen(showBack: showBack);
  }
}
