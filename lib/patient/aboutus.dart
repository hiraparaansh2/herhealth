import 'package:flutter/material.dart';

class aboutus extends StatelessWidget {
  const aboutus({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 110,
                width: 110,
                decoration: const BoxDecoration(
                  color: Color(0xFFFCE4EC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.health_and_safety,
                  size: 65,
                  color: Color(0xFFE75480),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Center(
              child: Text(
                'HerHealth',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE75480),
                ),
              ),
            ),

            const SizedBox(height: 10),

            const Center(
              child: Text(
                'Your Health, Our Priority',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Who We Are',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE75480),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'HerHealth is a women-focused healthcare '
                  'application designed to make healthcare '
                  'more accessible and convenient. Our goal '
                  'is to help women connect with doctors, '
                  'manage appointments, and learn more about '
                  'their health.',
              style: TextStyle(
                fontSize: 15,
                height: 1.7,
                color: Colors.black87,
              ),
              textAlign: TextAlign.justify,
            ),

            const SizedBox(height: 25),

            const Text(
              'Our Features',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE75480),
              ),
            ),

            const SizedBox(height: 15),

            feature(
              Icons.calendar_month,
              'Appointment Booking',
              'Book and manage doctor appointments easily.',
            ),

            feature(
              Icons.medical_services,
              'Doctor Consultation',
              'Connect with doctors for healthcare guidance.',
            ),

            feature(
              Icons.health_and_safety,
              'Women’s Healthcare',
              'Access useful information about women’s health.',
            ),

            feature(
              Icons.lock_outline,
              'Privacy and Security',
              'We value the privacy and security of your information.',
            ),

            feature(
              Icons.favorite,
              'Health Awareness',
              'Encourage healthy habits and informed decisions.',
            ),

            const SizedBox(height: 25),

            const Text(
              'Our Mission',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE75480),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Our mission is to support women by making '
                  'healthcare simpler, more comfortable, and '
                  'more accessible. We aim to create a supportive '
                  'environment where every woman can take '
                  'positive steps toward better health.',
              style: TextStyle(
                fontSize: 15,
                height: 1.7,
                color: Colors.black87,
              ),
              textAlign: TextAlign.justify,
            ),

            const SizedBox(height: 30),

            Center(
              child: Column(
                children: const [
                  Icon(
                    Icons.favorite,
                    color: Color(0xFFE75480),
                    size: 28,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Made with care for every woman',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFE75480),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Version 1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget feature(
      IconData icon,
      String title,
      String description,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 30,
            color: const Color(0xFFE75480),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}