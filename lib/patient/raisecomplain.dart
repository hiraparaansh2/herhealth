import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/widgets/common.dart';

/// COMPLAINTS, used by patients AND doctors.
///
///   "New complaint" tab: subject + description (+ the appointment it is about, optional)
///   "My complaints" tab: history with status (OPEN / IN_PROGRESS / RESOLVED) and the admin's reply
///
/// POST /api/complaints {subject, description, appointmentPublicId}   GET /api/complaints/my
class raisecomplain extends StatefulWidget {
  final String? appointmentPublicId;

  /// false when shown inside the profile drawer (which already has an app bar)
  final bool showAppBar;

  const raisecomplain({super.key, this.appointmentPublicId, this.showAppBar = true});

  @override
  State<raisecomplain> createState() => _raisecomplainState();
}

class _raisecomplainState extends State<raisecomplain> with SingleTickerProviderStateMixin {
  static const List<String> _subjects = [
    'Appointment issue',
    'Payment issue',
    'Doctor behaviour',
    'Patient behaviour',
    'Chat or app problem',
    'Other',
  ];

  late final TabController _tabs = TabController(length: 2, vsync: this);
  final GlobalKey<FormState> _form = GlobalKey();
  final GlobalKey<AsyncViewState<List>> _history = GlobalKey();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _otherSubject = TextEditingController();

  String _subject = _subjects.first;
  bool _sending = false;

  @override
  void dispose() {
    _tabs.dispose();
    _description.dispose();
    _otherSubject.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sending = true);
    try {
      await ApiService.post('complaints', {
        'subject': _subject == 'Other' ? _otherSubject.text.trim() : _subject,
        'description': _description.text.trim(),
        if (widget.appointmentPublicId != null) 'appointmentPublicId': widget.appointmentPublicId,
      });
      if (!mounted) return;
      showMessage(context, 'Complaint submitted. The admin will reply here.');
      _description.clear();
      _otherSubject.clear();
      _history.currentState?.reload();
      _tabs.animateTo(1);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final tabBar = TabBar(
      controller: _tabs,
      labelColor: colors.pink700,
      indicatorColor: colors.pink700,
      tabs: const [Tab(text: 'New complaint'), Tab(text: 'My complaints')],
    );
    return Scaffold(
      backgroundColor: colors.background,
      appBar: widget.showAppBar ? AppBar(title: const Text('Complaints'), bottom: tabBar) : null,
      body: Column(
        children: [
          if (!widget.showAppBar) Material(color: Colors.white, child: tabBar),
          Expanded(child: TabBarView(controller: _tabs, children: [_newComplaint(), _myComplaints()])),
        ],
      ),
    );
  }

  Widget _newComplaint() {
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.appointmentPublicId != null)
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: colors.pink50, borderRadius: BorderRadius.circular(10)),
              child: const Row(children: [
                Icon(Icons.link, size: 16, color: colors.pink700),
                SizedBox(width: 8),
                Expanded(child: Text('This complaint will be linked to the selected appointment.')),
              ]),
            ),
          DropdownButtonFormField<String>(
            initialValue: _subject,
            decoration: const InputDecoration(
                labelText: 'Subject', border: OutlineInputBorder(), filled: true, fillColor: Colors.white),
            items: [for (final s in _subjects) DropdownMenuItem(value: s, child: Text(s))],
            onChanged: (value) => setState(() => _subject = value!),
          ),
          if (_subject == 'Other') ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _otherSubject,
              maxLength: 150,
              decoration: const InputDecoration(
                  labelText: 'Your subject', border: OutlineInputBorder(), filled: true, fillColor: Colors.white),
              validator: (v) => (v ?? '').trim().length < 3 ? 'Write at least 3 characters' : null,
            ),
          ],
          const SizedBox(height: 12),
          TextFormField(
            controller: _description,
            maxLines: 6,
            maxLength: 2000,
            decoration: const InputDecoration(
              labelText: 'Describe the problem',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
            validator: (v) => (v ?? '').trim().length < 10 ? 'Please write at least 10 characters' : null,
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _sending ? null : _submit,
            style: ElevatedButton.styleFrom(backgroundColor: colors.pink700, foregroundColor: Colors.white),
            child: Text(_sending ? 'Submitting...' : 'Submit complaint'),
          ),
        ],
      ),
    );
  }

  Widget _myComplaints() {
    return AsyncView<List>(
      key: _history,
      load: () async => await ApiService.get('complaints/my') as List,
      builder: (context, list) {
        if (list.isEmpty) {
          return ListView(children: const [
            SizedBox(height: 100),
            EmptyView(icon: Icons.inbox_outlined, message: 'You have not raised any complaint.'),
          ]);
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final c = list[index];
            final reply = (c['adminResponse'] ?? '').toString();
            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: Text(c['subject'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700))),
                    StatusChip(c['status']),
                  ]),
                  const SizedBox(height: 4),
                  Text(c['description'] ?? ''),
                  const SizedBox(height: 4),
                  Text(formatDateTime(c['createdAt']),
                      style: const TextStyle(fontSize: 11, color: colors.secondaryText)),
                  if (reply.isNotEmpty) ...[
                    const Divider(height: 18),
                    const Text('Admin reply', style: TextStyle(fontSize: 12, color: colors.pink700, fontWeight: FontWeight.w700)),
                    Text(reply),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }
}
