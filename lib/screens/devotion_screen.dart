import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import 'audio_player_screen.dart';

class DevotionScreen extends ConsumerStatefulWidget {
  const DevotionScreen({super.key});

  @override
  ConsumerState<DevotionScreen> createState() => _DevotionScreenState();
}

class _DevotionScreenState extends ConsumerState<DevotionScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    final initialTab = ref.read(devotionTabProvider).clamp(0, 2);
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: initialTab,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging &&
          ref.read(devotionTabProvider) != _tabController.index) {
        ref.read(devotionTabProvider.notifier).setTab(_tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _openPlayer(DevotionalItemModel item) async {
    final strings = ref.read(stringsProvider);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AudioPlayerScreen(
          title: strings.pick(item.titleEn, item.titleHi),
          subtitle: item.deity,
          audioUrl: item.audioUrl,
          categoryLabel: item.category,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final devotionalAsync = ref.watch(devotionalItemsProvider);
    ref.listen<int>(devotionTabProvider, (_, next) {
      if (next >= 0 && next < 3 && _tabController.index != next) {
        _tabController.animateTo(next);
      }
    });

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Vibrant Magenta-Purple Header Banner (matches Home Screen)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF9C27B0), Color(0xFFE040FB)],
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
                            strings.tabDevotion,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            strings.pick(
                              'Mantra • Bhajan • Aarti',
                              'मंत्र • भजन • आरती',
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
                      Icons.self_improvement_rounded,
                      size: 42,
                      color: Colors.white38,
                    ),
                  ],
                ),
              ),
            ),
            // Pill-style Tab Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.cardBg(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.dividerColor(context)),
                ),
                child: TabBar(
                  controller: _tabController,
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.textMuted(context),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: AppColors.saffronColor(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tabs: [
                    Tab(text: strings.mantras),
                    Tab(text: strings.bhajans),
                    Tab(text: strings.aartis),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildDevotionalList(devotionalAsync, 'mantra'),
                  _buildDevotionalList(devotionalAsync, 'bhajan'),
                  _buildDevotionalList(devotionalAsync, 'aarti'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDevotionalList(
    AsyncValue<List<DevotionalItemModel>> itemsAsync,
    String category,
  ) {
    final strings = ref.watch(stringsProvider);
    final iconData = category == 'aarti'
        ? Icons.local_fire_department_rounded
        : category == 'bhajan'
            ? Icons.music_note_rounded
            : Icons.self_improvement_rounded;

    return itemsAsync.when(
      data: (items) {
        final filtered = items.where((i) => i.category == category).toList();
        if (filtered.isEmpty) {
          return Center(
            child: Text(
              strings.pick('No tracks available yet.', 'अभी कोई ऑडियो उपलब्ध नहीं है।'),
              style: TextStyle(color: AppColors.textMuted(context)),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          itemCount: filtered.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, idx) {
            final item = filtered[idx];
            return Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _openPlayer(item),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.dividerColor(context)),
                  ),
                  child: Row(
                    children: [
                      // Sleek Kuku FM-style Thumbnail Badge
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.saffronSoftBg(context),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          iconData,
                          color: AppColors.saffronColor(context),
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Title & Deity
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.pick(item.titleEn, item.titleHi),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.textPrimary(context),
                                fontWeight: FontWeight.w700,
                                fontSize: 15.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.deity,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.textMuted(context),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Play Button
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.saffronColor(context),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}
