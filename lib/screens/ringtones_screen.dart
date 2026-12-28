import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/config/supabase_config.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';
import '../services/device_media_service.dart';

class RingtonesScreen extends ConsumerStatefulWidget {
  const RingtonesScreen({super.key});

  @override
  ConsumerState<RingtonesScreen> createState() => _RingtonesScreenState();
}

class _RingtonesScreenState extends ConsumerState<RingtonesScreen> {
  // Cache ringtones list in memory for instant screen opens on 4G.
  static List<Map<String, dynamic>>? _cachedRingtones;

  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _playerSub;
  String? _playingId;
  String? _loadedUrl;
  bool _buffering = false;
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
    _playerSub = _player.playerStateStream.listen((state) {
      if (!mounted) return;
      final isBuf = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;
      if (state.processingState == ProcessingState.completed) {
        setState(() {
          _playingId = null;
          _buffering = false;
        });
      } else if (_buffering != isBuf) {
        setState(() => _buffering = isBuf);
      }
    });

    if (_cachedRingtones != null && _cachedRingtones!.isNotEmpty) {
      _ringtones = List<Map<String, dynamic>>.from(_cachedRingtones!);
      _loading = false;
      _loadRingtones(silent: true);
    } else {
      _loadRingtones();
    }
  }

  @override
  void dispose() {
    _playerSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadRingtones({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    try {
      final rows = await Supabase.instance.client
          .from('ringtones')
          .select()
          .order('created_at', ascending: false);
      final list = List<Map<String, dynamic>>.from(rows as List);
      final parsed = List.generate(list.length, (i) {
        final r = list[i];
        final rawTag = r['tag']?.toString().trim() ?? '';
        final rawDuration = r['duration']?.toString().trim() ?? '';
        return {
          'id': r['id']?.toString() ?? '$i',
          'titleEn': (r['title_en']?.toString().trim().isNotEmpty == true)
              ? r['title_en'].toString().trim()
              : 'Ringtone',
          'titleHi': (r['title_hi']?.toString().trim().isNotEmpty == true)
              ? r['title_hi'].toString().trim()
              : (r['title_en']?.toString().trim().isNotEmpty == true
                  ? r['title_en'].toString().trim()
                  : 'रिंगटोन'),
          'tag': rawTag,
          'duration': rawDuration,
          'audioUrl': StorageConfig.resolveMediaUrl(r['audio_url']?.toString()),
          'colors': _palettes[i % _palettes.length],
        };
      });
      _cachedRingtones = parsed;
      _ringtones = parsed;
    } catch (_) {
      if (!silent) _ringtones = [];
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _togglePreview(Map<String, dynamic> r) async {
    final id = r['id'] as String;
    final url = r['audioUrl'] as String?;

    if (_playingId == id) {
      await _player.pause();
      setState(() {
        _playingId = null;
        _buffering = false;
      });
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
      // Avoid re-downloading if the user replays the same ringtone.
      if (_loadedUrl == url) {
        setState(() => _playingId = id);
        if (_player.processingState == ProcessingState.completed) {
          await _player.seek(Duration.zero);
        }
        unawaited(_player.play());
        return;
      }

      setState(() {
        _playingId = id;
        _buffering = true;
      });
      _loadedUrl = url;
      await _player.setUrl(url);
      unawaited(_player.play());
    } catch (_) {
      _loadedUrl = null;
      if (mounted) {
        setState(() {
          _playingId = null;
          _buffering = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not play audio preview.')),
        );
      }
    }
  }

  Future<void> _setTone(Map<String, dynamic> r, String title, bool isAlarm) async {
    final messenger = ScaffoldMessenger.of(context);
    final url = r['audioUrl'] as String?;
    final modeLabel = isAlarm ? 'Alarm' : 'Ringtone';

    if (url == null || url.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No audio file uploaded for this tone yet.')),
      );
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text('Setting "$title" as $modeLabel…'),
        duration: const Duration(seconds: 2),
      ),
    );

    final result = await DeviceMediaService.setToneFromUrl(
      url: url,
      title: title,
      isAlarm: isAlarm,
    );

    if (!mounted) return;
    messenger.hideCurrentSnackBar();
    switch (result) {
      case ToneResult.success:
        messenger.showSnackBar(
          SnackBar(
            content: Text('"$title" set as your phone $modeLabel!'),
            backgroundColor: AppColors.darkSaffron,
          ),
        );
      case ToneResult.permissionRequired:
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Please allow "Modify system settings", then tap Set again.',
            ),
            duration: Duration(seconds: 4),
          ),
        );
      case ToneResult.failed:
        messenger.showSnackBar(
          SnackBar(content: Text('Could not set "$title" as $modeLabel.')),
        );
    }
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
                    final tag = (r['tag'] as String).trim();
                    final duration = (r['duration'] as String).trim();
                    final metaParts = [
                      if (tag.isNotEmpty) tag,
                      if (duration.isNotEmpty) duration,
                    ];
                    final metaText = metaParts.isNotEmpty
                        ? metaParts.join(' · ')
                        : strings.pick('Devotional tone', 'भक्ति धुन');

                    final isPlaying = _playingId == id;
                    final isLoadingThis = isPlaying && _buffering;
                    final isDark = AppColors.isDark(context);
                    final fgColor = AppColors.textPrimary(context);
                    final mutedColor = AppColors.textMuted(context);
                    const accent = Color(0xFFFF6D00);

                    return Material(
                      color: isPlaying
                          ? accent.withValues(alpha: isDark ? 0.12 : 0.07)
                          : AppColors.cardBg(context),
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _togglePreview(r),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isPlaying
                                  ? accent.withValues(alpha: 0.65)
                                  : AppColors.dividerColor(context),
                            ),
                          ),
                          child: Row(
                            children: [
                              // Sleek circular Play / Pause button harmonized with app accent
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isPlaying
                                      ? accent
                                      : (isDark
                                          ? const Color(0xFF232323)
                                          : const Color(0xFFFFF1E6)),
                                ),
                                child: isLoadingThis
                                    ? Padding(
                                        padding: const EdgeInsets.all(13),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: isPlaying ? Colors.white : accent,
                                        ),
                                      )
                                    : Icon(
                                        isPlaying
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        color: isPlaying ? Colors.white : accent,
                                        size: 26,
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
                                        color: fgColor,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: -0.1,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      metaText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isPlaying ? accent : mutedColor,
                                        fontSize: 12.5,
                                        fontWeight: isPlaying
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              IconButton(
                                tooltip:
                                    strings.pick('Set as Alarm', 'अलार्म सेट करें'),
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  Icons.alarm_outlined,
                                  color: mutedColor,
                                  size: 21,
                                ),
                                onPressed: () => _setTone(r, title, true),
                              ),
                              const SizedBox(width: 4),
                              OutlinedButton(
                                onPressed: () => _setTone(r, title, false),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor:
                                      isPlaying ? Colors.white : fgColor,
                                  backgroundColor:
                                      isPlaying ? accent : Colors.transparent,
                                  side: BorderSide(
                                    color: isPlaying
                                        ? accent
                                        : AppColors.dividerColor(context),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  minimumSize: const Size(0, 36),
                                  shape: const StadiumBorder(),
                                ),
                                child: Text(
                                  strings.pick('Set', 'सेट'),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
