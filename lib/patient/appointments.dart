import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';

class appointments extends StatefulWidget {
  const appointments({super.key});

  @override
  State<appointments> createState() => _appointmentsState();
}

class _appointmentsState extends State<appointments> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      initialIndex: 0,
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: colors.pink400,
            leading: Icon(Icons.calendar_month,color: colors.black,size: 30,),
            automaticallyImplyLeading: false,
            title: Text("my appointments",style: TextStyle(fontSize: 30,color: colors.black),
            ),
            foregroundColor: colors.white,
            bottom: TabBar(
              labelColor: colors.white,
                unselectedLabelColor: colors.pink100,
                indicatorColor: colors.pink100,
                tabs:[
                  Tab(
                    text: "upcoming",
                    icon: Icon(Icons.calendar_month),
                  ),
                  Tab(
                    text: "past",
                    icon: Icon(Icons.history),
                  ),
                ]),
          ),
          body: TabBarView(
              children: [
                Center(
                  child: Text("upcoming",style: TextStyle(fontSize: 30),),
                ),
                Center(
                  child: Text("past",style: TextStyle(fontSize: 30),),
                )
          ]),
    ));
  }
}
