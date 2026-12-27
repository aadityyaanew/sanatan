import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../data/default_spiritual_data.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../widgets/spiritual_widgets.dart';

class RashifalScreen extends ConsumerStatefulWidget {
  const RashifalScreen({super.key});

  @override
  ConsumerState<RashifalScreen> createState() => _RashifalScreenState();
}

class _RashifalScreenState extends ConsumerState<RashifalScreen> {
  String? _pickedRashiKey;

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final selectedKey = _pickedRashiKey;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Matching Ocean-Blue Gradient Header Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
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
                  IconButton(
                    onPressed: () {
                      if (selectedKey != null) {
                        setState(() => _pickedRashiKey = null);
                      } else {
                        Navigator.of(context).maybePop();
                      }
                    },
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
                          strings.dailyRashiFal,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selectedKey == null
                              ? strings.pick(
                                  'Select your Rashi to view today\'s prediction',
                                  'आज का राशिफल देखने के लिए अपनी राशि चुनें',
                                )
                              : strings.pick(
                                  'Tap below to switch your Rashi anytime',
                                  'कभी भी अपनी राशि बदलें',
                                ),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.nights_stay_rounded,
                    size: 38,
                    color: Colors.white38,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (selectedKey == null)
              _buildRashiGrid(context, strings)
            else
              _buildHoroscopeView(context, strings, selectedKey),
          ],
        ),
      ),
    );
  }

  Widget _buildRashiGrid(BuildContext context, dynamic strings) {
    final savedRashi = ref.watch(selectedRashiProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            strings.pick('Select Your Rashi', 'अपनी राशि चुनें'),
            style: TextStyle(
              color: AppColors.textPrimary(context),
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: DefaultSpiritualData.allRashis.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.96,
          ),
          itemBuilder: (_, index) {
            final RashiInfo rashi = DefaultSpiritualData.allRashis[index];
            final isLastSelected = rashi.key == savedRashi;
            return Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  ref.read(selectedRashiProvider.notifier).setRashi(rashi.key);
                  setState(() => _pickedRashiKey = rashi.key);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isLastSelected
                        ? AppColors.saffronSoftBg(context)
                        : AppColors.cardBg(context),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isLastSelected
                          ? AppColors.saffronColor(context)
                          : AppColors.dividerColor(context),
                      width: isLastSelected ? 1.5 : 1,
                    ),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        rashi.symbol,
                        style: const TextStyle(fontSize: 28),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        strings.pick(rashi.nameEn, rashi.nameHi),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          color: isLastSelected
                              ? AppColors.saffronColor(context)
                              : AppColors.textPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        rashi.westernName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHoroscopeView(
    BuildContext context,
    dynamic strings,
    String rashiKey,
  ) {
    final rashiInfo = DefaultSpiritualData.allRashis.firstWhere(
      (r) => r.key == rashiKey,
      orElse: () => DefaultSpiritualData.allRashis.first,
    );
    final horoscopeAsync = ref.watch(currentHoroscopeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SpiritualCard(
          backgroundColor: AppColors.cardBg(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.saffronSoftBg(context),
                    child: Text(
                      rashiInfo.symbol,
                      style: const TextStyle(fontSize: 26),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${strings.pick(rashiInfo.nameEn, rashiInfo.nameHi)} (${rashiInfo.westernName})',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                        Text(
                          '${rashiInfo.element} Element',
                          style: TextStyle(
                            color: AppColors.textMuted(context),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              horoscopeAsync.when(
                data: (h) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.pick(h.predictionEn, h.predictionHi),
                      style: TextStyle(
                        height: 1.6,
                        fontSize: 15.5,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        Chip(
                          label: Text(
                            '${strings.luckyNumber}: ${h.luckyNumber}',
                          ),
                        ),
                        Chip(
                          label: Text(
                            '${strings.luckyColor}: ${h.luckyColor}',
                          ),
                        ),
                      ],
                    ),
                    if (h.remedyEn.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.saffronSoftBg(context),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.saffronColor(context)
                                .withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          '${strings.pick('Remedy', 'उपाय')}: ${strings.pick(h.remedyEn, h.remedyHi)}',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AppColors.saffronColor(context),
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Text('Error: $e'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => setState(() => _pickedRashiKey = null),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.swap_horiz_rounded, size: 20),
            label: Text(
              strings.pick('Change Rashi', 'राशि बदलें'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
