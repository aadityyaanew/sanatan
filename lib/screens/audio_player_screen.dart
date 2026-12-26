import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../core/config/supabase_config.dart';
import '../core/theme/app_theme.dart';

class AudioPlayerScreen extends StatefulWidget {
  final String title;
  final String subtitle;
  final String? audioUrl;
  final String? lyrics;
  final String categoryLabel;

  const AudioPlayerScreen({
    super.key,
    required this.title,
    required this.subtitle,
    this.audioUrl,
    this.lyrics,
    this.categoryLabel = 'BHAKTI',
  });

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  final AudioPlayer _player = AudioPlayer();
  bool _loading = false;
  bool _looping = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  Future<void> _initAudio() async {
    final resolved = StorageConfig.resolveMediaUrl(widget.audioUrl);
    if (resolved == null || resolved.isEmpty) {
      setState(() => _error = 'No audio file uploaded for this track yet.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _player.setUrl(resolved);
      if (mounted) setState(() => _loading = false);
      _player.play();
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Could not load audio stream.';
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF141414), Color(0xFF0A0A0A), Color(0xFF0A0A0A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              // Top bar
              Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'PLAYING ${widget.categoryLabel.toUpperCase()}',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const Text(
                          'Sanatan One',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 24),

              // Large Spotify-style Artwork Card
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      color: const Color(0xFF141414),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.darkSaffron.withValues(alpha: 0.25),
                          blurRadius: 36,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/images/deity_darshan.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Title & Subtitle
              Text(
                widget.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.subtitle,
                style: const TextStyle(
                  color: Color(0xFF9E9E9E),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),

              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.orangeAccent, fontSize: 13),
                  ),
                ),

              // Real Seek Bar
              StreamBuilder<Duration>(
                stream: _player.positionStream,
                builder: (context, posSnap) {
                  final pos = posSnap.data ?? Duration.zero;
                  final total = _player.duration ?? Duration.zero;
                  final maxMs = total.inMilliseconds > 0 ? total.inMilliseconds.toDouble() : 1.0;
                  final valMs = pos.inMilliseconds.clamp(0, maxMs.toInt()).toDouble();

                  return Column(
                    children: [
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: AppColors.darkSaffron,
                          inactiveTrackColor: const Color(0xFF2A2A2A),
                          thumbColor: Colors.white,
                          trackHeight: 4,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                        ),
                        child: Slider(
                          value: valMs,
                          max: maxMs,
                          onChanged: (v) {
                            _player.seek(Duration(milliseconds: v.toInt()));
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _fmt(pos),
                              style: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 12),
                            ),
                            Text(
                              _fmt(total),
                              style: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),

              // Symmetrically Centered Controls Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.repeat_rounded,
                      color: _looping ? AppColors.darkSaffron : Colors.white54,
                      size: 26,
                    ),
                    onPressed: () {
                      setState(() => _looping = !_looping);
                      _player.setLoopMode(_looping ? LoopMode.one : LoopMode.off);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.replay_10_rounded, color: Colors.white70, size: 30),
                    onPressed: () {
                      final next = _player.position - const Duration(seconds: 10);
                      _player.seek(next < Duration.zero ? Duration.zero : next);
                    },
                  ),
                  StreamBuilder<PlayerState>(
                    stream: _player.playerStateStream,
                    builder: (context, snap) {
                      final playing = snap.data?.playing ?? false;
                      return GestureDetector(
                        onTap: () {
                          if (_loading) return;
                          if (playing) {
                            _player.pause();
                          } else {
                            _player.play();
                          }
                        },
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: const BoxDecoration(
                            color: AppColors.darkSaffron,
                            shape: BoxShape.circle,
                          ),
                          child: _loading
                              ? const Padding(
                                  padding: EdgeInsets.all(22),
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Icon(
                                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 40,
                                ),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.forward_10_rounded, color: Colors.white70, size: 30),
                    onPressed: () {
                      _player.seek(_player.position + const Duration(seconds: 10));
                    },
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
