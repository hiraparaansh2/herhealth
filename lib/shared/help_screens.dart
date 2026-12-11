import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/services/session.dart';
import 'package:herhealth/widgets/common.dart';

/// FAQ and CONTACT US, used by the patient and the doctor side.
/// They are shown inside the profile drawer, so they have no app bar of their own.

/// Questions and answers managed by the admin.   GET /api/faqs
class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  // Shown only while the admin has not added any FAQ yet
  static const List<Map<String, String>> _defaults = [
    {
      'question': 'How can I book an appointment?',
      'answer': 'Open Find Doctors, select a doctor, choose a date and a free time slot, and pay the consultation fee.',
    },
    {
      'question': 'When can I chat with the doctor?',
      'answer': 'The chat opens only during your booked time slot, after the payment is successful and the doctor '
          'has accepted the appointment. Before that you see a countdown; after the slot ends the chat is read-only.',
    },
    {
      'question': 'Can I cancel or reschedule my appointment?',
      'answer': 'Open the appointment from My Appointments. There you can cancel it or ask for a new time. '
          'The other person has to approve a new time.',
    },
    {
      'question': 'Do you provide emergency support?',
      'answer': 'This app does not replace emergency medical services. In an emergency call 112 '
          'or go to the nearest hospital.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AsyncView<List>(
      load: () async => await ApiService.get('faqs') as List,
      builder: (context, list) {
        final items = list.isEmpty ? _defaults : list;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    backgroundColor: Colors.white,
                    collapsedBackgroundColor: Colors.white,
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                      side: const BorderSide(color: colors.pink100),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                      side: const BorderSide(color: colors.pink300),
                    ),
                    iconColor: colors.pink700,
                    collapsedIconColor: colors.pink700,
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    title: Text(
                      item['question'] ?? '',
                      style: const TextStyle(color: colors.pink700, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(item['answer'] ?? '',
                            style: const TextStyle(color: colors.secondaryText, height: 1.5)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A message to the HerHealth team. The admin reads it in the admin panel.
/// POST /api/contact {name, email, subject, message}
class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final GlobalKey<FormState> _form = GlobalKey();
  final TextEditingController _subject = TextEditingController();
  final TextEditingController _message = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sending = true);
    try {
      await ApiService.post('contact', {
        'name': Session.name,
        'email': Session.email,
        'subject': _subject.text.trim(),
        'message': _message.text.trim(),
      });
      if (!mounted) return;
      _subject.clear();
      _message.clear();
      showMessage(context, 'Message sent. Our team will contact you by email.');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    const decoration = InputDecoration(border: OutlineInputBorder(), filled: true, fillColor: Colors.white);
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.mail_outline, size: 48, color: colors.pink700),
          const SizedBox(height: 12),
          const Center(
            child: Text('We are here to help you!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text('We will reply to ${Session.email}', style: const TextStyle(color: colors.secondaryText)),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _subject,
            maxLength: 150,
            decoration: decoration.copyWith(labelText: 'Subject'),
            validator: (v) => (v ?? '').trim().length < 3 ? 'Write at least 3 characters' : null,
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _message,
            maxLines: 5,
            maxLength: 2000,
            decoration: decoration.copyWith(labelText: 'Your message', alignLabelWithHint: true),
            validator: (v) => (v ?? '').trim().length < 10 ? 'Write at least 10 characters' : null,
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _sending ? null : _send,
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.pink700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(_sending ? 'Sending...' : 'Send message'),
          ),
        ],
      ),
    );
  }
}
