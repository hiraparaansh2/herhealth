import 'package:flutter/material.dart';

class myappointments extends StatefulWidget {
  const myappointments({super.key});

  @override
  State<myappointments> createState() => _myappointmentsState();
}

class _myappointmentsState extends State<myappointments> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Text("my appointments"),
      ),
    );
  }
}
