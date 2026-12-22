import 'dart:io';
import 'package:flutter/material.dart';
import 'data.dart';

// Shows the screenshots of one category and lets the user add more.
class CategoryDetailScreen extends StatefulWidget {
  final String category;

  const CategoryDetailScreen({super.key, required this.category});

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  List<Shot> get items =>
      shots.where((s) => s.category == widget.category).toList();

  Future<void> _addShots() async {
    final added = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (_) => PickShotsScreen(category: widget.category),
      ),
    );
    if (!mounted) return;
    setState(() {});
    if (added != null && added > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added $added screenshot(s)')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = items;
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addShots,
        icon: const Icon(Icons.add_photo_alternate),
        label: const Text('Add screenshots'),
      ),
      body: list.isEmpty
          ? const Center(child: Text('No screenshots in this category'))
          : Padding(
        padding: const EdgeInsets.only(bottom: 70),
        child: ShotGrid(items: list, onChanged: () => setState(() {})),
      ),
    );
  }
}

// Lets the user select screenshots and move them into a category.
class PickShotsScreen extends StatefulWidget {
  final String category;

  const PickShotsScreen({super.key, required this.category});

  @override
  State<PickShotsScreen> createState() => _PickShotsScreenState();
}

class _PickShotsScreenState extends State<PickShotsScreen> {
  final Set<Shot> selected = {};

  // Screenshots that are not already in this category.
  List<Shot> get candidates =>
      shots.where((s) => s.category != widget.category).toList();

  void _confirm() {
    for (final s in selected) {
      s.category = widget.category;
      s.icon = categoryIcons[widget.category] ?? Shot.iconFor(widget.category);
      s.color = Shot.colorFor(widget.category);
    }
    Navigator.pop(context, selected.length);
  }

  @override
  Widget build(BuildContext context) {
    final list = candidates;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          selected.isEmpty
              ? 'Select screenshots'
              : '${selected.length} selected',
        ),
        actions: [
          TextButton(
            onPressed: selected.isEmpty ? null : _confirm,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.white54,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
      body: list.isEmpty
          ? const Center(
        child: Text('All screenshots are already in this category'),
      )
          : GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: list.length,
        itemBuilder: (context, i) {
          final s = list[i];
          final isSelected = selected.contains(s);
          return GestureDetector(
            onTap: () => setState(() {
              if (isSelected) {
                selected.remove(s);
              } else {
                selected.add(s);
              }
            }),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  s.path != null
                      ? Image.file(
                    File(s.path!),
                    fit: BoxFit.cover,
                    cacheWidth: 300,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.image),
                    ),
                  )
                      : Container(
                    color: s.color.shade100,
                    child: Icon(s.icon, size: 36, color: s.color),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      color: Colors.black54,
                      padding: const EdgeInsets.all(3),
                      child: Text(
                        s.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                  if (isSelected)
                    Container(
                      color: Colors.indigo.withValues(alpha: 0.45),
                      child: const Center(
                        child: Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}