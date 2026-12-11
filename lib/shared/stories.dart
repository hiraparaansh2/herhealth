import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/services/session.dart';
import 'package:herhealth/widgets/common.dart';

/// COMMUNITY STORIES: patients share experiences to support each other.
///
///   "Community"  stories the admin approved (patients and doctors can read them)
///   "My stories" the patient's own stories with their status (PENDING / APPROVED / REJECTED)
///
/// A new story is not public until the admin approves it in the admin panel.
/// Anonymous stories never show the author's name to other users.
///
/// GET /api/stories   GET /api/stories/my   POST /api/stories   DELETE /api/stories/{id}
class CommunityStoriesScreen extends StatefulWidget {
  const CommunityStoriesScreen({super.key});

  @override
  State<CommunityStoriesScreen> createState() => _CommunityStoriesScreenState();
}

class _CommunityStoriesScreenState extends State<CommunityStoriesScreen> {
  final GlobalKey<AsyncViewState<List>> _community = GlobalKey();
  final GlobalKey<AsyncViewState<List>> _mine = GlobalKey();

  Future<void> _write() async {
    final sent = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const _WriteStoryScreen()));
    if (sent == true) _mine.currentState?.reload();
  }

  Future<void> _delete(Map story) async {
    if (!await confirm(context, 'Delete story?', '"${story['title']}" will be removed.')) return;
    try {
      await ApiService.delete('stories/${story['publicId']}');
      if (mounted) showMessage(context, 'Story deleted');
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    }
    _mine.currentState?.reload();
    _community.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    // Doctors only read; patients also get the "My stories" tab and the write button
    if (!Session.isPatient) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('Community Stories')),
        body: _list(_community, 'stories', 'No stories yet.'),
      );
    }
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          title: const Text('Community Stories'),
          bottom: const TabBar(
            labelColor: colors.pink700,
            indicatorColor: colors.pink700,
            tabs: [Tab(text: 'Community'), Tab(text: 'My stories')],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _write,
          backgroundColor: colors.pink700,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.edit),
          label: const Text('Share your story'),
        ),
        body: TabBarView(children: [
          _list(_community, 'stories', 'No stories yet. Be the first to share yours.'),
          _list(_mine, 'stories/my', 'You have not shared a story yet.', showStatus: true),
        ]),
      ),
    );
  }

  Widget _list(GlobalKey<AsyncViewState<List>> key, String endpoint, String emptyText, {bool showStatus = false}) {
    return AsyncView<List>(
      key: key,
      load: () async => await ApiService.get(endpoint) as List,
      builder: (context, list) {
        if (list.isEmpty) {
          return ListView(children: [
            const SizedBox(height: 120),
            EmptyView(icon: Icons.forum_outlined, message: emptyText),
          ]);
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final s = list[index];
            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(s['title'] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    if (showStatus) StatusChip(s['status']),
                  ]),
                  const SizedBox(height: 2),
                  Text(
                    '${s['mine'] == true ? 'You${s['anonymous'] == true ? ' (shown as Anonymous)' : ''}' : s['authorName']}'
                    ' • ${formatDate(s['createdAt'])}',
                    style: const TextStyle(fontSize: 12, color: colors.secondaryText),
                  ),
                  const SizedBox(height: 8),
                  Text(s['content'] ?? '', style: const TextStyle(height: 1.5)),
                  if (s['mine'] == true)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _delete(s),
                        icon: const Icon(Icons.delete_outline, size: 18, color: colors.error),
                        label: const Text('Delete', style: TextStyle(color: colors.error)),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _WriteStoryScreen extends StatefulWidget {
  const _WriteStoryScreen();

  @override
  State<_WriteStoryScreen> createState() => _WriteStoryScreenState();
}

class _WriteStoryScreenState extends State<_WriteStoryScreen> {
  final GlobalKey<FormState> _form = GlobalKey();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _content = TextEditingController();
  bool _anonymous = true;
  bool _sending = false;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sending = true);
    try {
      await ApiService.post('stories', {
        'title': _title.text.trim(),
        'content': _content.text.trim(),
        'anonymous': _anonymous,
      });
      if (!mounted) return;
      showMessage(context, 'Thank you! Your story will appear after the admin approves it.');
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
    const decoration = InputDecoration(border: OutlineInputBorder(), filled: true, fillColor: Colors.white);
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Share your story')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Your experience can help another woman feel less alone. '
              'Please do not include phone numbers, addresses or other private details.',
              style: TextStyle(color: colors.secondaryText),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _title,
              maxLength: 150,
              decoration: decoration.copyWith(labelText: 'Title'),
              validator: (v) => (v ?? '').trim().length < 3 ? 'At least 3 characters' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _content,
              maxLines: 9,
              maxLength: 5000,
              decoration: decoration.copyWith(labelText: 'Your story', alignLabelWithHint: true),
              validator: (v) => (v ?? '').trim().length < 20 ? 'Please write at least 20 characters' : null,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _anonymous,
              activeThumbColor: colors.pink700,
              title: const Text('Post anonymously'),
              subtitle: Text(_anonymous ? 'Other users will see "Anonymous"' : 'Other users will see your name'),
              onChanged: (v) => setState(() => _anonymous = v),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _sending ? null : _send,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.pink700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(_sending ? 'Sending...' : 'Send for approval'),
            ),
          ],
        ),
      ),
    );
  }
}
