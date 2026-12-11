import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/shared/consultation_chat.dart';
import 'package:herhealth/widgets/common.dart';

/// List of my consultation chats (one per accepted appointment), for patient and doctor.
/// GET /api/chat/rooms
class ChatRoomsScreen extends StatefulWidget {
  final bool showAppBar;

  const ChatRoomsScreen({super.key, this.showAppBar = true});

  @override
  State<ChatRoomsScreen> createState() => _ChatRoomsScreenState();
}

class _ChatRoomsScreenState extends State<ChatRoomsScreen> {
  final GlobalKey<AsyncViewState<List>> _view = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: widget.showAppBar ? AppBar(title: const Text('Consultation Chats')) : null,
      body: AsyncView<List>(
        key: _view,
        load: () async => await ApiService.get('chat/rooms') as List,
        builder: (context, rooms) {
          if (rooms.isEmpty) {
            return ListView(children: const [
              SizedBox(height: 120),
              EmptyView(
                icon: Icons.chat_bubble_outline,
                message: 'No chats yet.\nA chat appears when the doctor accepts an appointment.',
              ),
            ]);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rooms.length,
            itemBuilder: (context, index) {
              final room = rooms[index];
              final unread = room['unreadCount'] ?? 0;
              return AppCard(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConsultationChatScreen(appointmentPublicId: room['appointmentPublicId']),
                    ),
                  );
                  _view.currentState?.reload();
                },
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: colors.pink100,
                      child: Icon(Icons.person, color: colors.pink700),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(room['otherName'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          const SizedBox(height: 2),
                          Text(
                            room['lastMessage'] ?? 'Slot: ${formatDateTime(room['startsAt'])}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: colors.secondaryText),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        StatusChip(room['consultationState'] ?? ''),
                        if (unread > 0) ...[
                          const SizedBox(height: 6),
                          CircleAvatar(
                            radius: 10,
                            backgroundColor: colors.pink600,
                            child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 11)),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
