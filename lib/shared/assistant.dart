import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/patient/finddoctors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/services/session.dart';
import 'package:herhealth/shared/emergency.dart';

/// HEALTH ASSISTANT.
///
/// A rule-based helper that lives in our own backend (no paid AI service):
/// the backend looks for keywords in the question and answers with prepared,
/// general information. It never diagnoses. The conversation is kept only on
/// this screen; nothing is stored on the server.
///
/// GET  /api/assistant/questions     example questions (chips)
/// POST /api/assistant/ask {message} -> {reply, topic, emergency, suggestDoctor, suggestions, disclaimer}
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  /// Each entry: {'mine': bool, 'text': String, 'answer': Map? (the backend's answer)}
  final List<Map<String, dynamic>> _messages = [];
  List<String> _chips = [];
  bool _waiting = false;

  @override
  void initState() {
    super.initState();
    _messages.add({
      'mine': false,
      'text': 'Hi ${Session.name.split(' ').first}! I can share general information about women\'s health '
          'and help you use this app. What would you like to know?',
    });
    _loadQuestions();
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    try {
      final List list = await ApiService.get('assistant/questions');
      if (mounted) setState(() => _chips = list.take(6).map((q) => q.toString()).toList());
    } on ApiException {
      // the chips are optional
    }
  }

  Future<void> _ask(String question) async {
    final text = question.trim();
    if (text.isEmpty || _waiting) return;
    _input.clear();
    setState(() {
      _messages.add({'mine': true, 'text': text});
      _waiting = true;
    });
    _scrollToEnd();

    try {
      final answer = Map<String, dynamic>.from(await ApiService.post('assistant/ask', {'message': text}));
      _messages.add({'mine': false, 'text': answer['reply'], 'answer': answer});
      _chips = [for (final s in answer['suggestions'] ?? []) s.toString()];
    } on ApiException catch (e) {
      _messages.add({'mine': false, 'text': 'Sorry, I could not answer: ${e.message}'});
    }
    if (mounted) setState(() => _waiting = false);
    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Health Assistant')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: colors.pink50,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: const Text(
              'General information only. Not a diagnosis. In an emergency call 112.',
              style: TextStyle(fontSize: 12, color: colors.secondaryText),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(14),
              itemCount: _messages.length + (_waiting ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(padding: EdgeInsets.all(8), child: Text('Typing...')),
                  );
                }
                return _bubble(_messages[index]);
              },
            ),
          ),
          if (_chips.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  for (final chip in _chips)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(chip, style: const TextStyle(fontSize: 12)),
                        backgroundColor: Colors.white,
                        onPressed: () => _ask(chip),
                      ),
                    ),
                ],
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 6, 8),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    maxLength: 500,
                    textInputAction: TextInputAction.send,
                    onSubmitted: _ask,
                    decoration: InputDecoration(
                      hintText: 'Type your question',
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _waiting ? null : () => _ask(_input.text),
                  icon: const Icon(Icons.send, color: colors.pink700),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(Map<String, dynamic> message) {
    final bool mine = message['mine'] == true;
    final Map<String, dynamic>? answer = message['answer'];
    final bool emergency = answer?['emergency'] == true;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
        decoration: BoxDecoration(
          color: mine ? colors.pink700 : (emergency ? Colors.red.shade50 : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: mine ? null : Border.all(color: emergency ? Colors.red.shade200 : colors.pink100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (answer?['topic'] != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(answer!['topic'],
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: emergency ? colors.error : colors.pink700)),
              ),
            Text(message['text'] ?? '', style: TextStyle(color: mine ? Colors.white : colors.primaryText, height: 1.4)),
            if (emergency)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyScreen())),
                  style: ElevatedButton.styleFrom(backgroundColor: colors.error, foregroundColor: Colors.white),
                  icon: const Icon(Icons.emergency),
                  label: const Text('Open Emergency Support'),
                ),
              ),
            if (answer?['suggestDoctor'] == true && Session.isPatient)
              TextButton.icon(
                onPressed: () =>
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const finddoctors())),
                icon: const Icon(Icons.person_search, size: 18),
                label: const Text('Consult a doctor'),
              ),
          ],
        ),
      ),
    );
  }
}
