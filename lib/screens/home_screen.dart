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
    final rawName = profileAsync.value?.displayName;
    final displayName =
        (rawName == null || rawName.isEmpty || rawName == 'Devotee')
            ? strings.devotee
            : rawName;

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
            // Curved Play-Store Sanatan Temple Header
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: AppColors.isDark(context)
                      ? const [
                          Color(0xFF3A140B),
                          Color(0xFF6B220E),
                          Color(0xFF933312),
                        ]
                      : const [
                          Color(0xFFBF360C),
                          Color(0xFFE65100),
                          Color(0xFFF57C00),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
                border: AppColors.isDark(context)
                    ? Border(
                        bottom: BorderSide(
                          color: AppColors.gold.withValues(alpha: 0.35),
                          width: 1,
                        ),
                      )
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: (AppColors.isDark(context)
                            ? Colors.black
                            : AppColors.saffron)
                        .withValues(alpha: AppColors.isDark(context) ? 0.45 : 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    Positioned(
                      right: -12,
                      top: 10,
                      child: Text(
                        'ॐ',
                        style: TextStyle(
                          fontSize: 130,
                          color: Colors.white.withValues(alpha: 0.08),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Bar
                          Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.goldLight,
                                    width: 1.1,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  'ॐ',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${strings.goodMorning}, $displayName 🙏',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      strings.appName,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  ref
                                      .read(languageProvider.notifier)
                                      .setLanguage(lang == 'en' ? 'hi' : 'en');
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    lang == 'en' ? 'हिन्दी' : 'EN',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: strings.profileAndSettings,
                                icon: const Icon(
                                  Icons.account_circle_outlined,
                                  color: Colors.white,
                                  size: 28,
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
                          const SizedBox(height: 16),

                          // Today's Panchang Strip
                          panchangAsync.when(
                            data: (p) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${p.tithi} • ${p.nakshatra}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      strings.formatShortDate(p.date),
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  strings.localizePanchangText(
                                      '${p.vara} • ${p.samvat}'),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    _HeroPill(
                                      icon: Icons.wb_sunny_outlined,
                                      label: '${p.sunrise} - ${p.sunset}',
                                    ),
                                    const SizedBox(width: 8),
                                    _HeroPill(
                                      icon: Icons.schedule_rounded,
                                      label:
                                          '${strings.rahukaal}: ${p.rahukaal}',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            loading: () => const SizedBox(
                              height: 86,
                              child: Center(
                                child: LinearProgressIndicator(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            error: (e, _) => Text(
                              'Panchang: $e',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2x4 Circular Seva / Features Grid
                  SectionHeader(
                    title: strings.pick('Sacred Seva & Features', 'पवित्र सेवाएँ'),
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.84,
                    children: [
                      _SevaIconTile(
                        type: SacredIconType.panchang,
                        label: strings.tabPanchang,
                        iconColor: const Color(0xFFE65100),
                        accentColor: const Color(0xFFFFB300),
                        gradientColors: const [
                          Color(0xFFFFF0DD),
                          Color(0xFFFFDFBA),
                        ],
                        onTap: () =>
                            ref.read(selectedTabProvider.notifier).setTab(1),
                      ),
                      _SevaIconTile(
                        type: SacredIconType.rashi,
                        label: strings.pick('Rashi Fal', 'राशिफल'),
                        iconColor: const Color(0xFF4A3B8C),
                        accentColor: const Color(0xFFD4AF37),
                        gradientColors: const [
                          Color(0xFFEEEBFA),
                          Color(0xFFDDD6F7),
                        ],
                        onTap: () => showRashiPickerSheet(context, ref),
                      ),
                      _SevaIconTile(
                        type: SacredIconType.mantra,
                        label: strings.mantras,
                        iconColor: const Color(0xFF6D4C41),
                        accentColor: const Color(0xFFD97706),
                        gradientColors: const [
                          Color(0xFFF3EBE7),
                          Color(0xFFE5D4CC),
                        ],
                        onTap: () {
                          ref.read(devotionTabProvider.notifier).setTab(0);
                          ref.read(selectedTabProvider.notifier).setTab(2);
                        },
                      ),
                      _SevaIconTile(
                        type: SacredIconType.aarti,
                        label: strings.aartis,
                        iconColor: const Color(0xFFC62828),
                        accentColor: const Color(0xFFFFB300),
                        gradientColors: const [
                          Color(0xFFFFEBEE),
                          Color(0xFFFFCDD2),
                        ],
                        onTap: () {
                          ref.read(devotionTabProvider.notifier).setTab(2);
                          ref.read(selectedTabProvider.notifier).setTab(2);
                        },
                      ),
                      _SevaIconTile(
                        type: SacredIconType.bhajan,
                        label: strings.bhajans,
                        iconColor: const Color(0xFF00796B),
                        accentColor: const Color(0xFFE0A82E),
                        gradientColors: const [
                          Color(0xFFE0F2F1),
                          Color(0xFFBFE3DF),
                        ],
                        onTap: () {
                          ref.read(devotionTabProvider.notifier).setTab(1);
                          ref.read(selectedTabProvider.notifier).setTab(2);
                        },
                      ),
                      _SevaIconTile(
                        type: SacredIconType.puja,
                        label: strings.pick('108 Japa', '108 जप'),
                        iconColor: const Color(0xFFD97706),
                        accentColor: const Color(0xFFBF360C),
                        gradientColors: const [
                          Color(0xFFFEF3C7),
                          Color(0xFFFDE68A),
                        ],
                        onTap: () {
                          ref.read(devotionTabProvider.notifier).setTab(0);
                          ref.read(selectedTabProvider.notifier).setTab(2);
                        },
                      ),
                      _SevaIconTile(
                        type: SacredIconType.festival,
                        label: strings.tabFestivals,
                        iconColor: const Color(0xFFAD1457),
                        accentColor: const Color(0xFFE8C872),
                        gradientColors: const [
                          Color(0xFFFCE4EC),
                          Color(0xFFF8BBD0),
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
                        color: AppColors.goldLight.withValues(
                          alpha: AppColors.isDark(context) ? 0.35 : 0.5,
                        ),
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
                      final shloka = list.first;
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
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 15),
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
        ? [
            Color.alphaBlend(
              iconColor.withValues(alpha: 0.16),
              const Color(0xFF1E1B24),
            ),
            Color.alphaBlend(
              iconColor.withValues(alpha: 0.08),
              const Color(0xFF16141B),
            ),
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
              color: iconColor.withValues(alpha: isDark ? 0.32 : 0.18),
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
