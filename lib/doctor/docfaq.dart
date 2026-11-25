import 'package:flutter/material.dart';

class docfaq extends StatelessWidget {
  const docfaq({super.key});

  final List<Map<String, String>> questions = const [
    {
      'question': 'How can I manage my appointments?',
      'answer': 'Manage appointments directly from your dashboard or requests screen.',
    },
    {
      'question': 'How do I add my schedule?',
      'answer': 'Open Add Schedule, select the date, set your timings, and save.',
    },
    {
      'question': 'How will I receive payments?',
      'answer': 'Earnings are transferred directly to your registered bank account.',
    },
    {
      'question': 'How can I reschedule an appointment?',
      'answer': 'Select the booking, pick a new date and time slot, and confirm.',
    },
    {
      'question': 'How can I contact support?',
      'answer': 'Reach out via the Contact Us screen or Help & Support section.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Container(
          color: Colors.white,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: questions.length,
            itemBuilder: (context, index) {
              final item = questions[index];
              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: Colors.black),
                ),
                child: Theme(
                  data: Theme.of(context).copyWith(
                    dividerColor: Colors.transparent,
                  ),
                  child: ExpansionTile(
                    backgroundColor: Colors.white,
                    collapsedBackgroundColor: Colors.white,
                    iconColor: Colors.blue,
                    collapsedIconColor: Colors.blue,
                    title: Text(
                      item['question']!,
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            item['answer']!,
                            style: const TextStyle(color: Colors.black),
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
      ),
    );
  }
}