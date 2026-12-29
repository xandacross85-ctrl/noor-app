import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'name_simple': nameSimple,
        'name_arabic': nameArabic,
        'verses_count': versesCount,
        'revelation_place': revelationPlace,
      };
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

  factory QuranVerse.fromJson(Map<String, dynamic> json) {
    final translations = json['translations'] as List<dynamic>?;
    final rawTrans = (translations != null && translations.isNotEmpty)
        ? ((translations.first as Map<String, dynamic>)['text'] as String? ?? '')
        : '';
    // Strip inline HTML footnote tags returned by Quran.com API
    final cleanTrans = rawTrans.replaceAll(RegExp(r'<[^>]*>'), '');
    return QuranVerse(
      verseKey: json['verse_key'] as String? ?? '',
      textUthmani: json['text_uthmani'] as String? ?? '',
      translation: cleanTrans,
    );
  }
}

enum QuranLanguage {
  english('English', 131), // Dr. Mustafa Khattab, The Clear Quran
  urdu('Urdu', 97), // Maulana Fateh Muhammad Jalandhari
  hindi('Hindi', 122); // Maulana Azizul Haque al-Umari

  const QuranLanguage(this.label, this.translationId);
  final String label;
  final int translationId;
}

/// Fetches verified Quran text & translations from Quran.com API v4.
/// No Quran text or translations are hardcoded in source.
class QuranService {
  QuranService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _chaptersCacheKey = 'quran_chapters_cache';
  static const _bookmarksKey = 'quran_bookmarks';
  static const _lastReadKey = 'quran_last_read_surah';

  Future<List<SurahInfo>> fetchChapters() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final uri = Uri.parse('https://api.quran.com/api/v4/chapters?language=en');
      final res = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        final list = (decoded['chapters'] as List<dynamic>)
            .map((e) => SurahInfo.fromJson(e as Map<String, dynamic>))
            .toList();
        await prefs.setString(
          _chaptersCacheKey,
          jsonEncode(list.map((c) => c.toJson()).toList()),
        );
        return list;
      }
    } catch (_) {}

    final cached = prefs.getString(_chaptersCacheKey);
    if (cached != null) {
      final list = (jsonDecode(cached) as List<dynamic>)
          .map((e) => SurahInfo.fromJson(e as Map<String, dynamic>))
          .toList();
      return list;
    }

    // Offline-first fallback: bundled 114-Surah metadata
    try {
      final assetRaw = await rootBundle.loadString('assets/quran_chapters.json');
      final decoded = jsonDecode(assetRaw) as Map<String, dynamic>;
      return (decoded['chapters'] as List<dynamic>)
          .map((e) => SurahInfo.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<List<QuranVerse>> fetchVerses(
    int chapterId,
    QuranLanguage language,
  ) async {
    final uri = Uri.parse(
      'https://api.quran.com/api/v4/verses/by_chapter/$chapterId'
      '?language=en&words=false&fields=text_uthmani'
      '&translations=${language.translationId}&per_page=50',
    );
    final res = await _client.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return const [];
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final list = decoded['verses'] as List<dynamic>? ?? const [];
    return list
        .map((e) => QuranVerse.fromJson(e as Map<String, dynamic>))
        .toList();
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
