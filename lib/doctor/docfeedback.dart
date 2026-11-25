import 'package:flutter/material.dart';

class docfeedback extends StatefulWidget {
  const docfeedback({super.key});

  @override
  State<docfeedback> createState() => _docfeedbackState();
}

class _docfeedbackState extends State<docfeedback> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Icon(
          Icons.reviews_outlined
        ),
        backgroundColor: Colors.lightBlue,
        automaticallyImplyLeading: false,
        title: Text("feedback",style: TextStyle(fontSize: 30),),
      ),
    );
  }
}
