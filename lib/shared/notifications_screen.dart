import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/widgets/common.dart';

/// In-app notifications of the logged-in patient or doctor.
/// GET /api/notifications · PUT /api/notifications/{id}/read · PUT /api/notifications/read-all
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final GlobalKey<AsyncViewState<List>> _view = GlobalKey();

  static const _icons = {
    'APPOINTMENT': Icons.event,
    'PAYMENT': Icons.payment,
    'CHAT': Icons.chat,
    'PRESCRIPTION': Icons.description,
    'REVIEW': Icons.star,
    'COMPLAINT': Icons.report_problem,
    'GENERAL': Icons.notifications,
  };

  Future<void> _markAll() async {
    try {
      await ApiService.put('notifications/read-all');
      _view.currentState?.reload();
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
  }

  Future<void> _markOne(Map n) async {
    if (n['read'] == true) return;
    try {
      await ApiService.put('notifications/${n['publicId']}/read');
      _view.currentState?.reload();
    } on ApiException {
      // not important
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [TextButton(onPressed: _markAll, child: const Text('Mark all read'))],
      ),
      body: AsyncView<List>(
        key: _view,
        load: () async => await ApiService.get('notifications') as List,
        builder: (context, list) {
          if (list.isEmpty) {
            return ListView(children: const [
              SizedBox(height: 120),
              EmptyView(icon: Icons.notifications_none, message: 'No notifications yet.'),
            ]);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final n = list[index];
              final unread = n['read'] != true;
              return AppCard(
                onTap: () => _markOne(n),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: unread ? colors.pink100 : colors.lightGrey,
                      child: Icon(_icons[n['type']] ?? Icons.notifications,
                          size: 18, color: unread ? colors.pink700 : colors.grey),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n['title'] ?? '',
                              style: TextStyle(fontWeight: unread ? FontWeight.w700 : FontWeight.w500)),
                          const SizedBox(height: 2),
                          Text(n['message'] ?? ''),
                          const SizedBox(height: 4),
                          Text(formatDateTime(n['createdAt']),
                              style: const TextStyle(fontSize: 11, color: colors.secondaryText)),
                        ],
                      ),
                    ),
                    if (unread) const Icon(Icons.circle, size: 9, color: colors.pink600),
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

/// Bell icon with the unread count. GET /api/notifications/unread-count
class NotificationBell extends StatefulWidget {
  final Color color;

  const NotificationBell({super.key, this.color = Colors.black87});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await ApiService.get('notifications/unread-count');
      // The backend answers either a number or {"count": n}
      final value = data is Map ? (data['count'] ?? data['unreadCount'] ?? 0) : data;
      if (mounted) setState(() => _count = (value as num).toInt());
    } catch (_) {
      // leave the old count
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Notifications',
      icon: Badge(
        isLabelVisible: _count > 0,
        label: Text('$_count'),
        child: Icon(Icons.notifications, size: 28, color: widget.color),
      ),
      onPressed: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
        _load();
      },
    );
  }
}
