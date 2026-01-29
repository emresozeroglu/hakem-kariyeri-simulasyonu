import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class ScenarioStorage {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static List<Map<String, dynamic>> _cache = [];
  static DateTime? _cacheAt;

  /// ✅ 1 kere ısınma: aktif senaryoları cache'e alır
  static Future<void> warmUp({Duration ttl = const Duration(minutes: 5)}) async {
    // cache tazeyse tekrar çekme
    if (_cacheAt != null && DateTime.now().difference(_cacheAt!) < ttl && _cache.isNotEmpty) {
      return;
    }

    final snap = await _db
        .collection('scenarios')
        .where('active', isEqualTo: true)
        .get(const GetOptions(source: Source.server));

    _cache = snap.docs.map((d) {
      final data = Map<String, dynamic>.from(d.data());
      data['scenarioId'] = d.id;
      return data;
    }).toList();

    _cacheAt = DateTime.now();
  }

  /// ✅ Aktif senaryolardan rastgele 1 tane getirir (cache varsa ordan)
  static Future<Map<String, dynamic>?> getRandomActiveScenario() async {
    // önce cache dene
    if (_cache.isNotEmpty) {
      final r = Random();
      return _cache[r.nextInt(_cache.length)];
    }

    // cache boşsa server’dan çek
    final snap = await _db
        .collection('scenarios')
        .where('active', isEqualTo: true)
        .get(const GetOptions(source: Source.server));

    if (snap.docs.isEmpty) return null;

    final doc = snap.docs[Random().nextInt(snap.docs.length)];
    final data = Map<String, dynamic>.from(doc.data());
    data['scenarioId'] = doc.id;
    return data;
  }

  /// ✅ Firestore alanlarını oyunun beklediği standart hale getirir
  ///
  /// Firestore alanların:
  /// active, prompts(Array), selectionMode(single/multi),
  /// maxSelection, points, correctDecisions(Array), wrongDecisions(Array), videoUrl
  static Map<String, dynamic> normalizeScenario(Map<String, dynamic> raw) {
    List<String> asStringList(dynamic v) {
      if (v is List) return v.map((e) => e.toString()).toList();
      if (v is String && v.trim().isNotEmpty) return [v.trim()];
      return <String>[];
    }

    int asInt(dynamic v, {int fallback = 0}) {
      if (v is int) return v;
      if (v is double) return v.toInt();
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? fallback;
      return fallback;
    }

    // prompts -> random prompt seç
    final prompts = asStringList(raw['prompts']);
    final prompt = prompts.isNotEmpty
        ? prompts[Random().nextInt(prompts.length)]
        : "Tartışmalı bir pozisyon yaşandı.\nHakemin kararı ne olmalı?";

    final correctAnswers = asStringList(raw['correctDecisions']);
    final wrongAnswers = asStringList(raw['wrongDecisions']);

    final selectionMode = (raw['selectionMode'] ?? 'single').toString().toLowerCase().trim();
    final bool isMulti = selectionMode == 'multi' || correctAnswers.length > 1;

    int maxSelection = asInt(raw['maxSelection'], fallback: isMulti ? 2 : 1);
    if (!isMulti) maxSelection = 1;
    if (maxSelection < 1) maxSelection = 1;
    if (maxSelection > 2) maxSelection = 2; // şimdilik 1-2 destek

    // points alanı farklı şekillerde gelebilir diye esnek tuttum
    // points: {correct:10, wrong:-5} veya pointsCorrect/pointsWrong şeklinde
    int pointsCorrect = 10;
    int pointsWrong = -5;

    final points = raw['points'];
    if (points is Map) {
      pointsCorrect = asInt(points['correct'], fallback: pointsCorrect);
      pointsWrong = asInt(points['wrong'], fallback: pointsWrong);
    } else {
      pointsCorrect = asInt(raw['pointsCorrect'], fallback: pointsCorrect);
      pointsWrong = asInt(raw['pointsWrong'], fallback: pointsWrong);
    }

    // videoUrl
    final videoUrl = raw['videoUrl']?.toString();

    return {
      'scenarioId': (raw['scenarioId'] ?? raw['id'] ?? '').toString(),
      'videoUrl': videoUrl,
      'prompt': prompt,
      'correctAnswers': correctAnswers.isNotEmpty ? correctAnswers : ['Faul'], // fallback
      'wrongAnswers': wrongAnswers,
      'isMultiSelect': isMulti,
      'maxSelection': maxSelection,
      'pointsCorrect': pointsCorrect,
      'pointsWrong': pointsWrong,
    };
  }
}