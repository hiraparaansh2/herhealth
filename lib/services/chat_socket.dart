import 'dart:convert';

import 'package:herhealth/services/api_service.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

enum ChatConnection { connecting, connected, reconnecting, disconnected }

/// LIVE CHAT CONNECTION for ONE appointment (STOMP over WebSocket).
///
///   connects to    ws://<server>/ws   and logs in with the Firebase ID token
///                  (sent inside the STOMP CONNECT frame, never in the URL)
///   listens on     /topic/chat/{appointmentPublicId}     -> [onEvent]
///   own errors     /user/queue/errors                    -> [onError]
///   sends to       /app/chat/{appointmentPublicId}/send
///
/// If the network drops, the client reconnects by itself every 3 seconds and
/// [onReconnected] fires, so the screen can reload the history and miss nothing.
/// The backend decides whether a message is allowed (paid + inside the time slot).
class ChatSocket {
  final String appointmentPublicId;
  final void Function(Map<String, dynamic> event) onEvent;
  final void Function(String message) onError;
  final void Function(ChatConnection state) onState;
  final void Function() onReconnected;

  StompClient? _client;
  bool _closed = false;
  bool _wasConnected = false;

  ChatSocket({
    required this.appointmentPublicId,
    required this.onEvent,
    required this.onError,
    required this.onState,
    required this.onReconnected,
  });

  bool get isConnected => _client?.connected ?? false;

  void connect() {
    _closed = false;
    onState(ChatConnection.connecting);
    _client = StompClient(
      config: StompConfig(
        url: ApiService.webSocketUrl,
        reconnectDelay: const Duration(seconds: 3),
        heartbeatIncoming: const Duration(seconds: 10),
        heartbeatOutgoing: const Duration(seconds: 10),
        // A fresh token for every (re)connection: tokens expire after one hour
        beforeConnect: () async {
          final token = await ApiService.idToken();
          _client?.config.stompConnectHeaders?['Authorization'] = 'Bearer $token';
        },
        stompConnectHeaders: <String, String>{},
        onConnect: _onConnect,
        onStompError: (frame) =>
            onError(frame.headers['message'] ?? 'The chat connection was refused'),
        onWebSocketError: (_) => _lost(),
        onWebSocketDone: _lost,
        onDisconnect: (_) => _lost(),
      ),
    )..activate();
  }

  void _onConnect(StompFrame frame) {
    _client!.subscribe(
      destination: '/user/queue/errors',
      callback: (f) => onError(_decode(f.body)['message']?.toString() ?? 'Message not sent'),
    );
    _client!.subscribe(
      destination: '/topic/chat/$appointmentPublicId',
      callback: (f) => onEvent(_decode(f.body)),
    );
    onState(ChatConnection.connected);
    if (_wasConnected) onReconnected();
    _wasConnected = true;
  }

  void _lost() {
    if (_closed) return;
    onState(_wasConnected ? ChatConnection.reconnecting : ChatConnection.connecting);
  }

  /// Returns false when there is no connection right now (the screen then uses REST).
  bool send(String text) {
    if (!isConnected) return false;
    _client!.send(
      destination: '/app/chat/$appointmentPublicId/send',
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'message': text}),
    );
    return true;
  }

  void close() {
    _closed = true;
    _client?.deactivate();
    _client = null;
    onState(ChatConnection.disconnected);
  }

  Map<String, dynamic> _decode(String? body) {
    try {
      return Map<String, dynamic>.from(jsonDecode(body ?? '{}'));
    } catch (_) {
      return {};
    }
  }
}
