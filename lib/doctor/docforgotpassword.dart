import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/doctor/docloginscreen.dart';

class docforgotpassword extends StatefulWidget {
  const docforgotpassword({super.key});

  @override
  State<docforgotpassword> createState() => _docforgotpasswordState();
}

class _docforgotpasswordState extends State<docforgotpassword> with SingleTickerProviderStateMixin {
  final TextEditingController email = TextEditingController();
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          "Her Health",style: TextStyle(color: Colors.blue),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                color: colors.lightBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: Colors.white,
                size: 60,
              ),
            ),
            SizedBox(
              height: 20,
            ),
            Text("Forgot Password?",style: TextStyle(fontSize: 30,color: Colors.blue,fontWeight: FontWeight.bold),),
            SizedBox(height: 10,),
            Text("No worries! Enter your registered email address"),
            SizedBox(height: 5,),
            Text("and we'll send you a verification code."),
            SizedBox(height: 20,),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    prefixIcon: Icon(Icons.email_outlined,color: Colors.blue,),
                    hint: Text("Enter your email address")
                ),
                controller: email,
              ),
            ),
            SizedBox(height: 10,),
            TextButton(
              onPressed: (){},
              child: Text("Send OTP",style: TextStyle(color: Colors.blue),),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Back to"),
                TextButton(onPressed: (){
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>docloginscreen()));
                },
                    child: Text("Login",style: TextStyle(color: Colors.blue),))
              ],
            ),
          ],
        ),
      ),
    );
  }
}
