import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';
import '../widgets/sacred_icons.dart';
import '../widgets/spiritual_widgets.dart';
import 'gita_screen.dart';
import 'japa_mala_screen.dart';
import 'profile_screen.dart';
import 'rashifal_screen.dart';
import 'ringtones_screen.dart';
import 'status_screen.dart';
import 'wallpapers_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final lang = ref.watch(languageProvider);
    final panchangAsync = ref.watch(todayPanchangProvider);
    final shlokasAsync = ref.watch(gitaShlokasProvider);

    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.saffron,
        onRefresh: () async {
          ref.invalidate(todayPanchangProvider);
          ref.invalidate(currentHoroscopeProvider);
          ref.invalidate(gitaShlokasProvider);
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            // Play-Store Sanatan App Top Bar (Avatar + Search Pill + Profile)
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4A1B08), Color(0xFF1A0A04)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color: AppColors.goldLight,
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'ॐ',
                        style: TextStyle(
                          color: Color(0xFFFFD580),
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColors.isDark(context)
                              ? const Color(0xFF1F1F1F)
                              : const Color(0xFFF2ECE4),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.dividerColor(context),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: AppColors.textMuted(context),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                strings.pick('Search Here', 'यहाँ खोजें'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.textMuted(context),
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.mic_none_rounded,
                              size: 19,
                              color: AppColors.textMuted(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        ref
                            .read(languageProvider.notifier)
                            .setLanguage(lang == 'en' ? 'hi' : 'en');
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.isDark(context)
                              ? const Color(0xFF1F1F1F)
                              : AppColors.saffronSoft,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.dividerColor(context),
                          ),
                        ),
                        child: Text(
                          lang == 'en' ? 'हिन्दी' : 'EN',
                          style: TextStyle(
                            color: AppColors.textPrimary(context),
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: strings.profileAndSettings,
                      padding: const EdgeInsets.only(left: 4),
                      constraints: const BoxConstraints(),
                      icon: Icon(
                        Icons.account_circle_outlined,
                        color: AppColors.textPrimary(context),
                        size: 26,
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2 Quick-Action Pill Cards (like Sanatan App: रिंगटोन लगाएँ / फ़िल्में)
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionPill(
                          icon: Icons.music_note_rounded,
                          label: strings.pick('Ringtones', 'रिंगटोन लगाएँ'),
                          bgColor: const Color(0xFFF1E4FF),
                          accentColor: const Color(0xFF7B2CBF),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const RingtonesScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickActionPill(
                          icon: Icons.calendar_today_rounded,
                          label: strings.pick('Daily Panchang', 'दैनिक पंचांग'),
                          bgColor: const Color(0xFFFFEFE6),
                          accentColor: const Color(0xFFE65100),
                          onTap: () {
                            ref.read(selectedTabProvider.notifier).setTab(2);
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Auto-sliding Hero Carousel: Morning Aarti + Shloka of the Day (+ future slides)
                  _AutoHeroCarousel(
                    height: 158,
                    slides: [
                        // Slide 1: Morning Aarti
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                ref.read(devotionTabProvider.notifier).setTab(2);
                                ref.read(selectedTabProvider.notifier).setTab(3);
                              },
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    'assets/images/deity_darshan.jpg',
                                    fit: BoxFit.cover,
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.black.withValues(alpha: 0.88),
                                          Colors.black.withValues(alpha: 0.45),
                                          Colors.black.withValues(alpha: 0.12),
                                        ],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(18),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          strings.pick('WATCH NOW', 'आज का दर्शन'),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.2,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          strings.pick(
                                            'Morning Aarti',
                                            'प्रातः आरती एवं दर्शन',
                                          ),
                                          style: const TextStyle(
                                            color: Color(0xFFFFD54F),
                                            fontSize: 26,
                                            fontWeight: FontWeight.w800,
                                            height: 1.15,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        panchangAsync.maybeWhen(
                                          data: (p) => Text(
                                            '${p.tithi} • ${p.nakshatra}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          orElse: () => const SizedBox.shrink(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Slide 2: Shloka of the Day
                        shlokasAsync.when(
                          data: (list) {
                            if (list.isEmpty) return const SizedBox.shrink();
                            final dayOfYear = DateTime.now()
                                .difference(DateTime(DateTime.now().year, 1, 0))
                                .inDays;
                            final shloka = list[dayOfYear % list.length];
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const GitaScreen(),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF8C2D05),
                                          Color(0xFFC4510A),
                                          Color(0xFF4D1503),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: const Color(0xFFFFD580)
                                            .withValues(alpha: 0.45),
                                        width: 1.2,
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        // Warm golden aura behind watermark
                                        Positioned(
                                          right: -30,
                                          top: -30,
                                          child: Container(
                                            width: 140,
                                            height: 140,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: RadialGradient(
                                                colors: [
                                                  const Color(0xFFFFD580)
                                                      .withValues(alpha: 0.10),
                                                  Colors.transparent,
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          right: 6,
                                          bottom: -16,
                                          child: Text(
                                            'ॐ',
                                            style: TextStyle(
                                              fontSize: 96,
                                              color: const Color(0xFFFFE59E)
                                                  .withValues(alpha: 0.14),
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            16,
                                            13,
                                            14,
                                            13,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                              0xFFFFE59E)
                                                          .withValues(
                                                              alpha: 0.22),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              20),
                                                      border: Border.all(
                                                        color: const Color(
                                                                0xFFFFE59E)
                                                            .withValues(
                                                                alpha: 0.45),
                                                        width: 0.8,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      '${strings.gitaVerseOfDay} • ${shloka.chapter}.${shloka.verse}',
                                                      style: const TextStyle(
                                                        color:
                                                            Color(0xFFFFEEB1),
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  GestureDetector(
                                                    onTap: () async {
                                                      final meaning = lang ==
                                                              'hi'
                                                          ? shloka.meaningHi
                                                          : shloka.meaningEn;
                                                      final text =
                                                          '🙏 *आज का श्लोक*\n\n${shloka.sanskrit}\n\n$meaning\n— भगवद्गीता ${shloka.chapter}.${shloka.verse}';
                                                      final uri = Uri.parse(
                                                        'https://wa.me/?text=${Uri.encodeComponent(text)}',
                                                      );
                                                      if (!await launchUrl(
                                                        uri,
                                                        mode: LaunchMode
                                                            .externalApplication,
                                                      )) {
                                                        await SharePlus.instance
                                                            .share(
                                                          ShareParams(
                                                              text: text),
                                                        );
                                                      }
                                                    },
                                                    child: SvgPicture.asset(
                                                      'assets/icons/whatsapp.svg',
                                                      width: 32,
                                                      height: 32,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Text(
                                                shloka.sanskrit,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: Color(0xFFFFEEB1),
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.w800,
                                                  height: 1.35,
                                                ),
                                              ),
                                              Text(
                                                strings.pick(
                                                  shloka.meaningEn,
                                                  shloka.meaningHi,
                                                ),
                                                maxLines: 2,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withValues(
                                                          alpha: 0.92),
                                                  fontSize: 12,
                                                  height: 1.3,
                                                  fontWeight:
                                                      FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (_, _) => const SizedBox.shrink(),
                        ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 3x2 Vibrant Gradient Category Grid (Sanatan App Play Store style)
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.88,
                    children: [
                      _GradientSevaCard(
                        title: strings.pick('Set\nWallpaper', 'वॉलपेपर\nलगाएँ'),
                        icon: Icons.wallpaper_rounded,
                        colors: const [
                          Color(0xFF7C83FD),
                          Color(0xFF4E54C8),
                        ],
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const WallpapersScreen(),
                            ),
                          );
                        },
                      ),
                      _GradientSevaCard(
                        title: strings.pick('Aarti\nBhajan', 'आरती\nभजन'),
                        icon: Icons.music_note_rounded,
                        colors: const [
                          Color(0xFFE94E77),
                          Color(0xFFF38181),
                        ],
                        onTap: () {
                          ref.read(devotionTabProvider.notifier).setTab(2);
                          ref.read(selectedTabProvider.notifier).setTab(3);
                        },
                      ),
                      _GradientSevaCard(
                        title: strings.pick('108\nJapa Mala', '108\nजप माला'),
                        icon: Icons.donut_large_rounded,
                        colors: const [
                          Color(0xFF9C27B0),
                          Color(0xFFE040FB),
                        ],
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const JapaMalaScreen(),
                            ),
                          );
                        },
                      ),
                      _GradientSevaCard(
                        title: strings.pick('Daily\nStatus', 'दैनिक\nस्टेटस'),
                        icon: Icons.share_rounded,
                        colors: const [
                          Color(0xFF9B0000),
                          Color(0xFFD32F2F),
                        ],
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const StatusScreen(),
                            ),
                          );
                        },
                      ),
                      _GradientSevaCard(
                        title: strings.pick('Today\nRashifal', 'आज का\nराशिफल'),
                        icon: Icons.nights_stay_rounded,
                        colors: const [
                          Color(0xFF3B82F6),
                          Color(0xFF0E7490),
                        ],
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RashifalScreen(),
                            ),
                          );
                        },
                      ),
                      _GradientSevaCard(
                        title: strings.pick('Vrat &\nFestivals', 'पर्व और\nत्यौहार'),
                        icon: Icons.temple_hindu_rounded,
                        colors: const [
                          Color(0xFF10B981),
                          Color(0xFF047857),
                        ],
                        onTap: () =>
                            ref.read(selectedTabProvider.notifier).setTab(4),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HeroPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1A1A1A)
              : Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
          border: isDark
              ? Border.all(color: const Color(0xFF2A2A2A))
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isDark ? AppColors.darkSaffron : Colors.white,
              size: 15,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SevaIconTile extends StatelessWidget {
  final SacredIconType type;
  final String label;
  final Color iconColor;
  final Color accentColor;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const _SevaIconTile({
    required this.type,
    required this.label,
    required this.iconColor,
    required this.accentColor,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final effectiveIconColor = isDark
        ? Color.lerp(iconColor, Colors.white, 0.28)!
        : iconColor;
    final cardColors = isDark
        ? const [
            Color(0xFF1A1A1A),
            Color(0xFF121212),
          ]
        : [
            Color.lerp(gradientColors.first, Colors.white, 0.35)!,
            gradientColors.first,
          ];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: cardColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF262626)
                  : iconColor.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isDark
                      ? iconColor.withValues(alpha: 0.20)
                      : Colors.white.withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: iconColor.withValues(alpha: isDark ? 0.18 : 0.12),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: SacredIcon(
                  type: type,
                  size: 24,
                  color: effectiveIconColor,
                  accentColor: accentColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: AppColors.textPrimary(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color accentColor;
  final VoidCallback onTap;

  const _QuickActionPill({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: accentColor, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: accentColor,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GradientSevaCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  const _GradientSevaCard({
    required this.title,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              Positioned(
                bottom: -10,
                left: 0,
                right: 0,
                child: Icon(
                  icon,
                  size: 64,
                  color: Colors.white.withValues(alpha: 0.25),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AutoHeroCarousel extends StatefulWidget {
  final List<Widget> slides;
  final double height;

  const _AutoHeroCarousel({
    required this.slides,
    required this.height,
  });

  @override
  State<_AutoHeroCarousel> createState() => _AutoHeroCarouselState();
}

class _AutoHeroCarouselState extends State<_AutoHeroCarousel> {
  final PageController _controller = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    if (widget.slides.length <= 1) return;
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_controller.hasClients || widget.slides.length <= 1) {
        return;
      }
      final next = (_index + 1) % widget.slides.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void didUpdateWidget(covariant _AutoHeroCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slides.length != widget.slides.length) {
      if (_index >= widget.slides.length) _index = 0;
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n is ScrollStartNotification && n.dragDetails != null) {
                _timer?.cancel();
              } else if (n is ScrollEndNotification) {
                _startTimer();
              }
              return false;
            },
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.slides.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => widget.slides[i],
            ),
          ),
          if (widget.slides.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 8,
              child: IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(widget.slides.length, (i) {
                    final active = i == _index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      margin: const EdgeInsets.symmetric(horizontal: 2.5),
                      width: active ? 16 : 5,
                      height: 4,
                      decoration: BoxDecoration(
                        color: active
                            ? const Color(0xFFFFEEB1)
                            : Colors.white.withValues(alpha: 0.38),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  }),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
