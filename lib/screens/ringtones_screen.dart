import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/config/supabase_config.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';

class RingtonesScreen extends ConsumerStatefulWidget {
  const RingtonesScreen({super.key});

  @override
  ConsumerState<RingtonesScreen> createState() => _RingtonesScreenState();
}

class _RingtonesScreenState extends ConsumerState<RingtonesScreen> {
  final AudioPlayer _player = AudioPlayer();
  String? _playingId;
  bool _loading = true;
  List<Map<String, dynamic>> _ringtones = [];

  static const _palettes = [
    [Color(0xFF7C83FD), Color(0xFF4E54C8)],
    [Color(0xFF3B82F6), Color(0xFF0E7490)],
    [Color(0xFF9B0000), Color(0xFFD32F2F)],
    [Color(0xFFE65100), Color(0xFFFF8F00)],
    [Color(0xFF9C27B0), Color(0xFFE040FB)],
    [Color(0xFF10B981), Color(0xFF047857)],
  ];

  @override
  void initState() {
    super.initState();
    _loadRingtones();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadRingtones() async {
    setState(() => _loading = true);
    try {
      final rows = await Supabase.instance.client
          .from('ringtones')
          .select()
          .order('created_at', ascending: false);
      final list = List<Map<String, dynamic>>.from(rows as List);
      _ringtones = List.generate(list.length, (i) {
        final r = list[i];
        return {
          'id': r['id']?.toString() ?? '$i',
          'titleEn': r['title_en']?.toString() ?? 'Ringtone',
          'titleHi': r['title_hi']?.toString() ?? r['title_en']?.toString() ?? 'रिंगटोन',
          'tag': r['tag']?.toString() ?? 'Devotional',
          'duration': r['duration']?.toString() ?? '0:30',
          'audioUrl': StorageConfig.resolveMediaUrl(r['audio_url']?.toString()),
          'colors': _palettes[i % _palettes.length],
        };
      });
    } catch (_) {
      _ringtones = [];
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _togglePreview(Map<String, dynamic> r) async {
    final id = r['id'] as String;
    final url = r['audioUrl'] as String?;

    if (_playingId == id) {
      await _player.pause();
      setState(() => _playingId = null);
      return;
    }

    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No audio file uploaded for this ringtone yet.'),
        ),
      );
      return;
    }

    try {
      setState(() => _playingId = id);
      await _player.setUrl(url);
      _player.play();
    } catch (_) {
      if (mounted) {
        setState(() => _playingId = null);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not play audio preview.')),
        );
      }
    }
  }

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
      body: SafeArea(
        bottom: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadRingtones,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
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
                            IconButton(
                              onPressed: () => Navigator.of(context).maybePop(),
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    strings.pick('Devotional Ringtones', 'भक्ति रिंगटोन एवं अलार्म'),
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
                              size: 36,
                              color: Colors.white38,
                            ),
                          ],
                        ),
                      );
                    }
                  final r = _ringtones[index - 1];
                  final id = r['id'] as String;
                  final title =
                      strings.pick(r['titleEn'] as String, r['titleHi'] as String);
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
                          onTap: () => _togglePreview(r),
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
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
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
            ),
      ),
    );
  }
}
