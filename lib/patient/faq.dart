import 'package:flutter/material.dart';

class faq extends StatelessWidget {
  const faq({super.key});

  static const Color pink = Color(0xFFE85D8E);
  static const Color textMuted = Color(0xFF77717A);
  static const Color borderLight = Color(0xFFECE8EB);
  static const Color borderExpanded = Color(0xFFF0B8CD);

  final List<Map<String, String>> questions = const [
    {
      'question': 'How can I book an appointment?',
      'answer':
      'Open Find Doctors, select a doctor, choose an available date and time, and tap Confirm Appointment.',
    },
    {
      'question': 'Is the consultation confidential?',
      'answer':
      'Your health information should remain private. Never share your password or OTP with anyone.',
    },
    {
      'question': 'What payment methods are supported?',
      'answer':
      'Available payment methods are displayed on the Payment screen. These may include UPI, cards, net banking, and wallets.',
    },
    {
      'question': 'Can I cancel or reschedule my appointment?',
      'answer':
      'Open Appointment History and check your appointment details for available cancellation or rescheduling options.',
    },
    {
      'question': 'Can I chat with the doctor before booking?',
      'answer':
      'Open the doctor profile and check whether the Chat with Doctor feature is available.',
    },
    {
      'question': 'Do you provide emergency support?',
      'answer':
      'This app does not replace emergency medical services. For a medical emergency, contact your local emergency number or visit the nearest emergency department.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          children: [
            const SizedBox(height: 16),
            ...questions.map(
                  (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: faqitem(
                  question: item['question']!,
                  answer: item['answer']!,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
                side: const BorderSide(color: Color(0xFFF0DCE5)),
              ),

            ),
          ],
        ),
      ),
    );
  }
}

class faqitem extends StatelessWidget {
  const faqitem({
    super.key,
    required this.question,
    required this.answer,
  });

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
      ),
      child: ExpansionTile(
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: const BorderSide(color: faq.borderLight),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: const BorderSide(color: faq.borderExpanded),
        ),
        iconColor: faq.pink,
        collapsedIconColor: faq.pink,
        tilePadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 4,
        ),
        childrenPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        title: Text(
          question,
          style: const TextStyle(
            color: faq.pink,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              answer,
              style: const TextStyle(
                color: faq.textMuted,
                fontSize: 12.5,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}