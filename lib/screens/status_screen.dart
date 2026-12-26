import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';

class StatusScreen extends ConsumerStatefulWidget {
  const StatusScreen({super.key});

  @override
  ConsumerState<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends ConsumerState<StatusScreen> {
  final TextEditingController _nameCtrl = TextEditingController();

  static const List<Map<String, dynamic>> _templates = [
    {
      'tagHi': 'प्रातः सुविचार',
      'tagEn': 'MORNING QUOTE',
      'quoteHi': 'ॐ नमः शिवाय। आपका आज का दिन मंगलमय और सुखद हो।',
      'quoteEn': 'Om Namah Shivaya. May your day be blessed with peace and joy.',
      'colors': [Color(0xFF9B0000), Color(0xFFD32F2F)],
    },
    {
      'tagHi': 'गीता सार',
      'tagEn': 'GITA WISDOM',
      'quoteHi': 'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।',
      'quoteEn': 'You have the right to perform your duty, not to its fruits.',
      'colors': [Color(0xFF3B82F6), Color(0xFF0E7490)],
    },
    {
      'tagHi': 'हनुमान कृपा',
      'tagEn': 'HANUMAN BLESSINGS',
      'quoteHi': 'संकट कटै मिटै सब पीरा, जो सुमिरै हनुमत बलबीरा।',
      'quoteEn': 'All troubles fade away for those who remember Lord Hanuman.',
      'colors': [Color(0xFFE65100), Color(0xFFFF8F00)],
    },
    {
      'tagHi': 'श्री कृष्ण वचन',
      'tagEn': 'KRISHNA QUOTE',
      'quoteHi': 'जहाँ प्रेम है, वहीं ईश्वर का वास है। राधे-राधे।',
      'quoteEn': 'Where there is pure love, there resides the Divine. Radhe-Radhe.',
      'colors': [Color(0xFF7C83FD), Color(0xFF4E54C8)],
    },
    {
      'tagHi': 'माँ दुर्गा शक्ति',
      'tagEn': 'DEVI BLESSINGS',
      'quoteHi': 'या देवी सर्वभूतेषु शक्तिरूपेण संस्थिता।',
      'quoteEn': 'Salutations to the Goddess who abides in all beings as power.',
      'colors': [Color(0xFF9C27B0), Color(0xFFE040FB)],
    },
  ];

  @override
  void initState() {
    super.initState();
    final name = ref.read(userProfileProvider).value?.displayName;
    if (name != null && name.isNotEmpty && name != 'Devotee') {
      _nameCtrl.text = name;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _shareStatus(String tag, String quote, String author) {
    final footer = author.isNotEmpty ? '\n\n— $author 🙏' : '\n\n🙏';
    SharePlus.instance.share(
      ShareParams(text: '✨ $tag ✨\n\n"$quote"$footer\n\nShared via Sanatan One'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final author = _nameCtrl.text.trim();

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.pick('Daily Status & Quotes', 'दैनिक स्टेटस एवं सुविचार')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Name Input Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardBg(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.dividerColor(context)),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.saffronSoftBg(context),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.saffronColor(context),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _nameCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: strings.pick(
                        'Add your name to status cards...',
                        'स्टेटस कार्ड पर अपना नाम लिखें...',
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Status Cards List
          ..._templates.map((t) {
            final tag = strings.pick(t['tagEn'] as String, t['tagHi'] as String);
            final quote = strings.pick(t['quoteEn'] as String, t['quoteHi'] as String);
            final colors = t['colors'] as List<Color>;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: colors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -16,
                        bottom: -16,
                        child: Text(
                          'ॐ',
                          style: TextStyle(
                            fontSize: 120,
                            color: Colors.white.withValues(alpha: 0.12),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                tag,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              quote,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                if (author.isNotEmpty)
                                  Text(
                                    '— $author 🙏',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                const Spacer(),
                                ElevatedButton.icon(
                                  onPressed: () => _shareStatus(tag, quote, author),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: colors.first,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  icon: const Icon(Icons.share_rounded, size: 17),
                                  label: Text(
                                    strings.pick('Share', 'शेयर करें'),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
