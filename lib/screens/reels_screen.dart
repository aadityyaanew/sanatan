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
  final PageController _pageCtrl = PageController();
  final Set<String> _likedIds = {};
  final Map<int, VideoPlayerController> _controllerCache = {};
  List<Map<String, dynamic>> _reels = [];
  bool _loading = true;
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadLikedIds();
    _loadReels();
  }

  Future<void> _loadLikedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('liked_reel_ids') ?? const [];
    if (mounted) {
      setState(() => _likedIds.addAll(saved));
    }
  }

  void _preloadAround(int index) {
    for (final i in [index, index + 1, index - 1]) {
      if (i < 0 || i >= _reels.length || _controllerCache.containsKey(i)) continue;
      final url = StorageConfig.resolveMediaUrl(_reels[i]['video_url']?.toString());
      if (url == null || url.isEmpty) continue;
      final ctrl = VideoPlayerController.networkUrl(Uri.parse(url));
      _controllerCache[i] = ctrl;
      ctrl.initialize().then((_) {
        ctrl.setLooping(true);
        if (mounted) setState(() {});
      }).catchError((_) {});
    }
    // Evict distant controllers to keep memory low
    final toRemove = _controllerCache.keys
        .where((k) => (k - index).abs() > 2)
        .toList();
    for (final k in toRemove) {
      _controllerCache.remove(k)?.dispose();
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

  Future<void> _loadReels() async {
    setState(() => _loading = true);
    try {
      final rows = await Supabase.instance.client
          .from('reels')
          .select()
          .order('created_at', ascending: false);
      if (mounted) {
        setState(() {
          _reels = List<Map<String, dynamic>>.from(rows as List);
          _loading = false;
        });
        _preloadAround(_activeIndex);
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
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
        ? '🙏 $title\n\n$videoUrl\n\nShared via Sanatan One'
        : '🙏 $title\n\nShared via Sanatan One';
    final waUri = Uri.parse(
      'https://wa.me/?text=${Uri.encodeComponent(text)}',
    );
    await launchUrl(waUri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final isReelsTab = ref.watch(selectedTabProvider) == 1;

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
                      _preloadAround(i);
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
                        videoUrl: url,
                        isActive: isReelsTab && index == _activeIndex,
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
  final String? videoUrl;
  final bool isActive;
  final String title;
  final String caption;
  final bool liked;
  final int likesCount;
  final VoidCallback onLike;
  final VoidCallback onWhatsAppShare;

  const _ReelPageItem({
    required this.videoUrl,
    required this.isActive,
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
  VideoPlayerController? _controller;
  bool _initialized = false;
  bool _userPaused = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  @override
  void didUpdateWidget(covariant _ReelPageItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller != null && _initialized) {
      if (widget.isActive && !_userPaused) {
        _controller!.play();
      } else {
        _controller!.pause();
      }
    }
  }

  Future<void> _initVideo() async {
    final url = widget.videoUrl;
    if (url == null || url.isEmpty) {
      if (mounted) setState(() => _error = 'Missing video URL');
      return;
    }
    final ctrl = VideoPlayerController.networkUrl(Uri.parse(url));
    _controller = ctrl;
    try {
      await ctrl.initialize();
      await ctrl.setLooping(true);
      if (widget.isActive) {
        try {
          await ctrl.play();
        } catch (_) {
          // Browser autoplay policy: start muted so video plays immediately
          await ctrl.setVolume(0);
          await ctrl.play();
        }
      }
      if (mounted) setState(() => _initialized = true);
    } catch (e) {
      if (mounted) setState(() => _error = 'Video error: $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            if (_controller == null || !_initialized) return;
            if (_controller!.value.volume == 0) {
              _controller!.setVolume(1);
            }
            if (_controller!.value.isPlaying) {
              _userPaused = true;
              _controller!.pause();
            } else {
              _userPaused = false;
              _controller!.play();
            }
            setState(() {});
          },
          child: Container(
            color: Colors.black,
            child: _initialized && _controller != null
                ? IgnorePointer(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: _controller!.value.size.width,
                        height: _controller!.value.size.height,
                        child: VideoPlayer(_controller!),
                      ),
                    ),
                  )
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.orangeAccent),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: () {
                                  setState(() => _error = null);
                                  _initVideo();
                                },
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

        // Instagram-style translucent Play icon when paused
        if (_initialized && _controller != null && (_userPaused || !_controller!.value.isPlaying))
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
        if (_initialized && _controller != null)
          Positioned(
            right: 16,
            top: 48,
            child: GestureDetector(
              onTap: () {
                final nextVol = _controller!.value.volume == 0 ? 1.0 : 0.0;
                _controller!.setVolume(nextVol);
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
                  _controller!.value.volume == 0
                      ? Icons.volume_off_rounded
                      : Icons.volume_up_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),

        // Thin 2px playback progress bar at bottom
        if (_initialized && _controller != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: VideoProgressIndicator(
              _controller!,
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
