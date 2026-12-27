import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_providers.dart';
import 'screens/admin/admin_panel_route.dart';
import 'screens/devotion_screen.dart';
import 'screens/festivals_screen.dart';
import 'screens/home_screen.dart';
import 'screens/panchang_screen.dart';
import 'screens/reels_screen.dart';
import 'services/app_update_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  await NotificationService.instance.init();

  runApp(const ProviderScope(child: SanatanDharmaApp()));
}

class SanatanDharmaApp extends ConsumerWidget {
  const SanatanDharmaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: strings.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routes: {
        '/adminpanel': (_) => const AdminPanelRoute(),
      },
      home: const MainShell(),
    );
  }
}

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  static const _screens = [
    HomeScreen(),
    ReelsScreen(),
    PanchangScreen(),
    DevotionScreen(),
    FestivalsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppUpdateService.instance.checkForUpdate(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(selectedTabProvider);
    final strings = ref.watch(stringsProvider);

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && currentIndex != 0) {
          ref.read(selectedTabProvider.notifier).setTab(0);
        }
      },
      child: Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.dividerColor(context))),
        ),
        child: NavigationBar(
          height: 58,
          backgroundColor: AppColors.isDark(context)
              ? const Color(0xFF0A0A0A)
              : Colors.white,
          indicatorColor: Colors.transparent,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          selectedIndex: currentIndex,
          onDestinationSelected: (idx) {
            ref.read(selectedTabProvider.notifier).setTab(idx);
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: strings.tabHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.play_circle_outline_rounded, size: 28),
              selectedIcon: const Icon(Icons.play_circle_rounded, size: 28),
              label: strings.pick('Reels', 'रील्स'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_today_outlined),
              selectedIcon: const Icon(Icons.calendar_today_rounded),
              label: strings.tabPanchang,
            ),
            NavigationDestination(
              icon: const Icon(Icons.self_improvement_outlined),
              selectedIcon: const Icon(Icons.self_improvement_rounded),
              label: strings.tabDevotion,
            ),
            NavigationDestination(
              icon: const Icon(Icons.temple_hindu_outlined),
              selectedIcon: const Icon(Icons.temple_hindu_rounded),
              label: strings.tabFestivals,
            ),
          ],
        ),
      ),
    ),
    );
  }
}
