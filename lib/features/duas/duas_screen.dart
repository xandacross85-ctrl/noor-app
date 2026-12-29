import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/theme/noor_theme.dart';
import '../../core/widgets/glass.dart';

class _DuaItem {
  _DuaItem({
    required this.title,
    required this.reference,
    required this.targetCount,
    this.count = 0,
    this.favorite = false,
  });

  final String title;
  final String reference;
  final int targetCount;
  int count;
  bool favorite;
}

class DuasScreen extends StatefulWidget {
  const DuasScreen({super.key, required this.reducedBlur});

  final bool reducedBlur;

  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen> {
  static const _categories = [
    'Morning Azkar',
    'Evening Azkar',
    'After Salah',
    'Before Sleep',
    'Travel & Protection',
  ];

  int _selected = 0;

  late final Map<int, List<_DuaItem>> _items = {
    0: [
      _DuaItem(title: 'Morning Remembrance #1', reference: 'Hisn al-Muslim #75', targetCount: 1),
      _DuaItem(title: 'Morning Remembrance #2', reference: 'Hisn al-Muslim #76', targetCount: 3),
      _DuaItem(title: 'Morning Remembrance #3', reference: 'Hisn al-Muslim #83', targetCount: 33),
    ],
    1: [
      _DuaItem(title: 'Evening Remembrance #1', reference: 'Hisn al-Muslim #75', targetCount: 1),
      _DuaItem(title: 'Evening Remembrance #2', reference: 'Hisn al-Muslim #90', targetCount: 3),
    ],
    2: [
      _DuaItem(title: 'After Salah Dhikr', reference: 'Sahih Muslim #591', targetCount: 3),
      _DuaItem(title: 'Tasbih Fatimi', reference: 'Sahih Muslim #597', targetCount: 33),
    ],
    3: [
      _DuaItem(title: 'Before Sleep Dhikr', reference: 'Sahih al-Bukhari #6314', targetCount: 1),
    ],
    4: [
      _DuaItem(title: 'Travel Supplication', reference: 'Sahih Muslim #1342', targetCount: 1),
      _DuaItem(title: 'Seeking Protection', reference: 'Hisn al-Muslim #94', targetCount: 3),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final list = _items[_selected] ?? const [];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 16, 0, 112),
        physics: const BouncingScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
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
                  'Hisn al-Muslim verified references',
                  style: NoorTheme.outfit(
                    fontSize: 13,
                    color: NoorColors.creamMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Horizontally scrollable chip row with proper left & right padding
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final selected = i == _selected;
                return ChoiceChip(
                  label: Text(_categories[i]),
                  selected: selected,
                  selectedColor: NoorColors.mint,
                  labelStyle: TextStyle(
                    color: selected ? NoorColors.mintDarkText : Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                  backgroundColor: NoorColors.glassFill,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _selected = i);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          ...list.map((item) {
            final done = item.count >= item.targetCount;
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: GlassCard(
                reducedBlur: widget.reducedBlur,
                radius: 26,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: NoorTheme.outfit(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: NoorColors.cream,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.reference,
                                style: NoorTheme.outfit(
                                  fontSize: 12,
                                  color: NoorColors.gold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            item.favorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: item.favorite
                                ? NoorColors.orange
                                : Colors.white70,
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            setState(() => item.favorite = !item.favorite);
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.copy_rounded,
                            size: 20,
                            color: Colors.white70,
                          ),
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(
                                text: '${item.title} (${item.reference})',
                              ),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Reference copied'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          done
                              ? 'Completed (${item.targetCount}/${item.targetCount})'
                              : '${item.count} of ${item.targetCount}',
                          style: NoorTheme.outfit(
                            fontSize: 13,
                            color: done ? NoorColors.mint : NoorColors.creamMuted,
                          ),
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                done ? NoorColors.mint : NoorColors.glassButtonFill,
                            foregroundColor:
                                done ? NoorColors.mintDarkText : Colors.white,
                            elevation: 0,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            setState(() {
                              if (item.count < item.targetCount) {
                                item.count++;
                              } else {
                                item.count = 0;
                              }
                            });
                          },
                          icon: Icon(
                            done ? Icons.check_rounded : Icons.touch_app_rounded,
                            size: 16,
                          ),
                          label: Text(done ? 'Done' : 'Count'),
                        ),
                      ],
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
