import 'package:flutter/material.dart';
import 'package:herhealth/patient/raisecomplain.dart';

/// Profile drawer: the doctor's own complaints to the admin and the admin's replies.
class docviewcomplains extends StatelessWidget {
  const docviewcomplains({super.key});

  @override
  Widget build(BuildContext context) => const raisecomplain(showAppBar: false);
}
