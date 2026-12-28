import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/localization/app_localizations.dart';
import '../models/models.dart';
import '../services/offline_cache_service.dart';
import '../services/sanatan_repository.dart';

final offlineCacheProvider = Provider<OfflineCacheService>((ref) {
  return OfflineCacheService();
});

final repositoryProvider = Provider<SanatanRepository>((ref) {
  return SanatanRepository(
    Supabase.instance.client,
    ref.watch(offlineCacheProvider),
  );
});

class LanguageNotifier extends Notifier<String> {
  @override
  String build() {
    _load();
    return 'hi';
  }

  Future<void> _load() async {
    final lang = await ref.read(offlineCacheProvider).getLanguage();
    state = lang;
  }

  Future<void> setLanguage(String lang) async {
    state = lang;
    await ref.read(offlineCacheProvider).setLanguage(lang);
    await ref.read(repositoryProvider).updateProfile(preferredLanguage: lang);
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, String>(
  LanguageNotifier.new,
);

final stringsProvider = Provider<AppStrings>((ref) {
  return AppStrings(ref.watch(languageProvider));
});

class SelectedRashiNotifier extends Notifier<String> {
  @override
  String build() {
    _load();
    return 'mesha';
  }

  Future<void> _load() async {
    final rashi = await ref.read(offlineCacheProvider).getSelectedRashi();
    state = rashi;
  }

  Future<void> setRashi(String rashiKey) async {
    state = rashiKey;
    await ref.read(offlineCacheProvider).setSelectedRashi(rashiKey);
    await ref.read(repositoryProvider).updateProfile(rashi: rashiKey);
  }
}

final selectedRashiProvider = NotifierProvider<SelectedRashiNotifier, String>(
  SelectedRashiNotifier.new,
);

class SelectedTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setTab(int index) => state = index;
}

final selectedTabProvider = NotifierProvider<SelectedTabNotifier, int>(
  SelectedTabNotifier.new,
);

class DevotionTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setTab(int index) => state = index;
}

final devotionTabProvider = NotifierProvider<DevotionTabNotifier, int>(
  DevotionTabNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _load();
    return ThemeMode.system;
  }

  Future<void> _load() async {
    final saved = await ref.read(offlineCacheProvider).getThemeMode();
    state = _fromString(saved);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref.read(offlineCacheProvider).setThemeMode(_toString(mode));
  }

  static ThemeMode _fromString(String value) {
    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  static String _toString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
      case ThemeMode.light:
        return 'light';
    }
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

final authStateProvider = StreamProvider<AuthState>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange;
});

final userProfileProvider = FutureProvider<UserProfileModel?>((ref) async {
  ref.watch(authStateProvider);
  return ref.read(repositoryProvider).fetchProfile();
});

final todayPanchangProvider = FutureProvider<PanchangModel>((ref) {
  return ref.read(repositoryProvider).fetchPanchang(DateTime.now());
});

final horoscopePeriodProvider =
    NotifierProvider<HoroscopePeriodNotifier, String>(
  HoroscopePeriodNotifier.new,
);

class HoroscopePeriodNotifier extends Notifier<String> {
  @override
  String build() => 'daily';
  void setPeriod(String period) => state = period;
}

final currentHoroscopeProvider = FutureProvider<RashiHoroscopeModel>((ref) {
  final rashi = ref.watch(selectedRashiProvider);
  final period = ref.watch(horoscopePeriodProvider);
  return ref.read(repositoryProvider).fetchHoroscope(rashi, period);
});

final gitaShlokasProvider = FutureProvider<List<GitaShlokaModel>>((ref) {
  return ref.read(repositoryProvider).fetchGitaShlokas();
});

final devotionalItemsProvider =
    FutureProvider<List<DevotionalItemModel>>((ref) {
  return ref.read(repositoryProvider).fetchDevotionalItems();
});

final pujaGuidesProvider = FutureProvider<List<PujaGuideModel>>((ref) {
  return ref.read(repositoryProvider).fetchPujaGuides();
});

final festivalsProvider = FutureProvider<List<FestivalModel>>((ref) {
  return ref.read(repositoryProvider).fetchFestivals();
});

class BookmarksNotifier extends AsyncNotifier<List<BookmarkModel>> {
  @override
  Future<List<BookmarkModel>> build() {
    ref.watch(authStateProvider);
    return ref.read(repositoryProvider).fetchBookmarks();
  }

  Future<void> toggle({
    required String itemType,
    required String itemId,
    required String title,
  }) async {
    final updated = await ref.read(repositoryProvider).toggleBookmark(
          itemType: itemType,
          itemId: itemId,
          title: title,
        );
    state = AsyncData(updated);
  }
}

final bookmarksProvider =
    AsyncNotifierProvider<BookmarksNotifier, List<BookmarkModel>>(
  BookmarksNotifier.new,
);
