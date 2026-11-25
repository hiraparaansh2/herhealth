import 'package:flutter/material.dart';

class aptrequest extends StatefulWidget {
  const aptrequest({super.key});

  @override
  State<aptrequest> createState() => _aptrequestState();
}

class _aptrequestState extends State<aptrequest> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("appointment request",style: TextStyle(
          fontSize: 25
        ),),
        backgroundColor: Colors.lightBlue,
        automaticallyImplyLeading: false,
        leading: Icon(Icons.calendar_month),
      ),
    );
  }
}
