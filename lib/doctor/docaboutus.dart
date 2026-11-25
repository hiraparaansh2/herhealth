import 'package:flutter/material.dart';

class docaboutus extends StatelessWidget {
  const docaboutus({super.key});

  static const Color primaryBlue = Color(0xFF1976D2);
  static const Color lightBlueBg = Color(0xFFE3F2FD);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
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
                  color: lightBlueBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.medical_services_rounded,
                  size: 60,
                  color: primaryBlue,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'DocHealth',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: primaryBlue,
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Empowering Healthcare Professionals',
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
                color: primaryBlue,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'DocHealth is a dedicated clinical workspace designed '
                  'to streamline practice management, patient care, and '
                  'teleconsultations. We provide healthcare providers with '
                  'modern digital tools to organize schedules, review medical '
                  'records, and deliver prompt, high-quality patient care.',
              style: TextStyle(
                fontSize: 15,
                height: 1.7,
                color: Colors.black87,
              ),
              textAlign: TextAlign.justify,
            ),

            const SizedBox(height: 25),

            const Text(
              'Doctor Tools & Features',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: primaryBlue,
              ),
            ),

            const SizedBox(height: 15),

            feature(
              Icons.calendar_today_rounded,
              'Schedule Management',
              'Set available consultation slots and manage bookings effortlessly.',
            ),

            feature(
              Icons.chat_bubble_outline_outlined,
              'consultations',
              'Host secure, encrypted virtual visits with your patients anywhere.',
            ),

            feature(
              Icons.description_rounded,
              'Digital Prescriptions & Notes',
              'Quickly draft and dispatch diagnostic summaries and e-prescriptions.',
            ),

            feature(
              Icons.verified_user_rounded,
              'HIPAA-Compliant Security',
              'Patient health records and medical data are secured with end-to-end encryption.',
            ),

            feature(
              Icons.analytics_rounded,
              'Practice Analytics',
              'Track patient outcomes, follow-up rates, and clinic performance.',
            ),

            const SizedBox(height: 25),

            const Text(
              'Our Mission',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: primaryBlue,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Our mission is to reduce administrative friction for physicians '
                  'so they can focus entirely on patient outcomes. We strive to '
                  'modernize clinical workflows through intuitive technology, '
                  'reliable connectivity, and data-driven medical insights.',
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
                    Icons.local_hospital_rounded,
                    color: primaryBlue,
                    size: 28,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Built for Doctors, Designed for Care',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: primaryBlue,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Provider Edition • Version 1.0.0',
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
            color: Colors.blue.withValues(alpha: 0.08),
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
            color: primaryBlue,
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