import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import '../core/config/supabase_config.dart';
import '../providers/app_providers.dart';

class ReelsScreen extends ConsumerStatefulWidget {
  const ReelsScreen({super.key});

  @override
  ConsumerState<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends ConsumerState<ReelsScreen> {
  // Keep reels metadata in memory so re-entering the tab is instant on 4G.
  static List<Map<String, dynamic>>? _cachedReels;

  final PageController _pageCtrl = PageController();
  final Set<String> _likedIds = {};
  final Map<int, VideoPlayerController> _controllerCache = {};
  final Set<int> _initializing = {};
  final Map<int, String> _errors = {};

  List<Map<String, dynamic>> _reels = [];
  bool _loading = true;
  int _activeIndex = 0;
  bool _wasTabActive = false;

  @override
  void initState() {
    super.initState();
    _loadLikedIds();
    if (_cachedReels != null && _cachedReels!.isNotEmpty) {
      _reels = List<Map<String, dynamic>>.from(_cachedReels!);
      _loading = false;
      _syncPlayback(0, isTabActive: ref.read(selectedTabProvider) == 1);
      // Silently refresh list in background
      _loadReels(silent: true);
    } else {
      _loadReels();
    }
  }

  Future<void> _loadLikedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('liked_reel_ids') ?? const [];
    if (mounted) {
      setState(() => _likedIds.addAll(saved));
    }
  }

  Future<void> _ensureController(int index, {bool autoPlay = false}) async {
    if (index < 0 || index >= _reels.length) return;
    if (_controllerCache.containsKey(index)) {
      final existing = _controllerCache[index]!;
      if (existing.value.isInitialized) {
        if (autoPlay) {
          await existing.play();
        } else {
          await existing.pause();
        }
      }
      return;
    }
    if (_initializing.contains(index)) return;

    final url = StorageConfig.resolveMediaUrl(_reels[index]['video_url']?.toString());
    if (url == null || url.isEmpty) {
      if (mounted) setState(() => _errors[index] = 'Missing video URL');
      return;
    }

    _initializing.add(index);
    _errors.remove(index);

    final ctrl = VideoPlayerController.networkUrl(
      Uri.parse(url),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
    );
    _controllerCache[index] = ctrl;

    try {
      await ctrl.initialize();
      await ctrl.setLooping(true);
      if (!mounted || !_controllerCache.containsKey(index)) {
        ctrl.dispose();
        return;
      }
      final isTabActive = ref.read(selectedTabProvider) == 1;
      if (isTabActive && index == _activeIndex) {
        try {
          await ctrl.play();
        } catch (_) {
          await ctrl.setVolume(0);
          await ctrl.play();
        }
      }
      if (mounted) setState(() {});
    } catch (e) {
      _controllerCache.remove(index)?.dispose();
      if (mounted) setState(() => _errors[index] = 'Could not load video');
    } finally {
      _initializing.remove(index);
    }
  }

  void _syncPlayback(int activeIndex, {required bool isTabActive}) {
    // Pause every non-active controller immediately so 4G bandwidth focuses on current reel.
    for (final entry in _controllerCache.entries) {
      final ctrl = entry.value;
      if (!ctrl.value.isInitialized) continue;
      if (isTabActive && entry.key == activeIndex) {
        ctrl.play();
      } else {
        ctrl.pause();
      }
    }

    // Load active reel FIRST; only after it resolves, prefetch the next reel.
    _ensureController(activeIndex, autoPlay: isTabActive).then((_) {
      if (!mounted) return;
      if (activeIndex + 1 < _reels.length) {
        _ensureController(activeIndex + 1, autoPlay: false);
      }
    });

    // Evict far-away controllers to protect RAM and stop background downloads.
    final toRemove = _controllerCache.keys
        .where((k) => k < activeIndex - 1 || k > activeIndex + 2)
        .toList();
    for (final k in toRemove) {
      _controllerCache.remove(k)?.dispose();
      _errors.remove(k);
    }
  }

  @override
  void dispose() {
    for (final ctrl in _controllerCache.values) {
      ctrl.dispose();
    }
    _controllerCache.clear();
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadReels({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    try {
      final rows = await Supabase.instance.client
          .from('reels')
          .select()
          .order('created_at', ascending: false);
      final parsed = List<Map<String, dynamic>>.from(rows as List);
      _cachedReels = parsed;
      if (mounted) {
        final shouldSync = !silent || _reels.isEmpty;
        setState(() {
          _reels = parsed;
          _loading = false;
        });
        if (shouldSync) {
          _syncPlayback(_activeIndex, isTabActive: ref.read(selectedTabProvider) == 1);
        }
      }
    } catch (_) {
      if (mounted && !silent) setState(() => _loading = false);
    }
  }

  Future<void> _toggleLike(Map<String, dynamic> reel) async {
    final id = reel['id'].toString();
    final alreadyLiked = _likedIds.contains(id);
    final current = (reel['likes_count'] as num?)?.toInt() ?? 0;
    final next = alreadyLiked ? (current > 0 ? current - 1 : 0) : current + 1;

    setState(() {
      if (alreadyLiked) {
        _likedIds.remove(id);
      } else {
        _likedIds.add(id);
      }
      reel['likes_count'] = next;
    });

    SharedPreferences.getInstance().then(
      (prefs) => prefs.setStringList('liked_reel_ids', _likedIds.toList()),
    );

    try {
      await Supabase.instance.client
          .from('reels')
          .update({'likes_count': next})
          .eq('id', id);
    } catch (_) {}
  }

  Future<void> _shareOnWhatsApp(String title, String? videoUrl) async {
    final text = videoUrl != null && videoUrl.isNotEmpty
        ? '🙏 $title\n\n$videoUrl\n\nShared via SanatanOne'
        : '🙏 $title\n\nShared via SanatanOne';
    final waUri = Uri.parse(
      'https://wa.me/?text=${Uri.encodeComponent(text)}',
    );
    await launchUrl(waUri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final isReelsTab = ref.watch(selectedTabProvider) == 1;

    if (isReelsTab != _wasTabActive) {
      _wasTabActive = isReelsTab;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _reels.isNotEmpty) {
          _syncPlayback(_activeIndex, isTabActive: isReelsTab);
        }
      });
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : _reels.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.movie_outlined,
                        color: Colors.white38,
                        size: 56,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        strings.pick(
                          'No reels uploaded yet',
                          'अभी कोई रील अपलोड नहीं हुई है',
                        ),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
              : ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    dragDevices: {
                      PointerDeviceKind.touch,
                      PointerDeviceKind.mouse,
                      PointerDeviceKind.trackpad,
                    },
                  ),
                  child: PageView.builder(
                    controller: _pageCtrl,
                    scrollDirection: Axis.vertical,
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: PageScrollPhysics(),
                    ),
                    itemCount: _reels.length,
                    onPageChanged: (i) {
                      setState(() => _activeIndex = i);
                      _syncPlayback(i, isTabActive: isReelsTab);
                    },
                    itemBuilder: (_, index) {
                      final reel = _reels[index];
                      final id = reel['id'].toString();
                      final title = strings.pick(
                        reel['title_en']?.toString() ?? '',
                        reel['title_hi']?.toString() ??
                            reel['title_en']?.toString() ??
                            '',
                      );
                      final caption = reel['caption']?.toString() ?? '';
                      final url = StorageConfig.resolveMediaUrl(
                        reel['video_url']?.toString(),
                      );
                      final liked = _likedIds.contains(id);
                      final likes = (reel['likes_count'] as num?)?.toInt() ?? 0;

                      return _ReelPageItem(
                        controller: _controllerCache[index],
                        error: _errors[index],
                        onRetry: () {
                          _errors.remove(index);
                          _syncPlayback(index, isTabActive: isReelsTab);
                        },
                        title: title,
                        caption: caption,
                        liked: liked,
                        likesCount: likes,
                        onLike: () => _toggleLike(reel),
                        onWhatsAppShare: () => _shareOnWhatsApp(title, url),
                      );
                    },
                  ),
                ),
    );
  }
}

class _ReelPageItem extends StatefulWidget {
  final VideoPlayerController? controller;
  final String? error;
  final VoidCallback onRetry;
  final String title;
  final String caption;
  final bool liked;
  final int likesCount;
  final VoidCallback onLike;
  final VoidCallback onWhatsAppShare;

  const _ReelPageItem({
    required this.controller,
    required this.error,
    required this.onRetry,
    required this.title,
    required this.caption,
    required this.liked,
    required this.likesCount,
    required this.onLike,
    required this.onWhatsAppShare,
  });

  @override
  State<_ReelPageItem> createState() => _ReelPageItemState();
}

class _ReelPageItemState extends State<_ReelPageItem> {
  bool _userPaused = false;

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final initialized = ctrl != null && ctrl.value.isInitialized;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Video Player (tap to play/pause, double-tap to like)
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onDoubleTap: () {
            if (!widget.liked) widget.onLike();
          },
          onTap: () {
            if (!initialized) return;
            if (ctrl.value.volume == 0) {
              ctrl.setVolume(1);
            }
            if (ctrl.value.isPlaying) {
              _userPaused = true;
              ctrl.pause();
            } else {
              _userPaused = false;
              ctrl.play();
            }
            setState(() {});
          },
          child: Container(
            color: Colors.black,
            child: initialized
                ? IgnorePointer(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: ctrl.value.size.width,
                        height: ctrl.value.size.height,
                        child: VideoPlayer(ctrl),
                      ),
                    ),
                  )
                : widget.error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.orangeAccent),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: widget.onRetry,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white38),
                                ),
                                icon: const Icon(Icons.refresh_rounded, size: 18),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : const Center(
                        child: CircularProgressIndicator(color: Colors.white54),
                      ),
          ),
        ),

        // Live buffering spinner when 4G stalls mid-playback
        if (initialized)
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: ctrl,
            builder: (_, value, _) {
              if (!value.isBuffering) return const SizedBox.shrink();
              return const IgnorePointer(
                child: Center(
                  child: CircularProgressIndicator(color: Colors.white70),
                ),
              );
            },
          ),

        // Translucent Play icon when user explicitly pauses
        if (initialized && _userPaused)
          IgnorePointer(
            child: Center(
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.38),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ),
          ),

        // Mute / Unmute badge
        if (initialized)
          Positioned(
            right: 16,
            top: 48,
            child: GestureDetector(
              onTap: () {
                final nextVol = ctrl.value.volume == 0 ? 1.0 : 0.0;
                ctrl.setVolume(nextVol);
                setState(() {});
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  ctrl.value.volume == 0
                      ? Icons.volume_off_rounded
                      : Icons.volume_up_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),

        // Thin 2px playback progress bar at bottom
        if (initialized)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: VideoProgressIndicator(
              ctrl,
              allowScrubbing: false,
              padding: EdgeInsets.zero,
              colors: const VideoProgressColors(
                playedColor: Color(0xFFFF5722),
                bufferedColor: Colors.white24,
                backgroundColor: Colors.white12,
              ),
            ),
          ),

        // Bottom dark scrim for text readability
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 220,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.85),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),

        // Title & Caption
        Positioned(
          left: 16,
          right: 84,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (widget.caption.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  widget.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),

        // Right Action Buttons: Like + WhatsApp Share Only
        Positioned(
          right: 14,
          bottom: 28,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: widget.onLike,
                child: Column(
                  children: [
                    Icon(
                      widget.liked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: widget.liked ? Colors.redAccent : Colors.white,
                      size: 32,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.likesCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: widget.onWhatsAppShare,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Color(0xFF25D366),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(9),
                  child: SvgPicture.string(
                    '<svg viewBox="0 0 24 24" fill="white" xmlns="http://www.w3.org/2000/svg"><path d="M12.04 2C6.58 2 2.13 6.45 2.13 11.91c0 1.75.46 3.45 1.32 4.95L2.05 22l5.25-1.38c1.45.79 3.08 1.21 4.74 1.21 5.46 0 9.91-4.45 9.91-9.91 0-2.65-1.03-5.14-2.9-7.01A9.82 9.82 0 0 0 12.04 2zm0 18.15c-1.48 0-2.93-.4-4.2-1.15l-.3-.18-3.12.82.83-3.04-.2-.31a8.2 8.2 0 0 1-1.26-4.38c0-4.54 3.7-8.24 8.24-8.24 2.2 0 4.27.86 5.82 2.42a8.18 8.18 0 0 1 2.41 5.83c.02 4.54-3.68 8.23-8.22 8.23zm4.52-6.16c-.25-.12-1.47-.72-1.69-.81-.23-.08-.39-.12-.56.12-.17.25-.64.81-.79.97-.14.17-.29.19-.54.06-.25-.12-1.05-.39-1.99-1.23-.74-.66-1.23-1.47-1.38-1.72-.14-.25-.02-.38.11-.5.11-.11.25-.29.37-.43.12-.14.17-.25.25-.41.08-.17.04-.31-.02-.43-.06-.12-.56-1.34-.76-1.84-.2-.48-.41-.42-.56-.43-.14-.01-.31-.01-.48-.01-.17 0-.43.06-.66.31-.23.25-.87.85-.87 2.07 0 1.22.89 2.4 1.01 2.57.12.17 1.75 2.67 4.23 3.74.59.26 1.05.41 1.41.52.59.19 1.13.16 1.56.1.48-.07 1.47-.6 1.67-1.18.21-.58.21-1.07.14-1.18-.06-.1-.23-.17-.48-.29z"/></svg>',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
