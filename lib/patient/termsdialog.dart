import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';

class termsdialog extends StatelessWidget {
  final VoidCallback onagreed;

  const termsdialog({super.key, required this.onagreed});

  Widget buildsection({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colors.pink400.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: colors.pink400, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      builder: (_, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          children: [
            // Drag handle bar
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Terms & Conditions",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: colors.pink400,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Her Health Care Guidelines",
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(height: 24),
            Expanded(
              child: ListView(
                controller: scrollController,
                children: [
                  buildsection(
                    icon: Icons.health_and_safety_outlined,
                    title: "Medical & Health Disclaimer",
                    content:
                    "Her Health provides personal wellness tracking, cycle predictions, and health records. Content offered does not replace licensed medical diagnosis or emergency care. Always consult certified healthcare professionals for urgent issues.",
                  ),
                  buildsection(
                    icon: Icons.shield_outlined,
                    title: "Privacy & Sensitive Health Data",
                    content:
                    "Your biometric, menstrual, and medical records are encrypted. We never share or sell personal health details to third-party ad networks.",
                  ),
                  buildsection(
                    icon: Icons.person_pin_circle_outlined,
                    title: "User Responsibilities",
                    content:
                    "You confirm all profile information submitted is accurate and intended for your own personal wellness monitoring. Keep your account login credentials secure.",
                  ),
                  buildsection(
                    icon: Icons.sync_lock_outlined,
                    title: "Data Backup & Retention",
                    content:
                    "Account records synchronize with your secure profile to facilitate appointments and history retrieval. You maintain the right to delete your health profile anytime.",
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  onagreed();
                  Navigator.pop(context);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: colors.pink400,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  "I Understand & Agree",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}