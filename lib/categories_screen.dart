import 'package:flutter/material.dart';
import 'data.dart';
import 'category_detail_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  // Real number of screenshots in a category.
  int _count(String c) => shots.where((s) => s.category == c).length;

  Future<String?> _askName(String title, [String initial = '']) {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Category name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _msg(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _add() async {
    final name = await _askName('New category');
    if (name == null || name.isEmpty) return;
    if (categories.any((c) => c.toLowerCase() == name.toLowerCase())) {
      _msg('This category already exists');
      return;
    }
    setState(() {
      categories.add(name);
      categoryIcons[name] = Icons.folder;
    });
  }

  Future<void> _rename(String old) async {
    if (old == 'Others') {
      _msg('Others cannot be renamed');
      return;
    }
    final name = await _askName('Rename category', old);
    if (name == null || name.isEmpty || name == old) return;
    if (categories.any((c) => c.toLowerCase() == name.toLowerCase())) {
      _msg('This category already exists');
      return;
    }
    setState(() {
      final i = categories.indexOf(old);
      categories[i] = name;
      categoryIcons[name] = categoryIcons[old] ?? Icons.folder;
      categoryIcons.remove(old);
      for (final s in shots) {
        if (s.category == old) s.category = name;
      }
    });
  }

  Future<void> _delete(String c) async {
    if (c == 'Others') {
      _msg('Others cannot be deleted');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete category?'),
        content: Text('Screenshots in "$c" will move to Others.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() {
      for (final s in shots) {
        if (s.category == c) {
          s.category = 'Others';
          s.icon = Shot.iconFor('Others');
          s.color = Shot.colorFor('Others');
        }
      }
      categories.remove(c);
      categoryIcons.remove(c);
    });
  }

  void _options(String c) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Rename'),
              onTap: () {
                Navigator.pop(ctx);
                _rename(c);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete'),
              onTap: () {
                Navigator.pop(ctx);
                _delete(c);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('New'),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 0.9,
        ),
        itemCount: categories.length,
        itemBuilder: (context, i) {
          final c = categories[i];
          final color = Shot.colorFor(c) == Colors.grey && c != 'Others'
              ? Colors.indigo
              : Shot.colorFor(c);
          final icon = categoryIcons[c] ?? Icons.folder;
          final n = _count(c);
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color.shade400, color.shade800],
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryDetailScreen(category: c),
                    ),
                  );
                  setState(() {});
                },
                onLongPress: () => _options(c),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.25),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, color: Colors.white, size: 28),
                          ),
                          GestureDetector(
                            onTap: () => _options(c),
                            child: const Icon(Icons.more_vert,
                                color: Colors.white),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        c,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          n == 1 ? '1 screenshot' : '$n screenshots',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}