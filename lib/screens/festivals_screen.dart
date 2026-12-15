import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';
import '../services/notification_service.dart';
import '../widgets/spiritual_widgets.dart';

class FestivalsScreen extends ConsumerWidget {
  const FestivalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final festivalsAsync = ref.watch(festivalsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.pick('Hindu Festivals', 'हिन्दू पर्व एवं त्योहार')),
      ),
      body: festivalsAsync.when(
        data: (festivals) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          itemCount: festivals.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, index) {
            final f = festivals[index];
            final daysAway = f.festivalDate.difference(DateTime.now()).inDays;

            return SpiritualCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.saffronSoftBg(context),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          DateFormat('dd MMM yyyy').format(f.festivalDate),
                          style: TextStyle(
                            color: AppColors.saffronColor(context),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (daysAway >= 0)
                        Text(
                          'In $daysAway days',
                          style: TextStyle(
                            color: AppColors.textMuted(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      const Spacer(),
                      BookmarkToggleButton(
                        itemType: 'festival',
                        itemId: f.id,
                        title: f.nameEn,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    strings.pick(f.nameEn, f.nameHi),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tithi: ${f.tithi}',
                    style: TextStyle(
                      color: AppColors.saffronColor(context),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    strings.pick(f.significanceEn, f.significanceHi),
                    style: const TextStyle(height: 1.45),
                  ),
                  if (f.ritualsEn.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${strings.pick('Rituals', 'विधि')}: ${strings.pick(f.ritualsEn, f.ritualsHi)}',
                      style: TextStyle(
                        color: AppColors.textMuted(context),
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.notifications_active_outlined,
                          size: 18),
                      label: Text(strings.remindMe),
                      onPressed: () async {
                        await NotificationService.instance.requestPermissions();
                        await NotificationService.instance
                            .scheduleFestivalReminder(
                          id: 2000 + index,
                          festivalName: f.nameEn,
                          festivalDate: f.festivalDate,
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Reminder scheduled 1 day before ${f.nameEn}.',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
