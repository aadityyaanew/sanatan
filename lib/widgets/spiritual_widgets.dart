import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../data/default_spiritual_data.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import 'rashi_icons.dart';

class SpiritualCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  const SpiritualCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.backgroundColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final card = Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.dividerColor(context)),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : AppColors.sandalwood)
                .withValues(alpha: isDark ? 0.24 : 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );

    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: card,
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary(context),
                ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel!,
              style: TextStyle(
                color: AppColors.saffronColor(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

class BookmarkToggleButton extends ConsumerWidget {
  final String itemType;
  final String itemId;
  final String title;

  const BookmarkToggleButton({
    super.key,
    required this.itemType,
    required this.itemId,
    required this.title,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarksAsync = ref.watch(bookmarksProvider);
    final isSaved = bookmarksAsync.value?.any(
          (b) => b.itemType == itemType && b.itemId == itemId,
        ) ??
        false;

    return IconButton(
      tooltip: isSaved ? 'Remove bookmark' : 'Save bookmark',
      icon: Icon(
        isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
        color: isSaved
            ? AppColors.saffronColor(context)
            : AppColors.textMuted(context),
      ),
      onPressed: () {
        ref.read(bookmarksProvider.notifier).toggle(
              itemType: itemType,
              itemId: itemId,
              title: title,
            );
      },
    );
  }
}

Future<void> showRashiPickerSheet(BuildContext context, WidgetRef ref) async {
  final strings = ref.read(stringsProvider);
  final current = ref.read(selectedRashiProvider);

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.selectRashi,
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: DefaultSpiritualData.allRashis.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.2,
                  ),
                  itemBuilder: (_, index) {
                    final RashiInfo rashi =
                        DefaultSpiritualData.allRashis[index];
                    final selected = rashi.key == current;
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        ref
                            .read(selectedRashiProvider.notifier)
                            .setRashi(rashi.key);
                        Navigator.of(ctx).pop();
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.saffronSoftBg(ctx)
                              : AppColors.cardBg(ctx),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selected
                                ? AppColors.saffronColor(ctx)
                                : AppColors.dividerColor(ctx),
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            RashiIcon(
                              rashiKey: rashi.key,
                              size: 18,
                              selected: selected,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              strings.pick(rashi.nameEn, rashi.nameHi),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                                color: selected
                                    ? AppColors.saffronColor(ctx)
                                    : AppColors.textPrimary(ctx),
                              ),
                            ),
                            Text(
                              rashi.westernName,
                              style: TextStyle(
                                fontSize: 10.5,
                                color: AppColors.textMuted(ctx),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
