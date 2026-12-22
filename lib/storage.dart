import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data.dart';
import 'smart_ocr.dart';

const _key = 'shots_v1';
const _catKey = 'categories_v1';
bool _loaded = false;
String _lastSaved = '';

Future<void> saveShots() async {
  if (!_loaded) return;
  try {
    final data = jsonEncode(shots.map((s) => s.toJson()).toList());
    final cats = jsonEncode(categories);
    if ('$data|$cats' == _lastSaved) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, data);
    await prefs.setString(_catKey, cats);
    _lastSaved = '$data|$cats';
  } catch (_) {}
}

Future<void> loadShots() async {
  try {
    final prefs = await SharedPreferences.getInstance();

    final rawCats = prefs.getString(_catKey);
    if (rawCats != null) {
      final saved = List<String>.from(jsonDecode(rawCats) as List);
      if (saved.isNotEmpty) {
        categories
          ..clear()
          ..addAll(saved);
      }
    }
    for (final c in categories) {
      categoryIcons.putIfAbsent(c, () => Icons.folder);
    }

    final raw = prefs.getString(_key);
    if (raw != null) {
      final list = jsonDecode(raw) as List;
      final loaded = list
          .map((e) => Shot.fromJson(Map<String, dynamic>.from(e)))
          .where((s) => s.path == null || File(s.path!).existsSync())
          .toList();
      shots
        ..clear()
        ..addAll(loaded);
    }
  } catch (_) {}
  _loaded = true;
}

Future<bool> importFromGallery() async {
  final ps = await PhotoManager.requestPermissionExtend();
  if (!ps.hasAccess) return false;

  final albums = await PhotoManager.getAssetPathList(type: RequestType.image);
  final shotAlbums =
  albums.where((a) => a.name.toLowerCase().contains('screenshot')).toList();
  if (shotAlbums.isEmpty) {
    debugPrint('ALBUMS: ${albums.map((a) => a.name).toList()}');
    return false;
  }

  final assets = await shotAlbums.first.getAssetListPaged(page: 0, size: 60);
  final known = shots.map((s) => s.path).toSet();

  for (final a in assets) {
    final file = await a.file;
    if (file == null || known.contains(file.path)) continue;
    shots.add(Shot(
      a.title ?? 'Screenshot',
      'Others',
      Shot.iconFor('Others'),
      Shot.colorFor('Others'),
      path: file.path,
    ));
  }

  if (shots.any((s) => s.path != null)) {
    shots.removeWhere((s) => s.path == null);
  }
  await saveShots();
  return true;
}

final Set<String> _attempted = {};
bool _scanning = false;

Future<void> _autoScan() async {
  if (_scanning) return;
  final pending = shots
      .where((s) =>
  s.path != null && s.ocrText.isEmpty && !_attempted.contains(s.path))
      .toList();
  if (pending.isEmpty) return;
  _scanning = true;
  try {
    for (final s in pending) {
      _attempted.add(s.path!);
      await analyzeShot(s);
    }
  } finally {
    _scanning = false;
  }
}

class SaveOnPause with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      saveShots();
    }
  }
}

Timer? _timer;

void startBackgroundWork() {
  WidgetsBinding.instance.addObserver(SaveOnPause());
  _timer?.cancel();
  _timer = Timer.periodic(const Duration(seconds: 3), (_) async {
    await _autoScan();
    await saveShots();
  });
}