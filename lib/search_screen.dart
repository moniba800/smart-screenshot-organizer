import 'package:flutter/material.dart';
import 'data.dart';
import 'smart_ocr.dart';
import 'storage.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String query = '';
  String? selectedCategory;
  bool scanning = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Shot> get results {
    final q = query.trim().toLowerCase();
    return shots.where((s) {
      final matchCategory =
          selectedCategory == null || s.category == selectedCategory;
      if (!matchCategory) return false;
      if (q.isEmpty) return true;
      final inTitle = s.title.toLowerCase().contains(q);
      final inTags = s.tags.any((t) => t.toLowerCase().contains(q));
      final inText = s.ocrText.toLowerCase().contains(q);
      return inTitle || inTags || inText;
    }).toList();
  }

  Future<void> scanAll() async {
    final pending =
        shots.where((s) => s.path != null && s.ocrText.isEmpty).length;
    if (pending == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nothing new to scan')),
      );
      return;
    }
    setState(() => scanning = true);
    final done = await analyzeAllMissing(shots);
    await saveShots();
    if (!mounted) return;
    setState(() => scanning = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Scanned $done screenshot(s)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = results;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        actions: [
          scanning
              ? const Padding(
            padding: EdgeInsets.all(14),
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.white),
            ),
          )
              : IconButton(
            tooltip: 'Scan text in screenshots',
            icon: const Icon(Icons.document_scanner),
            onPressed: scanAll,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
            decoration: const BoxDecoration(
              color: Colors.indigo,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(28),
              ),
            ),
            child: TextField(
              controller: _controller,
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                hintText: 'Search title, tag or text inside image',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    setState(() => query = '');
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: selectedCategory == null,
                    onSelected: (_) =>
                        setState(() => selectedCategory = null),
                  ),
                ),
                ...categories.map(
                      (c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: Icon(categoryIcons[c] ?? Icons.folder, size: 16),
                      label: Text(c),
                      selected: selectedCategory == c,
                      onSelected: (_) => setState(() => selectedCategory = c),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${items.length} result(s)',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search_off, size: 70, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('No screenshot found',
                      style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            )
                : ShotGrid(
              items: items,
              onChanged: () => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }
}