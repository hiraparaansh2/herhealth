import 'package:flutter/material.dart';

class docpatients extends StatefulWidget {
  const docpatients({super.key});

  @override
  State<docpatients> createState() => _docpatientsState();
}

class _docpatientsState extends State<docpatients> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.lightBlue,
        leading: Icon(Icons.person_pin_outlined),
        automaticallyImplyLeading: false,
        title: Text(
          "patients",
          style: TextStyle(
            fontSize: 30
          ),
        ),
      ),
    );
  }
}
