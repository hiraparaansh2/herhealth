import 'package:flutter/material.dart';

class docappointments extends StatefulWidget {
  const docappointments({super.key});

  @override
  State<docappointments> createState() => _docappointmentsState();
}

class _docappointmentsState extends State<docappointments> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Icon(Icons.calendar_month),
        backgroundColor: Colors.lightBlue,
        automaticallyImplyLeading: false,
        title: Text("appointment",style: TextStyle(fontSize: 30),),
      ),
    );
  }
}
