import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_theme.dart';
import '../data/default_spiritual_data.dart';
import '../providers/app_providers.dart';
import '../widgets/sacred_icons.dart';
import '../widgets/spiritual_widgets.dart';
import 'profile_screen.dart';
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
    final horoscopeAsync = ref.watch(currentHoroscopeProvider);
    final shlokasAsync = ref.watch(gitaShlokasProvider);
    final selectedRashiKey = ref.watch(selectedRashiProvider);
    final profileAsync = ref.watch(userProfileProvider);

    final rashiInfo = DefaultSpiritualData.allRashis.firstWhere(
      (r) => r.key == selectedRashiKey,
      orElse: () => DefaultSpiritualData.allRashis.first,
    );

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
                        Icons.help_outline_rounded,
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
                          icon: Icons.play_arrow_rounded,
                          label: strings.pick('Daily Darshan', 'दैनिक दर्शन'),
                          bgColor: const Color(0xFFFFEFE6),
                          accentColor: const Color(0xFFE65100),
                          onTap: () {
                            ref.read(devotionTabProvider.notifier).setTab(2);
                            ref.read(selectedTabProvider.notifier).setTab(2);
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Full-Width Featured Hero Banner (like WATCH NOW शिव सती)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          ref.read(devotionTabProvider.notifier).setTab(2);
                          ref.read(selectedTabProvider.notifier).setTab(2);
                        },
                        child: SizedBox(
                          height: 146,
                          width: double.infinity,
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
                          ref.read(selectedTabProvider.notifier).setTab(2);
                        },
                      ),
                      _GradientSevaCard(
                        title: strings.pick('Mantra\nStuti', 'मंत्र, स्तुति\nसुने'),
                        icon: Icons.self_improvement_rounded,
                        colors: const [
                          Color(0xFF9C27B0),
                          Color(0xFFE040FB),
                        ],
                        onTap: () {
                          ref.read(devotionTabProvider.notifier).setTab(0);
                          ref.read(selectedTabProvider.notifier).setTab(2);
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
                        icon: Icons.auto_awesome_rounded,
                        colors: const [
                          Color(0xFF3B82F6),
                          Color(0xFF0E7490),
                        ],
                        onTap: () => showRashiPickerSheet(context, ref),
                      ),
                      _GradientSevaCard(
                        title: strings.pick('Vrat &\nFestivals', 'पर्व और\nत्यौहार'),
                        icon: Icons.temple_hindu_rounded,
                        colors: const [
                          Color(0xFF10B981),
                          Color(0xFF047857),
                        ],
                        onTap: () =>
                            ref.read(selectedTabProvider.notifier).setTab(3),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Daily Darshan & Sankalpa Banner Card
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.cardBg(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.isDark(context)
                            ? AppColors.darkDivider
                            : AppColors.goldLight.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          ref.read(devotionTabProvider.notifier).setTab(2);
                          ref.read(selectedTabProvider.notifier).setTab(2);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  'assets/images/deity_darshan.jpg',
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      strings.pick(
                                        'Morning Darshan & Aarti',
                                        'प्रातः दर्शन एवं आरती',
                                      ),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15.5,
                                        color: AppColors.textPrimary(context),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      strings.pick(
                                        '108 Japa Mala, Mantras & Aartis',
                                        '108 जप माला, मंत्र और आरती',
                                      ),
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.textMuted(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.textMuted(context),
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Personalized Daily Rashi Fal
                  SectionHeader(
                    title: strings.dailyRashiFal,
                    actionLabel: strings.pick('Change Rashi', 'राशि बदलें'),
                    onAction: () => showRashiPickerSheet(context, ref),
                  ),
                  const SizedBox(height: 8),
                  SpiritualCard(
                    backgroundColor: AppColors.softCardBg(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.saffronSoftBg(context),
                              child: Text(
                                rashiInfo.symbol,
                                style: const TextStyle(fontSize: 22),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${strings.pick(rashiInfo.nameEn, rashiInfo.nameHi)} (${rashiInfo.westernName})',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    '${rashiInfo.element} Element',
                                    style: TextStyle(
                                      color: AppColors.textMuted(context),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        horoscopeAsync.when(
                          data: (h) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.pick(h.predictionEn, h.predictionHi),
                                style:
                                    const TextStyle(height: 1.5, fontSize: 14.5),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  Chip(
                                    label: Text('Lucky No: ${h.luckyNumber}'),
                                  ),
                                  Chip(
                                    label: Text('Color: ${h.luckyColor}'),
                                  ),
                                ],
                              ),
                                if (h.remedyEn.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  '${strings.pick('Remedy', 'उपाय')}: ${strings.pick(h.remedyEn, h.remedyHi)}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.saffronColor(context),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          loading: () => const LinearProgressIndicator(),
                          error: (e, _) => Text('Error: $e'),
                        ),
                      ],
                    ),
                  ),

                  Divider(color: AppColors.dividerColor(context)),

                  // Gita Shloka of the Day
                  SectionHeader(
                    title: strings.gitaVerseOfDay,
                  ),
                  const SizedBox(height: 8),
                  shlokasAsync.when(
                    data: (list) {
                      if (list.isEmpty) return const SizedBox.shrink();
                      final dayOfYear = DateTime.now()
                          .difference(DateTime(DateTime.now().year, 1, 0))
                          .inDays;
                      final shloka = list[dayOfYear % list.length];
                      return Container(
                        decoration: BoxDecoration(
                          color: AppColors.isDark(context)
                              ? AppColors.darkGoldCard
                              : const Color(0xFFFFF8E7),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: AppColors.isDark(context)
                                ? AppColors.gold.withValues(alpha: 0.65)
                                : AppColors.gold,
                            width: 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.gold.withValues(
                                alpha: AppColors.isDark(context) ? 0.08 : 0.12,
                              ),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.saffronSoftBg(context),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Chapter ${shloka.chapter}, Verse ${shloka.verse}',
                                    style: TextStyle(
                                      color: AppColors.saffronColor(context),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    BookmarkToggleButton(
                                      itemType: 'shloka',
                                      itemId: shloka.id,
                                      title:
                                          'Gita ${shloka.chapter}.${shloka.verse}',
                                    ),
                                    IconButton(
                                      tooltip: 'WhatsApp',
                                      icon: SvgPicture.asset(
                                        'assets/icons/whatsapp.svg',
                                        width: 22,
                                        height: 22,
                                      ),
                                      onPressed: () async {
                                        final meaning = lang == 'hi'
                                            ? shloka.meaningHi
                                            : shloka.meaningEn;
                                        final text =
                                            '🙏 *आज का श्लोक*\n\n${shloka.sanskrit}\n\n$meaning\n— भगवद्गीता ${shloka.chapter}.${shloka.verse}';
                                        final uri = Uri.parse(
                                          'https://wa.me/?text=${Uri.encodeComponent(text)}',
                                        );
                                        if (!await launchUrl(
                                          uri,
                                          mode: LaunchMode.externalApplication,
                                        )) {
                                          await SharePlus.instance.share(
                                            ShareParams(text: text),
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              shloka.sanskrit,
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w600,
                                height: 1.55,
                                color: AppColors.textPrimary(context),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              strings.pick(shloka.meaningEn, shloka.meaningHi),
                              style: TextStyle(
                                color: AppColors.textMuted(context),
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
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
