import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
class doctor extends StatefulWidget {
  const doctor({super.key});

  @override
  State<doctor> createState() => _doctorState();
}

class _doctorState extends State<doctor> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Icon(Icons.person),
        backgroundColor: colors.pink400,
        automaticallyImplyLeading: false,
        title: Text("doctor",style: TextStyle(fontSize: 30),),
      ),
    );
  }
}
