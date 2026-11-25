import 'package:flutter/material.dart';


class patchats extends StatefulWidget {
  const patchats({super.key});

  @override
  State<patchats> createState() => _patchatsState();
}

class _patchatsState extends State<patchats> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.lightBlue,
        leading: Icon(Icons.chat_bubble_outline_outlined),
        automaticallyImplyLeading: false,
        title: Text("chats",
        style: TextStyle(
          fontSize: 25,
        ),),),
    );
  }
}
