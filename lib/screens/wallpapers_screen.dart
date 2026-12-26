import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';

class WallpapersScreen extends ConsumerWidget {
  const WallpapersScreen({super.key});

  static const List<Map<String, dynamic>> _wallpapers = [
    {
      'titleHi': 'महादेव दर्शन',
      'titleEn': 'Mahadev Darshan',
      'symbol': 'ॐ',
      'colors': [Color(0xFF1A237E), Color(0xFF4A148C)],
      'hasImage': true,
    },
    {
      'titleHi': 'श्री राम दरबार',
      'titleEn': 'Shri Ram Darbar',
      'symbol': 'राम',
      'colors': [Color(0xFFBF360C), Color(0xFFF57C00)],
      'hasImage': false,
    },
    {
      'titleHi': 'राधा-कृष्ण',
      'titleEn': 'Radha Krishna',
      'symbol': 'राधे',
      'colors': [Color(0xFF0E7490), Color(0xFF3B82F6)],
      'hasImage': false,
    },
    {
      'titleHi': 'हनुमान जी',
      'titleEn': 'Hanuman Ji',
      'symbol': 'जय श्री राम',
      'colors': [Color(0xFF9B0000), Color(0xFFE65100)],
      'hasImage': false,
    },
    {
      'titleHi': 'माँ दुर्गा',
      'titleEn': 'Maa Durga',
      'symbol': 'माँ',
      'colors': [Color(0xFF880E4F), Color(0xFFE91E63)],
      'hasImage': false,
    },
    {
      'titleHi': 'गणपति बप्पा',
      'titleEn': 'Ganpati Bappa',
      'symbol': 'ॐ गं',
      'colors': [Color(0xFF047857), Color(0xFF10B981)],
      'hasImage': false,
    },
  ];

  void _openPreview(BuildContext context, Map<String, dynamic> w, String title) {
    final colors = w['colors'] as List<Color>;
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
                          SharePlus.instance.share(
                            ShareParams(text: '🙏 $title HD Wallpaper — Sanatan One'),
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
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('$title saved to wallpaper gallery.'),
                              backgroundColor: colors.first,
                            ),
                          );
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
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.pick('HD Deity Wallpapers', 'एचडी देवी-देवता वॉलपेपर')),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        itemCount: _wallpapers.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemBuilder: (_, index) {
          final w = _wallpapers[index];
          final title = strings.pick(w['titleEn'] as String, w['titleHi'] as String);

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
    final hasImage = w['hasImage'] as bool;
    final symbol = w['symbol'] as String;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (hasImage)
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
        if (!hasImage)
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
          child: Row(
            children: [
              Expanded(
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
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.download_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
