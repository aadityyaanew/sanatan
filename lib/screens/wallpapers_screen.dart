import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/config/supabase_config.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';

class WallpapersScreen extends ConsumerStatefulWidget {
  const WallpapersScreen({super.key});

  @override
  ConsumerState<WallpapersScreen> createState() => _WallpapersScreenState();
}

class _WallpapersScreenState extends ConsumerState<WallpapersScreen> {
  static const List<Map<String, dynamic>> _fallbackWallpapers = [
    {
      'titleHi': 'महादेव दर्शन',
      'titleEn': 'Mahadev Darshan',
      'symbol': 'ॐ',
      'colors': [Color(0xFF1A237E), Color(0xFF4A148C)],
      'imageUrl': null,
      'hasAsset': true,
    },
    {
      'titleHi': 'श्री राम दरबार',
      'titleEn': 'Shri Ram Darbar',
      'symbol': 'राम',
      'colors': [Color(0xFFBF360C), Color(0xFFF57C00)],
      'imageUrl': null,
      'hasAsset': false,
    },
    {
      'titleHi': 'राधा-कृष्ण',
      'titleEn': 'Radha Krishna',
      'symbol': 'राधे',
      'colors': [Color(0xFF0E7490), Color(0xFF3B82F6)],
      'imageUrl': null,
      'hasAsset': false,
    },
    {
      'titleHi': 'हनुमान जी',
      'titleEn': 'Hanuman Ji',
      'symbol': 'जय श्री राम',
      'colors': [Color(0xFF9B0000), Color(0xFFE65100)],
      'imageUrl': null,
      'hasAsset': false,
    },
    {
      'titleHi': 'माँ दुर्गा',
      'titleEn': 'Maa Durga',
      'symbol': 'माँ',
      'colors': [Color(0xFF880E4F), Color(0xFFE91E63)],
      'imageUrl': null,
      'hasAsset': false,
    },
    {
      'titleHi': 'गणपति बप्पा',
      'titleEn': 'Ganpati Bappa',
      'symbol': 'ॐ गं',
      'colors': [Color(0xFF047857), Color(0xFF10B981)],
      'imageUrl': null,
      'hasAsset': false,
    },
  ];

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
      if (list.isNotEmpty) {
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
      } else {
        _items = _fallbackWallpapers;
      }
    } catch (_) {
      _items = _fallbackWallpapers;
    }
    if (mounted) setState(() => _loading = false);
  }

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
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.pick('HD Deity Wallpapers', 'एचडी देवी-देवता वॉलपेपर')),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadWallpapers,
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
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
