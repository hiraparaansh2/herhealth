import 'package:flutter/material.dart';
import 'package:herhealth/patient/profile.dart';

class privacy extends StatefulWidget {
  const privacy({super.key});

  @override
  State<privacy> createState() => _privacyState();
}

class _privacyState extends State<privacy> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:  AppBar(
        leading: IconButton(onPressed: (){
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>profile()));
        }, icon:Icon(Icons.arrow_back)),title: Text("privacy & security"),),
    );
  }
}
