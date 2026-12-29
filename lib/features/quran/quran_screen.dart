import 'package:flutter/material.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/theme/noor_theme.dart';
import '../../core/widgets/glass.dart';
import 'quran_service.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key, required this.reducedBlur});

  final bool reducedBlur;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final QuranService _service = QuranService();
  final TextEditingController _searchCtrl = TextEditingController();

  List<SurahInfo> _chapters = const [];
  Set<int> _bookmarks = const {};
  int? _lastRead;
  QuranLanguage _language = QuranLanguage.english;
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final chapters = await _service.fetchChapters();
    final bookmarks = await _service.loadBookmarks();
    final lastRead = await _service.loadLastRead();
    if (!mounted) return;
    setState(() {
      _chapters = chapters;
      _bookmarks = bookmarks;
      _lastRead = lastRead;
      _loading = false;
    });
  }

  Future<void> _openSurah(SurahInfo surah) async {
    await _service.saveLastRead(surah.id);
    if (mounted) {
      setState(() => _lastRead = surah.id);
    }
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xF0171C24),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) => _SurahReaderSheet(
        surah: surah,
        language: _language,
        service: _service,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _chapters.where((s) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return s.nameSimple.toLowerCase().contains(q) ||
          s.id.toString() == q;
    }).toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
        physics: const BouncingScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quran',
                  style: NoorTheme.outfit(
                    fontSize: 32,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Source: Quran.com API v4 • English, Urdu & Hindi',
                  style: NoorTheme.outfit(
                    fontSize: 13,
                    color: NoorColors.creamMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GlassCard(
            reducedBlur: widget.reducedBlur,
            radius: 24,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim()),
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Search surah name or number...',
                hintStyle: TextStyle(color: Color(0x99FFFFFF)),
                icon: Icon(Icons.search_rounded, color: Colors.white70),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: QuranLanguage.values.map((lang) {
                final selected = lang == _language;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(lang.label),
                    selected: selected,
                    selectedColor: NoorColors.mint,
                    labelStyle: TextStyle(
                      color: selected ? NoorColors.mintDarkText : Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                    backgroundColor: NoorColors.glassFill,
                    onSelected: (_) => setState(() => _language = lang),
                  ),
                );
              }).toList(),
            ),
          ),
          if (_lastRead != null) ...[
            const SizedBox(height: 12),
            GlassCard(
              reducedBlur: widget.reducedBlur,
              radius: 24,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.bookmark_rounded, color: NoorColors.gold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Last read: Surah $_lastRead',
                      style: NoorTheme.outfit(fontWeight: FontWeight.w500),
                    ),
                  ),
                  Text(
                    'Tap to continue',
                    style: NoorTheme.outfit(
                      fontSize: 12,
                      color: NoorColors.creamMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: CircularProgressIndicator(color: NoorColors.mint),
              ),
            )
          else if (filtered.isEmpty)
            GlassCard(
              reducedBlur: widget.reducedBlur,
              child: Text(
                'Unable to load surah list offline. Connect once to cache chapters from Quran.com API v4.',
                style: NoorTheme.outfit(color: NoorColors.creamMuted),
              ),
            )
          else
            ...filtered.map((surah) {
              final bookmarked = _bookmarks.contains(surah.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  reducedBlur: widget.reducedBlur,
                  radius: 24,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  onTap: () => _openSurah(surah),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: NoorColors.glassFillStrong,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${surah.id}',
                          style: NoorTheme.outfit(fontWeight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              surah.nameSimple,
                              style: NoorTheme.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '${surah.versesCount} verses • ${surah.revelationPlace}',
                              style: NoorTheme.outfit(
                                fontSize: 12,
                                color: NoorColors.creamMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        surah.nameArabic,
                        style: NoorTheme.arabic(
                          fontSize: 20,
                          color: NoorColors.cream,
                          height: 1.2,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          bookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          color: bookmarked ? NoorColors.gold : Colors.white70,
                        ),
                        onPressed: () async {
                          await _service.toggleBookmark(surah.id);
                          final updated = await _service.loadBookmarks();
                          if (mounted) setState(() => _bookmarks = updated);
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _SurahReaderSheet extends StatelessWidget {
  const _SurahReaderSheet({
    required this.surah,
    required this.language,
    required this.service,
  });

  final SurahInfo surah;
  final QuranLanguage language;
  final QuranService service;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) => Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0x44FFFFFF),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  surah.nameSimple,
                  style: NoorTheme.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  language.label,
                  style: NoorTheme.outfit(
                    fontSize: 13,
                    color: NoorColors.mint,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<QuranVerse>>(
              future: service.fetchVerses(surah.id, language),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: NoorColors.mint),
                  );
                }
                final verses = snap.data ?? const [];
                if (verses.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Could not fetch verses. Please check your internet connection.',
                        textAlign: TextAlign.center,
                        style: NoorTheme.outfit(color: NoorColors.creamMuted),
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  itemCount: verses.length,
                  separatorBuilder: (_, __) =>
                      const Divider(color: Color(0x22FFFFFF), height: 28),
                  itemBuilder: (_, i) {
                    final v = verses[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          v.verseKey,
                          style: NoorTheme.outfit(
                            fontSize: 12,
                            color: NoorColors.gold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          v.textUthmani,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          style: NoorTheme.arabic(
                            fontSize: 24,
                            color: NoorColors.cream,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          v.translation,
                          textDirection: language == QuranLanguage.urdu
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          style: NoorTheme.outfit(
                            fontSize: 15,
                            color: Colors.white,
                            height: 1.5,
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
