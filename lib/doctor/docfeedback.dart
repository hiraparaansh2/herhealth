import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/widgets/common.dart';

/// FEEDBACK RECEIVED (doctor): average rating and every review from patients.
/// GET /api/doctors/profile (my doctor id + average)   GET /api/doctors/{id}/feedback
class docfeedback extends StatelessWidget {
  const docfeedback({super.key});

  Future<Map<String, dynamic>> _load() async {
    final Map<String, dynamic> me = Map<String, dynamic>.from(await ApiService.get('doctors/profile'));
    final List reviews = await ApiService.get('doctors/${me['publicId']}/feedback');
    return {'doctor': me, 'reviews': reviews};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Patient Feedback')),
      body: AsyncView<Map<String, dynamic>>(
        load: _load,
        builder: (context, data) {
          final doctor = data['doctor'];
          final List reviews = data['reviews'];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                child: Row(children: [
                  const Icon(Icons.star, color: Colors.amber, size: 40),
                  const SizedBox(width: 12),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(((doctor['averageRating'] ?? 0) as num).toStringAsFixed(1),
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                    Text('${doctor['totalFeedback'] ?? 0} review(s)',
                        style: const TextStyle(color: colors.secondaryText)),
                  ]),
                ]),
              ),
              if (reviews.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 60),
                  child: EmptyView(
                      icon: Icons.reviews_outlined,
                      message: 'No feedback yet.\nPatients can rate you after a completed appointment.'),
                ),
              for (final f in reviews)
                AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                          child: Text(f['userName'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700))),
                      for (int i = 0; i < 5; i++)
                        Icon(i < (f['rating'] ?? 0) ? Icons.star : Icons.star_border, size: 16, color: Colors.amber),
                    ]),
                    if ((f['comment'] ?? '').toString().isNotEmpty) Text(f['comment']),
                    Text(formatDateTime(f['createdAt']),
                        style: const TextStyle(fontSize: 11, color: colors.secondaryText)),
                  ]),
                ),
            ],
          );
        },
      ),
    );
  }
}
