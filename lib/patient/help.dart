import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/patient/profile.dart';
import 'package:herhealth/patient/faq.dart';
import 'package:herhealth/patient/contactus.dart';

class help extends StatefulWidget {
  const help({super.key});
  @override
  State<help> createState() => _helpState();
}

class _helpState extends State<help> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => profile(),
              ),
            );
          },
          icon: Icon(Icons.arrow_back),
        ),
        title: Text("Help & Support"),
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => faq(),
                    ),
                  );
                },
                child: Container(
                  width: 400,
                  height: 100,
                  margin: EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    color: colors.pink100,
                    border: Border.all(
                      color: Colors.pink,
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 20),
                      Icon(
                        Icons.help_outline,
                        size: 35,
                        color: Colors.pink,
                      ),
                      SizedBox(width: 20),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "FAQ",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 5),

                          Text(
                            "Find answers to common questions",
                            style: TextStyle(
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),

                      Spacer(),

                      Icon(
                        Icons.arrow_forward_ios,
                        size: 18,
                      ),
                      SizedBox(width: 15),
                    ],
                  ),
                ),
              ),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => contactus(),
                    ),
                  );
                },

                child: Container(
                  width: double.infinity,
                  height: 100,
                  decoration: BoxDecoration(
                    color: colors.pink100,
                    border: Border.all(
                      color: Colors.pink,
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: Row(
                    children: [
                      SizedBox(width: 20),
                      Icon(
                        Icons.mail_outline,
                        size: 35,
                        color: Colors.pink,
                      ),
                      SizedBox(width: 20),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Contact Us",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 5),
                          Text(
                            "Reach out to our support team",
                            style: TextStyle(
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      Spacer(),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 18,
                      ),
                      SizedBox(width: 15),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}