import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/widgets/common.dart';

/// FEEDBACK AND RATINGS (patient).
///
/// - With an [appointment]: the rating form for that completed appointment.
/// - Without: the list of completed appointments still waiting for feedback,
///   and the feedback the patient already gave.
///
/// The backend allows feedback only for a COMPLETED appointment, and only once.
/// POST /api/feedback {appointmentPublicId, rating 1-5, comment}   GET /api/feedback/my
class feedback extends StatefulWidget {
  final Map<String, dynamic>? appointment;

  const feedback({super.key, this.appointment});

  @override
  State<feedback> createState() => _feedbackState();
}

class _feedbackState extends State<feedback> {
  final GlobalKey<AsyncViewState<Map<String, dynamic>>> _view = GlobalKey();

  Future<Map<String, dynamic>> _load() async {
    final List given = await ApiService.get('feedback/my');
    final List past = await ApiService.get('appointments/my?period=PAST');
    final done = given.map((f) => f['appointmentPublicId']).toSet();
    final waiting = past.where((a) => a['status'] == 'COMPLETED' && !done.contains(a['publicId'])).toList();
    return {'given': given, 'waiting': waiting};
  }

  @override
  Widget build(BuildContext context) {
    if (widget.appointment != null) {
      return _FeedbackForm(appointment: widget.appointment!);
    }
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Feedback')),
      body: AsyncView<Map<String, dynamic>>(
        key: _view,
        load: _load,
        builder: (context, data) {
          final List waiting = data['waiting'];
          final List given = data['given'];
          if (waiting.isEmpty && given.isEmpty) {
            return ListView(children: const [
              SizedBox(height: 120),
              EmptyView(
                icon: Icons.star_border,
                message: 'No feedback yet.\nYou can rate a doctor after a completed appointment.',
              ),
            ]);
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (waiting.isNotEmpty) const _Heading('Waiting for your feedback'),
              for (final a in waiting)
                AppCard(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => _FeedbackForm(appointment: Map<String, dynamic>.from(a))),
                    );
                    _view.currentState?.reload();
                  },
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Dr. ${a['doctorName']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(formatDate(a['date']), style: const TextStyle(color: colors.secondaryText)),
                      ]),
                    ),
                    const Text('Rate now', style: TextStyle(color: colors.pink700, fontWeight: FontWeight.w700)),
                    const Icon(Icons.chevron_right, color: colors.pink700),
                  ]),
                ),
              if (given.isNotEmpty) const _Heading('Feedback you gave'),
              for (final f in given)
                AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                        child: Text('Dr. ${f['doctorName']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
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

class _Heading extends StatelessWidget {
  final String text;

  const _Heading(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
    );
  }
}

class _FeedbackForm extends StatefulWidget {
  final Map<String, dynamic> appointment;

  const _FeedbackForm({required this.appointment});

  @override
  State<_FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends State<_FeedbackForm> {
  final TextEditingController _comment = TextEditingController();
  int _rating = 0;
  bool _sending = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      showMessage(context, 'Please choose a rating from 1 to 5 stars.', error: true);
      return;
    }
    setState(() => _sending = true);
    try {
      await ApiService.post('feedback', {
        'appointmentPublicId': widget.appointment['publicId'],
        'rating': _rating,
        'comment': _comment.text.trim(),
      });
      if (!mounted) return;
      showMessage(context, 'Thank you for your feedback!');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) {
        showMessage(context, e.message, error: true);
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.appointment;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Give Feedback')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Dr. ${a['doctorName']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Text('Appointment on ${formatDate(a['date'])}', style: const TextStyle(color: colors.secondaryText)),
            ]),
          ),
          const SizedBox(height: 8),
          const Center(child: Text('How was your consultation?', style: TextStyle(fontWeight: FontWeight.w600))),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 1; i <= 5; i++)
                IconButton(
                  iconSize: 40,
                  onPressed: () => setState(() => _rating = i),
                  icon: Icon(i <= _rating ? Icons.star : Icons.star_border, color: Colors.amber),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _comment,
            maxLines: 4,
            maxLength: 1000,
            decoration: const InputDecoration(
              labelText: 'Write a review (optional)',
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _sending ? null : _submit,
            style: ElevatedButton.styleFrom(backgroundColor: colors.pink700, foregroundColor: Colors.white),
            child: Text(_sending ? 'Sending...' : 'Submit feedback'),
          ),
        ],
      ),
    );
  }
}
