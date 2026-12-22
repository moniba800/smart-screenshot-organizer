import 'dart:io';
import 'package:flutter/material.dart';
import 'app_state.dart';
import 'category_detail_screen.dart';
import 'screenshot_detail_screen.dart';

class Shot {
  String title;
  String category;
  IconData icon;
  MaterialColor color;
  List<String> tags;
  String? path; // asli screenshot ki file ka raasta
  String ocrText; // Girl B isay use karegi

  Shot(
      this.title,
      this.category,
      this.icon,
      this.color, {
        List<String>? tags,
        this.path,
        this.ocrText = '',
      }) : tags = tags ?? [];

  String get name => title;

  // Category ke hisaab se icon aur rang
  static IconData iconFor(String c) {
    switch (c) {
      case 'Chats':
        return Icons.chat;
      case 'Receipts':
        return Icons.receipt_long;
      case 'Study':
        return Icons.menu_book;
      case 'Memes':
        return Icons.emoji_emotions;
      default:
        return Icons.image;
    }
  }

  static MaterialColor colorFor(String c) {
    switch (c) {
      case 'Chats':
        return Colors.green;
      case 'Receipts':
        return Colors.orange;
      case 'Study':
        return Colors.blue;
      case 'Memes':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'category': category,
    'tags': tags,
    'path': path,
    'ocrText': ocrText,
  };

  factory Shot.fromJson(Map<String, dynamic> j) => Shot(
    j['title'],
    j['category'],
    iconFor(j['category']),
    colorFor(j['category']),
    tags: List<String>.from(j['tags'] ?? []),
    path: j['path'],
    ocrText: j['ocrText'] ?? '',
  );
}

// Categories (categories screen inhein add/edit/delete karti hai)
final List<String> categories = [
  'Chats',
  'Receipts',
  'Study',
  'Memes',
  'Others',
];

final Map<String, IconData> categoryIcons = {
  'Chats': Icons.chat,
  'Receipts': Icons.receipt_long,
  'Study': Icons.school,
  'Memes': Icons.emoji_emotions,
  'Others': Icons.image,
};

// Demo screenshots
final List<Shot> shots = [
  Shot('Chat with Ali', 'Chats', Icons.chat, Colors.green),
  Shot('Bank Receipt', 'Receipts', Icons.receipt_long, Colors.orange),
  Shot('Flutter Tutorial', 'Study', Icons.menu_book, Colors.blue),
  Shot('Funny Meme', 'Memes', Icons.emoji_emotions, Colors.purple),
  Shot('Online Order', 'Receipts', Icons.shopping_bag, Colors.deepOrange),
  Shot('Group Chat', 'Chats', Icons.groups, Colors.teal),
  Shot('Exam Notes', 'Study', Icons.edit_note, Colors.indigo),
  Shot('Cat Meme', 'Memes', Icons.pets, Colors.pink),
];

// Screenshots ki grid (Home screen aur dusri screens istemal karti hain)
class ShotGrid extends StatelessWidget {
  final List<Shot> items;
  final VoidCallback onChanged;

  const ShotGrid({super.key, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    // Settings ke sortBy ke hisaab se tarteeb
    final sorted = [...items];
    if (sortBy == 'category') {
      sorted.sort((a, b) => a.category.compareTo(b.category));
    } else {
      sorted.sort(
              (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.95,
      ),
      itemCount: sorted.length,
      itemBuilder: (context, i) {
        final shot = sorted[i];
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ScreenshotDetailScreen(shot: shot),
              ),
            );
            onChanged();
          },
          child: Container(
            decoration: BoxDecoration(
              color: shot.color.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Expanded(
                  child: shot.path != null
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      File(shot.path!),
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Icon(shot.icon,
                          size: 40, color: shot.color),
                    ),
                  )
                      : Center(
                    child: Icon(shot.icon, size: 44, color: shot.color),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  shot.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 28,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black87,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      textStyle: const TextStyle(fontSize: 11),
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CategoryDetailScreen(category: shot.category),
                        ),
                      );
                      onChanged();
                    },
                    child: Text(shot.category),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}