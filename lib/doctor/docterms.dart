import 'package:flutter/material.dart';
import 'package:herhealth/doctor/docregisterscreen.dart';

class docterms extends StatelessWidget {
  const docterms({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        "Terms and Conditions",
        style: TextStyle(color: Colors.blue),
      ),
      content: const SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "1. Valid License",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text("You confirm that your medical degree and license are valid."),
            SizedBox(height: 10),
            Text(
              "2. Patient Privacy",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text("You will keep all patient information private and safe."),
            SizedBox(height: 10),
            Text(
              "3. Accurate Information",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text("All profile and clinic details provided are true."),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context, false);
          },
          child: const Text("Decline"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
          onPressed: () {
         Navigator.pop(context, true);
          },
          child: const Text(
            "Accept",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}