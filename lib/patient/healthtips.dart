import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';

class healthtips extends StatelessWidget {
  healthtips({super.key});

  final List<Map<String, dynamic>> tips = [
    {
      'title': 'Maintain a Healthy Diet',
      'description':
      'Eat fruits, vegetables, whole grains, and protein-rich foods. '
          'A balanced diet helps maintain energy and supports overall health.',
      'icon': Icons.restaurant,
    },
    {
      'title': 'Stay Hydrated',
      'description':
      'Drink water regularly throughout the day. Proper hydration '
          'supports digestion and helps regulate body temperature.',
      'icon': Icons.water_drop,
    },
    {
      'title': 'Exercise Regularly',
      'description':
      'Walking, cycling, dancing, and yoga can improve fitness, '
          'strengthen muscles, and support heart health.',
      'icon': Icons.fitness_center,
    },
    {
      'title': 'Take Care of Menstrual Health',
      'description':
      'Track your menstrual cycle and maintain good personal hygiene. '
          'Consult a healthcare professional about unusual bleeding or severe pain.',
      'icon': Icons.favorite,
    },
    {
      'title': 'Get Enough Sleep',
      'description':
      'Aim for 7–9 hours of sleep each night as an adult. '
          'A regular sleep routine supports mood and concentration.',
      'icon': Icons.bedtime,
    },
    {
      'title': 'Protect Your Mental Health',
      'description':
      'Take breaks, practice relaxation, and talk to trusted people '
          'when feeling stressed. Seek professional support when needed.',
      'icon': Icons.self_improvement,
    },
    {
      'title': 'Maintain Personal Hygiene',
      'description':
      'Wear clean clothes, wash your hands regularly, and use gentle '
          'products for personal care to help maintain good hygiene.',
      'icon': Icons.spa,
    },
    {
      'title': 'Schedule Health Checkups',
      'description':
      'Visit your healthcare professional for routine checkups, '
          'recommended screenings, and vaccinations based on your age and needs.',
      'icon': Icons.medical_services,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Icon(Icons.health_and_safety,size: 30,),
        automaticallyImplyLeading: false,
        backgroundColor: colors.pink400,
        title: Text("health tips",style: TextStyle(fontSize: 30),),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.pink400,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 12),
                Text(
                  'Take Care of Yourself!',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Small healthy habits can make a positive difference '
                      'in your everyday life.',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Health Tips for You',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.pink,
            ),
          ),
          const SizedBox(height: 12),
          ...tips.map(
                (tip) => Card(
              color: Colors.white,
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.pink.shade50,
                      child: Icon(
                        tip['icon'] as IconData,
                        color: Colors.pink,
                        size: 27,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tip['title'] as String,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tip['description'] as String,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Disclaimer: These tips provide general health information '
                'and do not replace professional medical advice.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}