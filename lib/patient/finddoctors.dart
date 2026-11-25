import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';

class finddoctors extends StatefulWidget {
  const finddoctors({super.key});

  @override
  State<finddoctors> createState() => _finddoctorsState();
}

class _finddoctorsState extends State<finddoctors> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Icon(Icons.person,size: 30,),
        automaticallyImplyLeading: false,
        backgroundColor: colors.pink400,
        title: Text("doctor",style: TextStyle(fontSize: 30),),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: 20,),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SearchBar(
                hintText: "search category",
                leading: Icon(Icons.search),
              ),
            ),
            SizedBox(height: 20,),
            Center(child: Text("choose category",style: TextStyle(fontSize: 20),)),
          ],
        ),
      ),
    );
  }
}
