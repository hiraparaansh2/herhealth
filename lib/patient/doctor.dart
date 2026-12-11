import 'package:flutter/material.dart';
import 'package:herhealth/patient/finddoctors.dart';

/// Patient "Doctor" tab in the bottom bar: the same doctor search as "Find Doctor".
class doctor extends StatelessWidget {
  const doctor({super.key});

  @override
  Widget build(BuildContext context) {
    return const finddoctors(showBack: false);
  }
}
