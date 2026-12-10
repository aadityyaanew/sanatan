import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';
import '../widgets/spiritual_widgets.dart';

class GitaScreen extends ConsumerStatefulWidget {
  const GitaScreen({super.key});

  @override
  ConsumerState<GitaScreen> createState() => _GitaScreenState();
}

class _GitaScreenState extends ConsumerState<GitaScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final shlokasAsync = ref.watch(gitaShlokasProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.pick('Bhagavad Gita', 'श्रीमद्भगवद्गीता')),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: strings.pick(
                  'Search chapter, verse, or meaning...',
                  'अध्याय, श्लोक या अर्थ खोजें...',
                ),
              ),
            ),
          ),
          Expanded(
            child: shlokasAsync.when(
              data: (shlokas) {
                final filtered = shlokas.where((s) {
                  if (_query.isEmpty) return true;
                  return s.sanskrit.toLowerCase().contains(_query) ||
                      s.meaningEn.toLowerCase().contains(_query) ||
                      s.meaningHi.toLowerCase().contains(_query) ||
                      '${s.chapter}.${s.verse}'.contains(_query);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      strings.pick('No shlokas found', 'कोई श्लोक नहीं मिला'),
                      style: const TextStyle(color: AppColors.mutedText),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, index) {
                    final s = filtered[index];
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
                                  'Adhyaya ${s.chapter} • Shloka ${s.verse}',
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
                                    itemId: s.id,
                                    title: 'Gita ${s.chapter}.${s.verse}',
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.share_outlined,
                                        size: 20),
                                    onPressed: () {
                                      SharePlus.instance.share(
                                        ShareParams(
                                          text:
                                              '${s.sanskrit}\n\nHindi: ${s.meaningHi}\nEnglish: ${s.meaningEn}\n— Bhagavad Gita ${s.chapter}.${s.verse}',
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
                            s.sanskrit,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              height: 1.55,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s.transliteration,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontStyle: FontStyle.italic,
                              color: AppColors.mutedText,
                            ),
                          ),
                          const Divider(height: 20, color: AppColors.divider),
                          Text(
                            'Hindi: ${s.meaningHi}',
                            style: const TextStyle(height: 1.45),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'English: ${s.meaningEn}',
                            style: const TextStyle(
                              height: 1.45,
                              color: AppColors.mutedText,
                            ),
                          ),
                          if (s.commentaryEn.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.creamCard,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                strings.pick(s.commentaryEn, s.commentaryHi),
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.sandalwood,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
