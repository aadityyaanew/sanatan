import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/config/supabase_config.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';
import '../services/device_media_service.dart';

class WallpapersScreen extends ConsumerStatefulWidget {
  const WallpapersScreen({super.key});

  @override
  ConsumerState<WallpapersScreen> createState() => _WallpapersScreenState();
}

class _WallpapersScreenState extends ConsumerState<WallpapersScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadWallpapers();
  }

  Future<void> _loadWallpapers() async {
    setState(() => _loading = true);
    try {
      final rows = await Supabase.instance.client
          .from('wallpapers')
          .select()
          .order('created_at', ascending: false);
      final list = List<Map<String, dynamic>>.from(rows as List);
      _items = list.map((r) {
        return {
          'titleEn': r['title_en']?.toString() ?? 'Wallpaper',
          'titleHi': r['title_hi']?.toString() ?? r['title_en']?.toString() ?? 'वॉलपेपर',
          'symbol': r['symbol']?.toString() ?? 'ॐ',
          'colors': const [Color(0xFF7C83FD), Color(0xFF4E54C8)],
          'imageUrl': StorageConfig.resolveMediaUrl(r['image_url']?.toString()),
          'hasAsset': false,
        };
      }).toList();
    } catch (_) {
      _items = [];
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _applyWallpaper(
    BuildContext context,
    String? imageUrl,
    String title,
    WallpaperTarget target,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    if (imageUrl == null || imageUrl.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No image file available for this wallpaper.')),
      );
      return;
    }

    messenger.showSnackBar(
      const SnackBar(
        content: Text('Applying wallpaper…'),
        duration: Duration(seconds: 2),
      ),
    );

    try {
      await DeviceMediaService.setWallpaperFromUrl(imageUrl, target);
      final label = switch (target) {
        WallpaperTarget.home => 'Home Screen',
        WallpaperTarget.lock => 'Lock Screen',
        WallpaperTarget.both => 'Home & Lock Screen',
      };
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('"$title" set as $label wallpaper!'),
          backgroundColor: AppColors.darkSaffron,
        ),
      );
    } catch (e) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(content: Text('Could not set wallpaper: $e')),
      );
    }
  }

  void _showWallpaperTargetSheet(
    BuildContext context,
    String? imageUrl,
    String title,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF141414),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'Set Wallpaper',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined, color: Colors.white),
              title: const Text('Home Screen', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.of(ctx).pop();
                _applyWallpaper(context, imageUrl, title, WallpaperTarget.home);
              },
            ),
            ListTile(
              leading: const Icon(Icons.lock_outline_rounded, color: Colors.white),
              title: const Text('Lock Screen', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.of(ctx).pop();
                _applyWallpaper(context, imageUrl, title, WallpaperTarget.lock);
              },
            ),
            ListTile(
              leading: const Icon(Icons.smartphone_rounded, color: Colors.white),
              title: const Text('Both Screens', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.of(ctx).pop();
                _applyWallpaper(context, imageUrl, title, WallpaperTarget.both);
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _openPreview(BuildContext context, Map<String, dynamic> w, String title) {
    final imageUrl = w['imageUrl']?.toString();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0A0A0A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    height: 360,
                    width: double.infinity,
                    child: _WallpaperArt(w: w, title: title, large: true),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final url = w['imageUrl']?.toString();
                          SharePlus.instance.share(
                            ShareParams(
                              text: url != null && url.isNotEmpty
                                  ? '🙏 $title HD Wallpaper — $url'
                                  : '🙏 $title HD Wallpaper — Sanatan One',
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFF333333)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.share_rounded, size: 18),
                        label: const Text('Share'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          _showWallpaperTargetSheet(context, imageUrl, title);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkSaffron,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.wallpaper_rounded, size: 18),
                        label: const Text('Set Wallpaper'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Matching Purple-Blue Gradient Banner with integrated back button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7C83FD), Color(0xFF4E54C8)],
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
                            strings.pick('HD Deity Wallpapers', 'एचडी देवी-देवता वॉलपेपर'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            strings.pick(
                              'Tap any image to preview & share',
                              'देखने और शेयर करने के लिए टैप करें',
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
                      Icons.wallpaper_rounded,
                      size: 36,
                      color: Colors.white38,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _loadWallpapers,
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        itemCount: _items.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemBuilder: (_, index) {
                          final w = _items[index];
                          final title =
                              strings.pick(w['titleEn'] as String, w['titleHi'] as String);

                          return ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => _openPreview(context, w, title),
                                child: _WallpaperArt(w: w, title: title),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WallpaperArt extends StatelessWidget {
  final Map<String, dynamic> w;
  final String title;
  final bool large;

  const _WallpaperArt({
    required this.w,
    required this.title,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = w['colors'] as List<Color>;
    final imageUrl = w['imageUrl'] as String?;
    final hasAsset = w['hasAsset'] as bool? ?? false;
    final symbol = w['symbol'] as String? ?? 'ॐ';

    return Stack(
      fit: StackFit.expand,
      children: [
        if (imageUrl != null && imageUrl.isNotEmpty)
          Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          )
        else if (hasAsset)
          Image.asset('assets/images/deity_darshan.jpg', fit: BoxFit.cover)
        else
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withValues(alpha: 0.1),
                Colors.black.withValues(alpha: 0.75),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        if ((imageUrl == null || imageUrl.isEmpty) && !hasAsset)
          Center(
            child: Text(
              symbol,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.88),
                fontSize: large ? 54 : 36,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        Positioned(
          left: 12,
          right: 12,
          bottom: 12,
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
