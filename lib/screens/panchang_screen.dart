import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../data/default_spiritual_data.dart';
import '../providers/app_providers.dart';
import '../widgets/spiritual_widgets.dart';

class PanchangScreen extends ConsumerWidget {
  const PanchangScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final panchangAsync = ref.watch(todayPanchangProvider);
    final selectedRashi = ref.watch(selectedRashiProvider);
    final horoscopeAsync = ref.watch(currentHoroscopeProvider);

    return Scaffold(
      appBar: AppBar(title: Text(strings.dailyPanchang)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          panchangAsync.when(
            data: (p) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Vibrant Ocean-Blue Header Banner (Sanatan App Play Store style)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF3B82F6), Color(0xFF0E7490)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.formatFullDate(p.date),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              strings.localizePanchangText(
                                  '${p.samvat} • ${p.paksha}'),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.calendar_month_rounded,
                        size: 46,
                        color: Colors.white38,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SpiritualCard(
                  backgroundColor: AppColors.cardBg(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PanchangRow(strings.tithi, p.tithi),
                      _PanchangRow(strings.nakshatra, p.nakshatra),
                      _PanchangRow(strings.yoga, p.yoga),
                      _PanchangRow(strings.karana, p.karana),
                      _PanchangRow(strings.vara, p.vara),
                      _PanchangRow(strings.sunrise, p.sunrise),
                      _PanchangRow(strings.sunset, p.sunset),
                      _PanchangRow(strings.abhijitMuhurat, p.abhijitMuhurat),
                      _PanchangRow(strings.rahukaal, p.rahukaal,
                          highlight: true),
                      if (p.notesEn.isNotEmpty) ...[
                        Divider(height: 24, color: AppColors.dividerColor(context)),
                        Text(
                          strings.pick(p.notesEn, p.notesHi),
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => SpiritualCard(child: Text('Error: $e')),
          ),
          const SizedBox(height: 22),
          SectionHeader(title: strings.dailyRashiFal),
          const SizedBox(height: 8),
          SizedBox(
            height: 86,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: DefaultSpiritualData.allRashis.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final r = DefaultSpiritualData.allRashis[index];
                final isSelected = r.key == selectedRashi;
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () =>
                      ref.read(selectedRashiProvider.notifier).setRashi(r.key),
                  child: Container(
                    width: 84,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.saffronSoftBg(context)
                          : AppColors.cardBg(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.saffronColor(context)
                            : AppColors.dividerColor(context),
                      ),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(r.symbol, style: const TextStyle(fontSize: 20)),
                        const SizedBox(height: 4),
                        Text(
                          strings.pick(r.nameEn, r.nameHi),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? AppColors.saffronColor(context)
                                : AppColors.textPrimary(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          horoscopeAsync.when(
            data: (h) => SpiritualCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.pick(h.predictionEn, h.predictionHi),
                    style: const TextStyle(height: 1.55, fontSize: 14.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${strings.luckyNumber}: ${h.luckyNumber}  •  ${strings.luckyColor}: ${h.luckyColor}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted(context),
                    ),
                  ),
                ],
              ),
            ),
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Error: $e'),
          ),
        ],
      ),
    );
  }
}

class _PanchangRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _PanchangRow(this.label, this.value, {this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.textMuted(context),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: highlight
                    ? AppColors.saffronColor(context)
                    : AppColors.textPrimary(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
