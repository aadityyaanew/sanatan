import 'package:flutter/material.dart';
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
    _tabController = TabController(length: 4, vsync: this);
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
    final pujaAsync = ref.watch(pujaGuidesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.tabDevotion),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.saffron,
          unselectedLabelColor: AppColors.mutedText,
          indicatorColor: AppColors.saffron,
          tabs: [
            Tab(text: strings.mantras),
            Tab(text: strings.bhajans),
            Tab(text: strings.aartis),
            Tab(text: strings.guidedPuja),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDevotionalList(devotionalAsync, 'mantra', showJapa: true),
          _buildDevotionalList(devotionalAsync, 'bhajan'),
          _buildDevotionalList(devotionalAsync, 'aarti'),
          _buildPujaList(pujaAsync),
        ],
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
              SpiritualCard(
                backgroundColor: AppColors.saffronSoft,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.pick('108 Japa Mala Counter', '१०८ जप माला'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$_japaCount / 108',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.saffron,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Reset counter',
                      onPressed: () => setState(() => _japaCount = 0),
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                    const SizedBox(width: 4),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.saffron,
                      ),
                      onPressed: () {
                        setState(() {
                          _japaCount = _japaCount >= 108 ? 1 : _japaCount + 1;
                        });
                      },
                      child: Text(strings.pick('Chant +1', 'जप +1')),
                    ),
                  ],
                ),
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
                                  style: const TextStyle(
                                    color: AppColors.mutedText,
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
                              color: AppColors.saffron,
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
                        style: const TextStyle(
                          color: AppColors.mutedText,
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

  Widget _buildPujaList(AsyncValue<List<PujaGuideModel>> pujaAsync) {
    final strings = ref.watch(stringsProvider);
    return pujaAsync.when(
      data: (guides) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        itemCount: guides.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) {
          final guide = guides[index];
          return SpiritualCard(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => GuidedPujaDetailScreen(guide: guide),
                ),
              );
            },
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.saffronSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.temple_hindu_rounded,
                    color: AppColors.saffron,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.pick(guide.titleEn, guide.titleHi),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${guide.deity} • ${guide.durationMinutes} min • ${guide.steps.length} steps',
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          );
        },
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class GuidedPujaDetailScreen extends ConsumerStatefulWidget {
  final PujaGuideModel guide;
  const GuidedPujaDetailScreen({super.key, required this.guide});

  @override
  ConsumerState<GuidedPujaDetailScreen> createState() =>
      _GuidedPujaDetailScreenState();
}

class _GuidedPujaDetailScreenState
    extends ConsumerState<GuidedPujaDetailScreen> {
  final Set<String> _checkedSamagri = {};
  int _activeStep = 0;

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final guide = widget.guide;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.pick(guide.titleEn, guide.titleHi)),
        actions: [
          BookmarkToggleButton(
            itemType: 'puja',
            itemId: guide.id,
            title: guide.titleEn,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          SpiritualCard(
            backgroundColor: AppColors.creamCard,
            child: Text(
              strings.pick(guide.descriptionEn, guide.descriptionHi),
              style: const TextStyle(height: 1.5),
            ),
          ),
          const SizedBox(height: 18),
          SectionHeader(
            title: strings.pick('Puja Samagri Checklist', 'पूजा सामग्री'),
          ),
          const SizedBox(height: 8),
          SpiritualCard(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            child: Column(
              children: guide.samagri.map((item) {
                final checked = _checkedSamagri.contains(item);
                return CheckboxListTile(
                  value: checked,
                  activeColor: AppColors.saffron,
                  title: Text(item),
                  onChanged: (v) {
                    setState(() {
                      if (v == true) {
                        _checkedSamagri.add(item);
                      } else {
                        _checkedSamagri.remove(item);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 18),
          SectionHeader(
            title: strings.pick('Step-by-Step Vidhi', 'पूजा विधि'),
          ),
          const SizedBox(height: 8),
          Stepper(
            physics: const ClampingScrollPhysics(),
            currentStep: _activeStep,
            onStepTapped: (i) => setState(() => _activeStep = i),
            onStepContinue: () {
              if (_activeStep < guide.steps.length - 1) {
                setState(() => _activeStep++);
              }
            },
            onStepCancel: () {
              if (_activeStep > 0) {
                setState(() => _activeStep--);
              }
            },
            steps: guide.steps.map((s) {
              return Step(
                isActive: _activeStep >= (s.step - 1),
                title: Text(strings.pick(s.titleEn, s.titleHi)),
                content: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    strings.pick(s.instructionEn, s.instructionHi),
                    style: const TextStyle(height: 1.5),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
