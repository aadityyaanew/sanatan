import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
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
    final period = ref.watch(horoscopePeriodProvider);
    final profileAsync = ref.watch(userProfileProvider);

    final rashiInfo = DefaultSpiritualData.allRashis.firstWhere(
      (r) => r.key == selectedRashiKey,
      orElse: () => DefaultSpiritualData.allRashis.first,
    );
    final displayName = profileAsync.value?.displayName ?? 'Devotee';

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
                gradient: const LinearGradient(
                  colors: [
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
                boxShadow: [
                  BoxShadow(
                    color: AppColors.saffron.withValues(alpha: 0.25),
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
                                      DateFormat('EEE, d MMM').format(p.date),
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
                                  '${p.vara} • ${p.samvat}',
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
                                      label: 'Rahu: ${p.rahukaal}',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            loading: () => const LinearProgressIndicator(
                              color: Colors.white,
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
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.88,
                    children: [
                      _SevaIconTile(
                        type: SacredIconType.panchang,
                        label: strings.tabPanchang,
                        onTap: () =>
                            ref.read(selectedTabProvider.notifier).setTab(1),
                      ),
                      _SevaIconTile(
                        type: SacredIconType.rashi,
                        label: strings.pick('Rashi Fal', 'राशिफल'),
                        onTap: () => showRashiPickerSheet(context, ref),
                      ),
                      _SevaIconTile(
                        type: SacredIconType.gita,
                        label: strings.tabGita,
                        onTap: () =>
                            ref.read(selectedTabProvider.notifier).setTab(2),
                      ),
                      _SevaIconTile(
                        type: SacredIconType.mantra,
                        label: strings.mantras,
                        onTap: () =>
                            ref.read(selectedTabProvider.notifier).setTab(3),
                      ),
                      _SevaIconTile(
                        type: SacredIconType.aarti,
                        label: strings.aartis,
                        onTap: () =>
                            ref.read(selectedTabProvider.notifier).setTab(3),
                      ),
                      _SevaIconTile(
                        type: SacredIconType.bhajan,
                        label: strings.bhajans,
                        onTap: () =>
                            ref.read(selectedTabProvider.notifier).setTab(3),
                      ),
                      _SevaIconTile(
                        type: SacredIconType.puja,
                        label: strings.pick('108 Japa', '108 जप'),
                        onTap: () =>
                            ref.read(selectedTabProvider.notifier).setTab(3),
                      ),
                      _SevaIconTile(
                        type: SacredIconType.festival,
                        label: strings.tabFestivals,
                        onTap: () =>
                            ref.read(selectedTabProvider.notifier).setTab(4),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Daily Darshan & Sankalpa Banner Card
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFF5E1), Color(0xFFFFE5BE)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.goldLight, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.gold.withValues(alpha: 0.14),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      borderRadius: BorderRadius.circular(22),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () =>
                            ref.read(selectedTabProvider.notifier).setTab(3),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.saffron
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        strings.pick('DAILY SEVA', 'दैनिक सेवा'),
                                        style: const TextStyle(
                                          color: AppColors.saffron,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      strings.pick(
                                        'Morning Darshan & Aarti',
                                        'प्रातः दर्शन एवं आरती',
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16,
                                        color: AppColors.sandalwood,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      strings.pick(
                                        '108 Japa Mala, Mantras & Aartis',
                                        '108 जप माला, मंत्र और आरती',
                                      ),
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.mutedText,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.saffron,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            strings.pick(
                                              'Start Puja',
                                              'पूजा आरंभ करें',
                                            ),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            color: Colors.white,
                                            size: 14,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.gold,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.saffron
                                          .withValues(alpha: 0.18),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    'assets/images/deity_darshan.jpg',
                                    fit: BoxFit.cover,
                                  ),
                                ),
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
                    backgroundColor: AppColors.creamCard,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.saffronSoft,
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
                                    style: const TextStyle(
                                      color: AppColors.mutedText,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SegmentedButton<String>(
                          segments: [
                            ButtonSegment(
                                value: 'daily', label: Text(strings.daily)),
                            ButtonSegment(
                                value: 'weekly', label: Text(strings.weekly)),
                          ],
                          selected: {period == 'monthly' ? 'daily' : period},
                          onSelectionChanged: (s) {
                            ref
                                .read(horoscopePeriodProvider.notifier)
                                .setPeriod(s.first);
                          },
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
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.saffron,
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

                  const LotusDivider(),

                  // Gita Shloka of the Day
                  SectionHeader(
                    title: strings.gitaVerseOfDay,
                    actionLabel: strings.pick('Read Gita', 'गीता पढ़ें'),
                    onAction: () =>
                        ref.read(selectedTabProvider.notifier).setTab(2),
                  ),
                  const SizedBox(height: 8),
                  shlokasAsync.when(
                    data: (list) {
                      if (list.isEmpty) return const SizedBox.shrink();
                      final shloka = list.first;
                      return Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E7),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: AppColors.gold,
                            width: 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.gold.withValues(alpha: 0.12),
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
                                    color: AppColors.saffronSoft,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Chapter ${shloka.chapter}, Verse ${shloka.verse}',
                                    style: const TextStyle(
                                      color: AppColors.saffron,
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
                                      icon: const Icon(Icons.share_outlined,
                                          size: 20),
                                      onPressed: () {
                                        SharePlus.instance.share(
                                          ShareParams(
                                            text:
                                                '${shloka.sanskrit}\n\n${shloka.meaningEn}\n— Bhagavad Gita ${shloka.chapter}.${shloka.verse}',
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              shloka.sanskrit,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w600,
                                height: 1.55,
                                color: AppColors.sandalwood,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              strings.pick(shloka.meaningEn, shloka.meaningHi),
                              style: const TextStyle(
                                color: AppColors.mutedText,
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
  final VoidCallback onTap;

  const _SevaIconTile({
    required this.type,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF5E4), Color(0xFFFFE4BE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.gold, width: 1.3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: SacredIcon(type: type, size: 28),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 11.5,
              color: AppColors.sandalwood,
            ),
          ),
        ],
      ),
    );
  }
}
