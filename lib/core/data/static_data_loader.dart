import 'dart:convert';

import 'package:flutter/services.dart';

import 'static_models.dart';

/// Typed asset loaders for static datasets extracted from `reference_web/app.js`.
class StaticDataLoader {
  StaticDataLoader({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  List<DailyVerse>? _dailyVerses;
  Map<String, List<DhikrItem>>? _adhkar;
  DuasCatalog? _duas;
  SeerahCatalog? _seerah;
  List<PodcastItem>? _podcasts;

  Future<List<DailyVerse>> loadDailyVerses() async {
    if (_dailyVerses != null) return _dailyVerses!;
    final raw = await _bundle.loadString('assets/data/daily_verses.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _dailyVerses = list
        .map((e) => DailyVerse.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _dailyVerses!;
  }

  Future<Map<String, List<DhikrItem>>> loadAdhkar() async {
    if (_adhkar != null) return _adhkar!;
    final raw = await _bundle.loadString('assets/data/adhkar.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;
    _adhkar = map.map(
      (cat, list) => MapEntry(
        cat,
        (list as List<dynamic>)
            .map((e) => DhikrItem.fromJson(e as Map<String, dynamic>))
            .toList(growable: false),
      ),
    );
    return _adhkar!;
  }

  Future<DuasCatalog> loadDuas() async {
    if (_duas != null) return _duas!;
    final raw = await _bundle.loadString('assets/data/duas.json');
    _duas = DuasCatalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    return _duas!;
  }

  Future<SeerahCatalog> loadSeerah() async {
    if (_seerah != null) return _seerah!;
    final raw = await _bundle.loadString('assets/data/seerah.json');
    _seerah = SeerahCatalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    return _seerah!;
  }

  Future<List<PodcastItem>> loadPodcasts() async {
    if (_podcasts != null) return _podcasts!;
    final raw = await _bundle.loadString('assets/data/podcasts.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _podcasts = list
        .map((e) => PodcastItem.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _podcasts!;
  }
}
