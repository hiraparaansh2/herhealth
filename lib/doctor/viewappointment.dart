import 'package:flutter/material.dart';

class viewappointment extends StatefulWidget {
  const viewappointment({super.key});

  @override
  State<viewappointment> createState() => _viewappointmentState();
}

class _viewappointmentState extends State<viewappointment> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.lightBlue,
        automaticallyImplyLeading: false,
        title: Text("Appointments",),
      ),
    );
  }
}
