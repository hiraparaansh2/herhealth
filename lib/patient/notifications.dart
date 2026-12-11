import 'package:flutter/material.dart';
import 'package:herhealth/patient/profile.dart';

class notifications extends StatefulWidget {
  const notifications({super.key});

  @override
  State<notifications> createState() => _notificationsState();
}

class _notificationsState extends State<notifications> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: (){
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>profile()));
        }, icon:Icon(Icons.arrow_back)),title: Text('notifications'),),
    );
  }
}
