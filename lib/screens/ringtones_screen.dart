import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';

class RingtonesScreen extends ConsumerStatefulWidget {
  const RingtonesScreen({super.key});

  @override
  ConsumerState<RingtonesScreen> createState() => _RingtonesScreenState();
}

class _RingtonesScreenState extends ConsumerState<RingtonesScreen> {
  String? _playingId;

  static const List<Map<String, dynamic>> _ringtones = [
    {
      'id': 'shiv_tandav',
      'titleHi': 'शिव तांडव स्तोत्रम्',
      'titleEn': 'Shiv Tandav Stotram',
      'duration': '0:32',
      'tag': 'Mahadev',
      'colors': [Color(0xFF7C83FD), Color(0xFF4E54C8)],
    },
    {
      'id': 'krishna_flute',
      'titleHi': 'श्री कृष्ण बांसुरी धुन',
      'titleEn': 'Shri Krishna Flute Tune',
      'duration': '0:28',
      'tag': 'Flute',
      'colors': [Color(0xFF3B82F6), Color(0xFF0E7490)],
    },
    {
      'id': 'hanuman_chalisa',
      'titleHi': 'हनुमान चालीसा रिंगटोन',
      'titleEn': 'Hanuman Chalisa Ringtone',
      'duration': '0:30',
      'tag': 'Hanuman',
      'colors': [Color(0xFF9B0000), Color(0xFFD32F2F)],
    },
    {
      'id': 'gayatri_mantra',
      'titleHi': 'गायत्री महामंत्र',
      'titleEn': 'Gayatri Mahamantra',
      'duration': '0:24',
      'tag': 'Morning Alarm',
      'colors': [Color(0xFFE65100), Color(0xFFFF8F00)],
    },
    {
      'id': 'om_namah',
      'titleHi': 'ॐ नमः शिवाय धुन',
      'titleEn': 'Om Namah Shivaya Chant',
      'duration': '0:29',
      'tag': 'Mantra',
      'colors': [Color(0xFF9C27B0), Color(0xFFE040FB)],
    },
    {
      'id': 'ganesh_aarti',
      'titleHi': 'गणपति आरती धुन',
      'titleEn': 'Ganpati Aarti Instrumental',
      'duration': '0:27',
      'tag': 'Ganesh',
      'colors': [Color(0xFF10B981), Color(0xFF047857)],
    },
  ];

  void _setTone(String title, String mode) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"$title" set as $mode.'),
        backgroundColor: AppColors.darkSaffron,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.pick('Devotional Ringtones', 'भक्ति रिंगटोन एवं अलार्म')),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        itemCount: _ringtones.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) {
          if (index == 0) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7B2CBF), Color(0xFF9C27B0)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.pick('Sacred Tones & Alarms', 'भक्ति रिंगटोन एवं अलार्म'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          strings.pick(
                            'Preview chants, flutes & morning aartis',
                            'मंत्र, बांसुरी और प्रातः आरती धुनें',
                          ),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.music_note_rounded,
                    size: 38,
                    color: Colors.white38,
                  ),
                ],
              ),
            );
          }
          final r = _ringtones[index - 1];
          final id = r['id'] as String;
          final title = strings.pick(r['titleEn'] as String, r['titleHi'] as String);
          final isPlaying = _playingId == id;
          final colors = r['colors'] as List<Color>;

          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardBg(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isPlaying
                    ? AppColors.darkSaffron
                    : AppColors.dividerColor(context),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() => _playingId = isPlaying ? null : id);
                  },
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: colors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textPrimary(context),
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${r['tag']} • ${r['duration']}',
                        style: TextStyle(
                          color: AppColors.textMuted(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: strings.pick('Set Alarm', 'अलार्म सेट करें'),
                  icon: Icon(
                    Icons.alarm_rounded,
                    color: AppColors.textMuted(context),
                    size: 21,
                  ),
                  onPressed: () => _setTone(title, 'Alarm'),
                ),
                ElevatedButton(
                  onPressed: () => _setTone(title, 'Ringtone'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkSaffron,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    strings.pick('Set', 'सेट'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
