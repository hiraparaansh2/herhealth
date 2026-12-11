import 'package:flutter/material.dart';
import 'package:herhealth/shared/chat_rooms.dart';

/// "Chat With Doctor": the patient's consultation chats (shared/chat_rooms.dart).
class chatwithdoctor extends StatelessWidget {
  final bool showAppBar;

  const chatwithdoctor({super.key, this.showAppBar = false});

  @override
  Widget build(BuildContext context) {
    return ChatRoomsScreen(showAppBar: showAppBar);
  }
}
