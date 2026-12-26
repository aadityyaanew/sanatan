import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../core/config/supabase_config.dart';
import '../core/theme/app_theme.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../widgets/spiritual_widgets.dart';

class DevotionScreen extends ConsumerStatefulWidget {
  const DevotionScreen({super.key});

  @override
  ConsumerState<DevotionScreen> createState() => _DevotionScreenState();
}

class _DevotionScreenState extends ConsumerState<DevotionScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _playingId;
  int _japaCount = 0;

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
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _toggleAudio(DevotionalItemModel item) async {
    if (item.audioUrl == null || item.audioUrl!.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Audio stream not uploaded yet; use the lyrics & 108 Japa counter.',
          ),
        ),
      );
      return;
    }

    if (_playingId == item.id && _audioPlayer.playing) {
      await _audioPlayer.pause();
      setState(() => _playingId = null);
    } else {
      final resolvedUrl = StorageConfig.resolveMediaUrl(item.audioUrl);
      if (resolvedUrl == null) return;
      await _audioPlayer.setUrl(resolvedUrl);
      await _audioPlayer.play();
      setState(() => _playingId = item.id);
    }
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
                              'Mantra • Bhajan • Aarti & 108 Japa',
                              'मंत्र • भजन • आरती और 108 जप',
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
                  _buildDevotionalList(devotionalAsync, 'mantra', showJapa: true),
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
    String category, {
    bool showJapa = false,
  }) {
    final strings = ref.watch(stringsProvider);
    return itemsAsync.when(
      data: (items) {
        final filtered = items.where((i) => i.category == category).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            if (showJapa) ...[
              _JapaMalaRingCard(
                count: _japaCount,
                title: strings.pick('108 Rudraksha Japa Mala', '108 रुद्राक्ष जप माला'),
                tapLabel: strings.pick('Tap Bead', 'मनका जपें'),
                onTapBead: () {
                  final next = _japaCount >= 108 ? 1 : _japaCount + 1;
                  if (next == 108) {
                    HapticFeedback.mediumImpact();
                  } else {
                    HapticFeedback.lightImpact();
                  }
                  setState(() => _japaCount = next);
                },
                onReset: () => setState(() => _japaCount = 0),
              ),
              const SizedBox(height: 14),
            ],
            ...filtered.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SpiritualCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  strings.pick(item.titleEn, item.titleHi),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  item.deity,
                                  style: TextStyle(
                                    color: AppColors.textMuted(context),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Play audio',
                            icon: Icon(
                              _playingId == item.id
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.play_circle_fill_rounded,
                              color: AppColors.saffronColor(context),
                              size: 30,
                            ),
                            onPressed: () => _toggleAudio(item),
                          ),
                          BookmarkToggleButton(
                            itemType: 'devotional',
                            itemId: item.id,
                            title: item.titleEn,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.lyricsSa,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.6,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.meaningEn,
                        style: TextStyle(
                          color: AppColors.textMuted(context),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _JapaMalaRingCard extends StatelessWidget {
  final int count;
  final String title;
  final String tapLabel;
  final VoidCallback onTapBead;
  final VoidCallback onReset;

  const _JapaMalaRingCard({
    required this.count,
    required this.title,
    required this.tapLabel,
    required this.onTapBead,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return SpiritualCard(
      backgroundColor: AppColors.softCardBg(context),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppColors.textPrimary(context),
                ),
              ),
              IconButton(
                tooltip: 'Reset mala',
                onPressed: onReset,
                icon: const Icon(Icons.refresh_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: onTapBead,
            child: SizedBox(
              width: 148,
              height: 148,
              child: CustomPaint(
                painter: _MalaRingPainter(progress: count / 108),
                child: Center(
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.saffron, AppColors.saffronLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.goldLight, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.saffron.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$count / 108',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tapLabel,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MalaRingPainter extends CustomPainter {
  final double progress;
  _MalaRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    const totalBeads = 27;
    final filledBeads = (progress.clamp(0.0, 1.0) * totalBeads).round();
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    final filledPaint = Paint()..color = AppColors.saffron;
    final emptyPaint = Paint()..color = AppColors.goldLight.withValues(alpha: 0.5);
    final meruPaint = Paint()..color = AppColors.gold;

    for (int i = 0; i < totalBeads; i++) {
      final angle = (2 * math.pi * i) / totalBeads - math.pi / 2;
      final pos = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final isMeru = i == 0;
      canvas.drawCircle(
        pos,
        isMeru ? 6.0 : 4.2,
        isMeru ? meruPaint : (i <= filledBeads && filledBeads > 0 ? filledPaint : emptyPaint),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MalaRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
