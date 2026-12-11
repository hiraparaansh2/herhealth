import 'dart:async';

import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/services/chat_socket.dart';
import 'package:herhealth/widgets/common.dart';
import 'package:intl/intl.dart';

/// THE LIVE CONSULTATION CHAT, used by both the patient and the doctor.
///
/// What the screen shows depends on the consultation state from the backend
/// (GET /api/chat/appointments/{id}):
///   PAYMENT_PENDING / AWAITING_DOCTOR  -> explanation, no chat
///   WAITING    -> countdown until the booked start time
///   LIVE       -> real-time chat over WebSocket
///   ENDED      -> "Consultation time ended" + the saved history (read only)
///   CANCELLED  -> explanation
///
/// The countdown uses the SERVER's clock (serverTime), not the phone's clock.
/// The app only decides what to show: the backend refuses every message that is
/// outside the paid time slot, also when someone reconnects.
class ConsultationChatScreen extends StatefulWidget {
  final String appointmentPublicId;

  const ConsultationChatScreen({super.key, required this.appointmentPublicId});

  @override
  State<ConsultationChatScreen> createState() => _ConsultationChatScreenState();
}

class _ConsultationChatScreenState extends State<ConsultationChatScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  Map<String, dynamic>? _consultation;
  String? _loadError;

  // Messages in the order they were sent. _ids stops the same message appearing twice
  // (it can arrive from the history AND from the WebSocket).
  final List<Map<String, dynamic>> _messages = [];
  final Set<String> _ids = {};

  ChatSocket? _socket;
  ChatConnection _connection = ChatConnection.disconnected;
  bool _otherOnline = false;

  Timer? _ticker;
  Duration _serverOffset = Duration.zero; // server clock - phone clock
  String _state = '';

  String get _id => widget.appointmentPublicId;
  String? get _roomId => _consultation?['chatRoomPublicId'];
  String get _myId => _consultation?['myPublicId'] ?? '';

  DateTime get _serverNow => DateTime.now().add(_serverOffset);
  DateTime get _startsAt => DateTime.parse(_consultation!['startsAt']);
  DateTime get _endsAt => DateTime.parse(_consultation!['endsAt']);

  @override
  void initState() {
    super.initState();
    _load();
    // Every second: update the countdown, and notice when the slot starts or ends
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _socket?.close();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // ---------- Loading ----------

  Future<void> _load() async {
    try {
      final data = Map<String, dynamic>.from(await ApiService.get('chat/appointments/$_id'));
      final serverTime = DateTime.parse(data['serverTime']);
      _serverOffset = serverTime.difference(DateTime.now());
      _consultation = data;
      _state = data['state'];
      _otherOnline = (data['onlineUserPublicIds'] as List).contains(data['otherPublicId']);
      _loadError = null;

      await _loadHistory();

      // Connect while waiting too, so the chat is ready the second the slot starts
      if (_state == 'WAITING' || _state == 'LIVE') {
        _socket ??= ChatSocket(
          appointmentPublicId: _id,
          onEvent: _onEvent,
          onError: (message) {
            if (mounted) showMessage(context, message, error: true);
          },
          onState: (state) {
            if (mounted) setState(() => _connection = state);
          },
          onReconnected: _loadHistory, // fetch anything missed while offline
        )..connect();
      } else {
        _socket?.close();
        _socket = null;
      }
    } on ApiException catch (e) {
      _loadError = e.message;
    }
    if (mounted) setState(() {});
  }

  // Saved messages from MySQL (REST). Safe to call again: duplicates are skipped.
  Future<void> _loadHistory() async {
    if (_roomId == null) return;
    try {
      final List list = await ApiService.get('chat/rooms/$_roomId/messages');
      for (final item in list) {
        _addMessage(Map<String, dynamic>.from(item));
      }
      _markRead();
      if (mounted) setState(() {});
      _scrollToEnd();
    } on ApiException {
      // keep what we have
    }
  }

  void _tick() {
    if (_consultation == null || !mounted) return;
    // The slot started or ended on the server clock: ask the backend for the new state
    final shouldBeLive = _state == 'WAITING' && !_serverNow.isBefore(_startsAt);
    final shouldBeEnded = _state == 'LIVE' && !_serverNow.isBefore(_endsAt);
    if (shouldBeLive || shouldBeEnded) {
      _state = shouldBeEnded ? 'ENDED' : 'LIVE';
      _load();
    }
    setState(() {}); // repaint the countdown
  }

  // ---------- WebSocket events ----------

  void _onEvent(Map<String, dynamic> event) {
    if (!mounted) return;
    switch (event['type']) {
      case 'MESSAGE':
        final message = Map<String, dynamic>.from(event['message']);
        _addMessage(message);
        if (message['senderPublicId'] != _myId) _markRead();
        _scrollToEnd();
      case 'READ':
        final ids = (event['readMessagePublicIds'] as List).toSet();
        for (final m in _messages) {
          if (ids.contains(m['publicId'])) m['read'] = true;
        }
      case 'PRESENCE':
        _otherOnline =
            (event['onlineUserPublicIds'] as List).contains(_consultation?['otherPublicId']);
    }
    setState(() {});
  }

  void _addMessage(Map<String, dynamic> message) {
    if (_ids.add(message['publicId'])) {
      _messages.add(message);
      _messages.sort((a, b) => a['sentAt'].toString().compareTo(b['sentAt'].toString()));
    }
  }

  // Tell the backend I have seen the other person's messages
  Future<void> _markRead() async {
    final hasUnread = _messages.any((m) => m['senderPublicId'] != _myId && m['read'] != true);
    if (_roomId == null || !hasUnread) return;
    try {
      await ApiService.put('chat/rooms/$_roomId/read');
      for (final m in _messages) {
        if (m['senderPublicId'] != _myId) m['read'] = true;
      }
    } on ApiException {
      // not important
    }
  }

  // ---------- Sending ----------

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();

    // Normal way: WebSocket. The saved message comes back as a MESSAGE event.
    if (_socket != null && _socket!.send(text)) return;

    // No connection right now: use REST. The backend applies the same rules.
    try {
      final saved = await ApiService.post('chat/rooms/$_roomId/messages', {'message': text});
      _addMessage(Map<String, dynamic>.from(saved));
      if (mounted) setState(() {});
      _scrollToEnd();
    } on ApiException catch (e) {
      if (mounted) {
        _input.text = text; // give the text back so it is not lost
        showMessage(context, e.message, error: true);
      }
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    final c = _consultation;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: c == null
            ? const Text('Consultation')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c['otherName'] ?? 'Consultation'),
                  if (_state == 'LIVE' || _state == 'WAITING')
                    Text(
                      _otherOnline ? 'Online' : 'Not in the chat yet',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        color: _otherOnline ? colors.success : colors.secondaryText,
                      ),
                    ),
                ],
              ),
      ),
      body: c == null
          ? (_loadError == null ? const LoadingView() : ErrorView(message: _loadError!, onRetry: _load))
          : Column(
              children: [
                _scheduleBar(c),
                Expanded(child: _body()),
                if (_state == 'LIVE') _inputBar(),
              ],
            ),
    );
  }

  // Date, time slot and connection status
  Widget _scheduleBar(Map<String, dynamic> c) {
    final time = DateFormat('hh:mm a');
    final slot = '${DateFormat('dd MMM yyyy').format(_startsAt.toLocal())}  •  '
        '${time.format(_startsAt.toLocal())} - ${time.format(_endsAt.toLocal())}';

    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule, size: 16, color: colors.pink700),
              const SizedBox(width: 6),
              Expanded(child: Text(slot, style: const TextStyle(fontWeight: FontWeight.w600))),
              StatusChip(_state),
            ],
          ),
          if (_state == 'LIVE' || _state == 'WAITING') ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.circle, size: 9, color: _connectionColor),
                const SizedBox(width: 6),
                Text(_connectionText, style: const TextStyle(fontSize: 12, color: colors.secondaryText)),
                const Spacer(),
                if (_state == 'LIVE')
                  Text('Ends in ${_clock(_endsAt.difference(_serverNow))}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: colors.pink700)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Color get _connectionColor => switch (_connection) {
        ChatConnection.connected => colors.success,
        ChatConnection.disconnected => colors.error,
        _ => Colors.orange,
      };

  String get _connectionText => switch (_connection) {
        ChatConnection.connecting => 'Connecting...',
        ChatConnection.connected => 'Connected',
        ChatConnection.reconnecting => 'Reconnecting...',
        ChatConnection.disconnected => 'Disconnected',
      };

  Widget _body() {
    switch (_state) {
      case 'PAYMENT_PENDING':
        return _notice(Icons.payment, 'Payment not completed',
            'The chat opens only after the payment for this appointment is successful.');
      case 'AWAITING_DOCTOR':
        return _notice(Icons.hourglass_top, 'Waiting for the doctor',
            'The payment is done. The chat opens when the doctor accepts the appointment.');
      case 'CANCELLED':
        return _notice(Icons.event_busy, 'Appointment cancelled', 'This appointment was cancelled or rejected.');
      case 'WAITING':
        return _notice(
          Icons.timer_outlined,
          'Consultation starts in ${_clock(_startsAt.difference(_serverNow))}',
          'Starts at ${DateFormat('dd MMM yyyy, hh:mm a').format(_startsAt.toLocal())}.\n'
              'You can stay on this screen: the chat opens by itself.',
        );
      default: // LIVE or ENDED
        return Column(
          children: [
            if (_state == 'ENDED')
              Container(
                width: double.infinity,
                color: colors.pink50,
                padding: const EdgeInsets.all(10),
                child: const Text('Consultation time ended. You can still read the messages.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.pink900, fontWeight: FontWeight.w600)),
              ),
            Expanded(
              child: _messages.isEmpty
                  ? EmptyView(
                      icon: Icons.chat_bubble_outline,
                      message: _state == 'LIVE' ? 'Say hello to start the consultation.' : 'No messages.')
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.all(12),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) => _bubble(_messages[index]),
                    ),
            ),
          ],
        );
    }
  }

  Widget _notice(IconData icon, String title, String text) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: colors.pink300),
            const SizedBox(height: 16),
            Text(title,
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: colors.secondaryText)),
          ],
        ),
      ),
    );
  }

  Widget _bubble(Map<String, dynamic> m) {
    final mine = m['senderPublicId'] == _myId;
    final sentAt = DateTime.tryParse(m['sentAt'].toString());
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: mine ? colors.pink600 : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(mine ? 14 : 2),
            bottomRight: Radius.circular(mine ? 2 : 14),
          ),
          border: mine ? null : Border.all(color: colors.pink100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(m['message'] ?? '', style: TextStyle(color: mine ? Colors.white : colors.primaryText, fontSize: 14)),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(sentAt == null ? '' : DateFormat('hh:mm a').format(sentAt),
                    style: TextStyle(fontSize: 10, color: mine ? Colors.white70 : colors.secondaryText)),
                if (mine) ...[
                  const SizedBox(width: 4),
                  // one tick = sent and saved, two ticks = read by the other person
                  Icon(m['read'] == true ? Icons.done_all : Icons.done, size: 14, color: Colors.white70),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputBar() {
    return SafeArea(
      top: false,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _input,
                minLines: 1,
                maxLines: 4,
                maxLength: 2000,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: 'Type a message',
                  counterText: '',
                  filled: true,
                  fillColor: colors.lightGrey,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 6),
            CircleAvatar(
              backgroundColor: colors.pink600,
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 20),
                onPressed: _send,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 01:23:45 or 04:59
  String _clock(Duration d) {
    if (d.isNegative) d = Duration.zero;
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
    if (d.inDays > 0) return '${d.inDays}d ${two(h % 24)}h ${two(m)}m';
    return h > 0 ? '${two(h)}:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }
}
