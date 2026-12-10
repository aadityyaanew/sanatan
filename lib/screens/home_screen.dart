import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../core/theme/app_theme.dart';
import '../data/default_spiritual_data.dart';
import '../providers/app_providers.dart';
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
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${strings.goodMorning}, $displayName',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedText,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            Text(strings.appName),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              ref
                  .read(languageProvider.notifier)
                  .setLanguage(lang == 'en' ? 'hi' : 'en');
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.saffronSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.goldLight),
              ),
              child: Text(
                lang == 'en' ? 'हिन्दी' : 'EN',
                style: const TextStyle(
                  color: AppColors.saffron,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: strings.profileAndSettings,
            icon: const Icon(Icons.account_circle_outlined, size: 28),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.saffron,
        onRefresh: () async {
          ref.invalidate(todayPanchangProvider);
          ref.invalidate(currentHoroscopeProvider);
          ref.invalidate(gitaShlokasProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            // Hero Panchang Card
            panchangAsync.when(
              data: (panchang) => Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE65100), Color(0xFFF57C00)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.saffron.withValues(alpha: 0.28),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          strings.dailyPanchang,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            DateFormat('EEE, d MMM').format(panchang.date),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${panchang.tithi} • ${panchang.nakshatra}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${panchang.vara} • ${panchang.samvat}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _HeroPill(
                          icon: Icons.wb_sunny_outlined,
                          label: '${panchang.sunrise} - ${panchang.sunset}',
                        ),
                        const SizedBox(width: 8),
                        _HeroPill(
                          icon: Icons.schedule_rounded,
                          label: 'Rahu: ${panchang.rahukaal}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          ref.read(selectedTabProvider.notifier).setTab(1);
                        },
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: Text(strings.pick('Full Panchang', 'पूरा पंचांग')),
                      ),
                    ),
                  ],
                ),
              ),
              loading: () => const SizedBox(
                height: 170,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SpiritualCard(child: Text('Panchang error: $e')),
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
                      ButtonSegment(value: 'daily', label: Text(strings.daily)),
                      ButtonSegment(value: 'weekly', label: Text(strings.weekly)),
                      ButtonSegment(value: 'monthly', label: Text(strings.monthly)),
                    ],
                    selected: {period},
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
                          style: const TextStyle(height: 1.5, fontSize: 14.5),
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

            const SizedBox(height: 20),

            // Gita Shloka of the Day
            SectionHeader(
              title: strings.gitaVerseOfDay,
              actionLabel: strings.pick('Read Gita', 'गीता पढ़ें'),
              onAction: () => ref.read(selectedTabProvider.notifier).setTab(2),
            ),
            const SizedBox(height: 8),
            shlokasAsync.when(
              data: (list) {
                if (list.isEmpty) return const SizedBox.shrink();
                final shloka = list.first;
                return SpiritualCard(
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
                                icon: const Icon(Icons.share_outlined, size: 20),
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

            const SizedBox(height: 20),

            // Quick Actions
            SectionHeader(
              title: strings.pick('Daily Sadhana', 'दैनिक साधना'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _QuickTile(
                    icon: Icons.temple_hindu_rounded,
                    label: strings.guidedPuja,
                    onTap: () =>
                        ref.read(selectedTabProvider.notifier).setTab(3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickTile(
                    icon: Icons.music_note_rounded,
                    label: '${strings.mantras} & ${strings.aartis}',
                    onTap: () =>
                        ref.read(selectedTabProvider.notifier).setTab(3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickTile(
                    icon: Icons.event_available_rounded,
                    label: strings.tabFestivals,
                    onTap: () =>
                        ref.read(selectedTabProvider.notifier).setTab(4),
                  ),
                ),
              ],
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

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SpiritualCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      child: Column(
        children: [
          Icon(icon, color: AppColors.saffron, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}
