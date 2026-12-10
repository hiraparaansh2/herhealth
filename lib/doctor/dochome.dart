import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/doctor/addschedule.dart';
import 'package:herhealth/doctor/aptrequest.dart';
import 'package:herhealth/doctor/docclinicprofile.dart';
import 'package:herhealth/doctor/docfeedback.dart';
import 'package:herhealth/doctor/docprescriptions.dart';
import 'package:herhealth/doctor/patchats.dart';
import 'package:herhealth/doctor/viewappointment.dart';
import 'package:herhealth/doctor/viewpayment.dart';


class dochome extends StatefulWidget {
  const dochome({super.key});

  @override
  State<dochome> createState() => _dochomeState();
}

class _dochomeState extends State<dochome> {
  final List<Map<String, dynamic>> gridItems = [
    {
      'title': 'requests',
      'icon': Icons.calendar_month,
      'screen': aptrequest(),
    },
    {
      'title': 'chats',
      'icon': Icons.chat_bubble_outline_outlined,
      'screen': patchats(),
    },
    {
      'title': 'add schedule',
      'icon': Icons.calendar_today,
      'screen': addschedule(),
    },
    {
      'title': 'view payments',
      'icon': Icons.account_balance_outlined,
      'screen': viewpayment(),
    },
    {
      'title': 'add prescription',
      'icon': Icons.medication_outlined,
      'screen': docprescriptions(),
    },
    {
      'title': 'Feedback',
      'icon': Icons.reviews_outlined,
      'screen': const docfeedback(),
    },
    {
      'title': 'clinic profile',
      'icon': Icons.badge_outlined,
      'screen': const docclinicprofile(),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.lightBlue,
        leading: const Icon(
          Icons.home,
          size: 30,
          color: colors.black,
        ),
        title: const Text(
          'home',
          style: TextStyle(
            fontSize: 30,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'hello,',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.notifications,
                      size: 28,
                    ),
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: BoxDecoration(
                  color: colors.lightBlue100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Today schedule',
                              style: TextStyle(
                                fontSize: 14,
                                color: colors.black,
                              ),
                            ),
                            Text(
                              'Appointments',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: colors.lightBlue400,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => viewappointment(),
                          ),
                        );
                      },
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View All',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 12,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'quick access',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  itemCount: gridItems.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 11,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.95,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    final item = gridItems[index];

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => item['screen'] as Widget,
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.lightBlue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 8,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              item['icon'] as IconData,
                              color: Colors.white,
                              size: 28,
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  item['title'] as String,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Text("today summary",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
              SizedBox(height: 10,),
              Text("completed appointments"),
              SizedBox(height: 10,),
              Text("pending appointments"),
              SizedBox(height: 10,),
              Text("total earing"),
            ],
          ),
        ),
      ),
    );
  }
}