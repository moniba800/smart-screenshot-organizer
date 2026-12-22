import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data.dart';

const _key = 'shots_v1';

/// Poori list phone mein save karta hai
Future<void> saveShots() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
      _key, jsonEncode(shots.map((s) => s.toJson()).toList()));
}

/// Pehle save kiya hua data wapis lata hai
Future<void> loadShots() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_key);
  if (raw == null) return; // pehli baar: demo data rehne do
  final list = jsonDecode(raw) as List;
  final loaded = list.map((e) => Shot.fromJson(e)).where((s) {
    return s.path == null || File(s.path!).existsSync();
  }).toList();
  shots
    ..clear()
    ..addAll(loaded);
}

/// Gallery ke Screenshots album se naye screenshots add karta hai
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

  // asli screenshots aa gaye to demo wale hata do
  if (shots.any((s) => s.path != null)) {
    shots.removeWhere((s) => s.path == null);
  }
  await saveShots();
  return true;
}