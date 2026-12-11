import 'package:flutter/material.dart';
import 'package:herhealth/colors.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/widgets/common.dart';

/// HEALTH TIPS: articles written by the admin in the admin panel.
/// GET /api/articles   (published articles, newest first)
class healthtips extends StatefulWidget {
  const healthtips({super.key});

  @override
  State<healthtips> createState() => _healthtipsState();
}

class _healthtipsState extends State<healthtips> {
  String _topic = ''; // '' = all topics

  static IconData iconFor(String topic) {
    final t = topic.toLowerCase();
    if (t.contains('nutri') || t.contains('diet') || t.contains('food')) return Icons.restaurant;
    if (t.contains('fit') || t.contains('exercise')) return Icons.fitness_center;
    if (t.contains('menstr') || t.contains('period')) return Icons.favorite;
    if (t.contains('mental') || t.contains('stress')) return Icons.self_improvement;
    if (t.contains('pregnan')) return Icons.pregnant_woman;
    if (t.contains('sleep') || t.contains('lifestyle')) return Icons.bedtime;
    if (t.contains('prevent') || t.contains('check')) return Icons.health_and_safety;
    return Icons.article_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Health Tips')),
      body: AsyncView<List>(
        load: () async => await ApiService.get('articles') as List,
        builder: (context, all) {
          if (all.isEmpty) {
            return ListView(children: const [
              SizedBox(height: 120),
              EmptyView(icon: Icons.article_outlined, message: 'No health tips yet. Please check again later.'),
            ]);
          }
          final topics = all.map((a) => a['topic'] as String).toSet().toList()..sort();
          final list = _topic.isEmpty ? all : all.where((a) => a['topic'] == _topic).toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (final t in ['', ...topics])
                    Padding(
                      padding: const EdgeInsets.only(right: 8, bottom: 8),
                      child: ChoiceChip(
                        label: Text(t.isEmpty ? 'All' : t),
                        selected: _topic == t,
                        selectedColor: colors.pink200,
                        onSelected: (_) => setState(() => _topic = t),
                      ),
                    ),
                ]),
              ),
              for (final a in list)
                AppCard(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ArticleScreen(article: Map<String, dynamic>.from(a))),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CircleAvatar(
                      backgroundColor: colors.pink100,
                      child: Icon(iconFor(a['topic'] ?? ''), color: colors.pink700),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(a['title'] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text(a['topic'] ?? '', style: const TextStyle(fontSize: 12, color: colors.pink700)),
                        const SizedBox(height: 4),
                        Text(a['summary'] ?? '', style: const TextStyle(color: colors.secondaryText, height: 1.4)),
                      ]),
                    ),
                    const Icon(Icons.chevron_right, color: colors.grey),
                  ]),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// One article, full text.
class ArticleScreen extends StatelessWidget {
  final Map<String, dynamic> article;

  const ArticleScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text(article['topic'] ?? 'Health tip')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(article['title'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(formatDate(article['createdAt']), style: const TextStyle(fontSize: 12, color: colors.secondaryText)),
          const SizedBox(height: 16),
          Text(article['summary'] ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.5)),
          const SizedBox(height: 12),
          Text(article['content'] ?? '', style: const TextStyle(fontSize: 15, height: 1.6)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: colors.pink50, borderRadius: BorderRadius.circular(10)),
            child: const Text(
              'This article is general information and does not replace advice from your doctor.',
              style: TextStyle(fontSize: 12, color: colors.secondaryText),
            ),
          ),
        ],
      ),
    );
  }
}
