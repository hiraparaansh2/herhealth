import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';

class paymenthistory extends StatefulWidget {
  const paymenthistory({super.key});

  @override
  State<paymenthistory> createState() => _paymenthistoryState();
}

class _paymenthistoryState extends State<paymenthistory> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
        initialIndex: 0,
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text("View your past payment and\ntransaction details",style: TextStyle(fontSize: 15),),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Icon(Icons.receipt_long,size: 40,color: Colors.black,),
              )
            ],
            automaticallyImplyLeading: false,
            bottom: TabBar(
                labelColor: colors.black,
                unselectedLabelColor: colors.pink400,
                tabs:[
                  Tab(
                    text: "All",
                  ),
                  Tab(
                    text: "Completed",
                  ),
                  Tab(
                    text: "Pending",
                  ),
                ]),
          ),
          body: TabBarView(
              children: [
                Center(
                  child: Text("all",style: TextStyle(fontSize: 30),),
                ),
                Center(
                  child: Text("completed",style: TextStyle(fontSize: 30,color: Colors.black),),
                ),
                Center(
                  child: Text("pending",style: TextStyle(fontSize: 30),),
                )
              ]),
        ));
  }
}
