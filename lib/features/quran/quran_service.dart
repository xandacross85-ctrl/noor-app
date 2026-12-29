import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

class SurahInfo {
  const SurahInfo({
    required this.id,
    required this.nameSimple,
    required this.nameArabic,
    required this.versesCount,
    required this.revelationPlace,
  });

  final int id;
  final String nameSimple;
  final String nameArabic;
  final int versesCount;
  final String revelationPlace;

  factory SurahInfo.fromJson(Map<String, dynamic> json) => SurahInfo(
        id: json['id'] as int,
        nameSimple: json['name_simple'] as String? ?? 'Surah ${json['id']}',
        nameArabic: json['name_arabic'] as String? ?? '',
        versesCount: (json['verses_count'] as num?)?.toInt() ?? 0,
        revelationPlace: json['revelation_place'] as String? ?? '',
      );
}

class QuranVerse {
  const QuranVerse({
    required this.verseKey,
    required this.textUthmani,
    required this.translation,
  });

  final String verseKey;
  final String textUthmani;
  final String translation;
}

enum QuranLanguage {
  english('English', 'en'),
  urdu('Urdu', 'ur'),
  hindi('Hindi', 'hi');

  const QuranLanguage(this.label, this.code);
  final String label;
  final String code;
}

/// 100% offline-first Quran service backed by bundled verified assets:
/// - Arabic Uthmani: quran-uthmani (AlQuran.cloud)
/// - English: en.sahih
/// - Urdu: ur.jalandhry
/// - Hindi: hi.hindi
class QuranService {
  QuranService();

  static const _bookmarksKey = 'quran_bookmarks';
  static const _lastReadKey = 'quran_last_read_surah';

  static Map<String, List<String>>? _arCache;
  static final Map<String, Map<String, List<String>>> _transCache = {};

  Future<Map<String, List<String>>> _loadEdition(String code) async {
    if (code == 'ar' && _arCache != null) return _arCache!;
    if (_transCache.containsKey(code)) return _transCache[code]!;

    final raw = await rootBundle.loadString('assets/quran/$code.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final parsed = <String, List<String>>{
      for (final entry in decoded.entries)
        entry.key: (entry.value as List<dynamic>).cast<String>(),
    };

    if (code == 'ar') {
      _arCache = parsed;
    } else {
      _transCache[code] = parsed;
    }
    return parsed;
  }

  Future<List<SurahInfo>> fetchChapters() async {
    final assetRaw = await rootBundle.loadString('assets/quran_chapters.json');
    final decoded = jsonDecode(assetRaw) as Map<String, dynamic>;
    return (decoded['chapters'] as List<dynamic>)
        .map((e) => SurahInfo.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<QuranVerse>> fetchVerses(
    int chapterId,
    QuranLanguage language,
  ) async {
    final key = chapterId.toString();
    final arMap = await _loadEdition('ar');
    final trMap = await _loadEdition(language.code);
    final arList = arMap[key] ?? const [];
    final trList = trMap[key] ?? const [];

    return List.generate(arList.length, (i) {
      return QuranVerse(
        verseKey: '$chapterId:${i + 1}',
        textUthmani: arList[i],
        translation: i < trList.length ? trList[i] : '',
      );
    });
  }

  Future<Set<int>> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_bookmarksKey) ?? const [];
    return raw.map((s) => int.tryParse(s) ?? -1).where((i) => i > 0).toSet();
  }

  Future<void> toggleBookmark(int chapterId) async {
    final prefs = await SharedPreferences.getInstance();
    final set = await loadBookmarks();
    if (!set.add(chapterId)) {
      set.remove(chapterId);
    }
    await prefs.setStringList(
      _bookmarksKey,
      set.map((e) => e.toString()).toList(),
    );
  }

  Future<int?> loadLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_lastReadKey);
  }

  Future<void> saveLastRead(int chapterId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastReadKey, chapterId);
  }
}
