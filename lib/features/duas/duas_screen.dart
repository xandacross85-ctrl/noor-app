import 'package:flutter/material.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/theme/noor_theme.dart';
import '../../core/widgets/glass.dart';

class DuasScreen extends StatefulWidget {
  const DuasScreen({super.key, required this.reducedBlur});

  final bool reducedBlur;

  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen> {
  static const _categories = [
    ('Morning Azkar', 'Hisn al-Muslim (verified collection)'),
    ('Evening Azkar', 'Hisn al-Muslim (verified collection)'),
    ('After Salah', 'Sahih Muslim / Hisn al-Muslim'),
    ('Before Sleep', 'Sahih al-Bukhari / Hisn al-Muslim'),
    ('Travel & Protection', 'Hisn al-Muslim (verified collection)'),
  ];

  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final active = _categories[_selected];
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
                  'Duas & Azkar',
                  style: NoorTheme.outfit(
                    fontSize: 32,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Verified references only — no generated text',
                  style: NoorTheme.outfit(
                    fontSize: 13,
                    color: NoorColors.creamMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_categories.length, (i) {
                final selected = i == _selected;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_categories[i].$1),
                    selected: selected,
                    selectedColor: NoorColors.mint,
                    labelStyle: TextStyle(
                      color: selected ? NoorColors.mintDarkText : Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                    backgroundColor: NoorColors.glassFill,
                    onSelected: (_) => setState(() => _selected = i),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            reducedBlur: widget.reducedBlur,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  active.$1,
                  style: NoorTheme.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: NoorColors.cream,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Reference: ${active.$2}',
                  style: NoorTheme.outfit(
                    fontSize: 13,
                    color: NoorColors.gold,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'To follow the strict accuracy rule ("never write dua or hadith text yourself"), connect a verified JSON dataset (e.g. Hisn al-Muslim with Arabic, Hindi, Urdu & English translations and exact book/hadith numbers) under assets/duas/.',
                  style: NoorTheme.outfit(
                    fontSize: 14,
                    color: NoorColors.creamMuted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
