import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/default_spiritual_data.dart';
import '../models/models.dart';
import 'offline_cache_service.dart';

class SanatanRepository {
  final SupabaseClient _client;
  final OfflineCacheService _cache;

  SanatanRepository(this._client, this._cache);

  User? get currentUser => _client.auth.currentUser;

  Future<PanchangModel> fetchPanchang(DateTime date) async {
    final dateKey = date.toIso8601String().split('T').first;
    try {
      final rows = await _client
          .from('panchang_daily')
          .select()
          .eq('date', dateKey)
          .limit(1);
      if (rows.isNotEmpty) {
        final model = PanchangModel.fromJson(rows.first);
        await _cache.saveJson('panchang_$dateKey', model.toJson());
        return model;
      }
    } catch (_) {}

    final cached = await _cache.readJson('panchang_$dateKey');
    if (cached is Map<String, dynamic>) {
      return PanchangModel.fromJson(cached);
    }
    return DefaultSpiritualData.panchangForToday();
  }

  Future<RashiHoroscopeModel> fetchHoroscope(
    String rashiKey,
    String period,
  ) async {
    final cacheKey = 'horoscope_${rashiKey}_$period';
    try {
      final rows = await _client
          .from('rashi_horoscopes')
          .select()
          .eq('rashi_key', rashiKey)
          .eq('period', period)
          .order('effective_date', ascending: false)
          .limit(1);
      if (rows.isNotEmpty) {
        final model = RashiHoroscopeModel.fromJson(rows.first);
        await _cache.saveJson(cacheKey, model.toJson());
        return model;
      }
    } catch (_) {}

    final cached = await _cache.readJson(cacheKey);
    if (cached is Map<String, dynamic>) {
      return RashiHoroscopeModel.fromJson(cached);
    }
    return DefaultSpiritualData.horoscopeFor(rashiKey, period);
  }

  Future<List<GitaShlokaModel>> fetchGitaShlokas() async {
    try {
      final rows = await _client
          .from('gita_shlokas')
          .select()
          .order('chapter', ascending: true)
          .order('verse', ascending: true);
      if (rows.isNotEmpty) {
        final list = rows.map(GitaShlokaModel.fromJson).toList();
        await _cache.saveJson('gita_shlokas', list.map((e) => e.toJson()).toList());
        return list;
      }
    } catch (_) {}

    final cached = await _cache.readJson('gita_shlokas');
    if (cached is List && cached.isNotEmpty) {
      return cached
          .whereType<Map<String, dynamic>>()
          .map(GitaShlokaModel.fromJson)
          .toList();
    }
    return DefaultSpiritualData.shlokas;
  }

  Future<List<DevotionalItemModel>> fetchDevotionalItems() async {
    try {
      final rows = await _client
          .from('devotional_items')
          .select()
          .order('is_featured', ascending: false);
      if (rows.isNotEmpty) {
        final list = rows.map(DevotionalItemModel.fromJson).toList();
        await _cache.saveJson('devotional', list.map((e) => e.toJson()).toList());
        return list;
      }
    } catch (_) {}

    final cached = await _cache.readJson('devotional');
    if (cached is List && cached.isNotEmpty) {
      return cached
          .whereType<Map<String, dynamic>>()
          .map(DevotionalItemModel.fromJson)
          .toList();
    }
    return DefaultSpiritualData.devotionalItems;
  }

  Future<List<PujaGuideModel>> fetchPujaGuides() async {
    try {
      final rows = await _client
          .from('puja_guides')
          .select()
          .order('duration_minutes', ascending: true);
      if (rows.isNotEmpty) {
        final list = rows.map(PujaGuideModel.fromJson).toList();
        await _cache.saveJson('puja_guides', list.map((e) => e.toJson()).toList());
        return list;
      }
    } catch (_) {}

    final cached = await _cache.readJson('puja_guides');
    if (cached is List && cached.isNotEmpty) {
      return cached
          .whereType<Map<String, dynamic>>()
          .map(PujaGuideModel.fromJson)
          .toList();
    }
    return DefaultSpiritualData.pujaGuides;
  }

  Future<List<FestivalModel>> fetchFestivals() async {
    try {
      final rows = await _client
          .from('festivals')
          .select()
          .order('festival_date', ascending: true);
      if (rows.isNotEmpty) {
        final list = rows.map(FestivalModel.fromJson).toList();
        await _cache.saveJson('festivals', list.map((e) => e.toJson()).toList());
        return list;
      }
    } catch (_) {}

    final cached = await _cache.readJson('festivals');
    if (cached is List && cached.isNotEmpty) {
      return cached
          .whereType<Map<String, dynamic>>()
          .map(FestivalModel.fromJson)
          .toList();
    }
    return DefaultSpiritualData.festivals;
  }

  Future<List<BookmarkModel>> fetchBookmarks() async {
    final user = currentUser;
    if (user != null) {
      try {
        final rows = await _client
            .from('bookmarks')
            .select()
            .eq('user_id', user.id)
            .order('created_at', ascending: false);
        final list = rows.map(BookmarkModel.fromJson).toList();
        await _cache.saveLocalBookmarks(list.map((e) => e.toJson()).toList());
        return list;
      } catch (_) {}
    }

    final local = await _cache.getLocalBookmarks();
    return local.map(BookmarkModel.fromJson).toList();
  }

  Future<List<BookmarkModel>> toggleBookmark({
    required String itemType,
    required String itemId,
    required String title,
  }) async {
    final current = await fetchBookmarks();
    final existingIdx = current.indexWhere(
      (b) => b.itemType == itemType && b.itemId == itemId,
    );

    final user = currentUser;
    if (user != null) {
      try {
        if (existingIdx >= 0) {
          await _client
              .from('bookmarks')
              .delete()
              .eq('user_id', user.id)
              .eq('item_type', itemType)
              .eq('item_id', itemId);
        } else {
          await _client.from('bookmarks').insert({
            'user_id': user.id,
            'item_type': itemType,
            'item_id': itemId,
            'title_snapshot': title,
          });
        }
        return await fetchBookmarks();
      } catch (_) {}
    }

    final updated = [...current];
    if (existingIdx >= 0) {
      updated.removeAt(existingIdx);
    } else {
      updated.insert(
        0,
        BookmarkModel(
          id: 'local-$itemType-$itemId',
          itemType: itemType,
          itemId: itemId,
          titleSnapshot: title,
          createdAt: DateTime.now(),
        ),
      );
    }
    await _cache.saveLocalBookmarks(updated.map((e) => e.toJson()).toList());
    return updated;
  }

  Future<UserProfileModel?> fetchProfile() async {
    final user = currentUser;
    if (user == null) return null;
    try {
      final row = await _client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (row != null) return UserProfileModel.fromJson(row);
    } catch (_) {}
    return UserProfileModel(
      id: user.id,
      displayName: user.userMetadata?['display_name']?.toString() ?? 'Devotee',
      rashi: await _cache.getSelectedRashi(),
      preferredLanguage: await _cache.getLanguage(),
      notificationsEnabled: await _cache.getNotificationsEnabled(),
      role: 'user',
    );
  }

  Future<void> updateProfile({
    String? displayName,
    String? rashi,
    String? preferredLanguage,
    bool? notificationsEnabled,
  }) async {
    final user = currentUser;
    if (user == null) return;
    final updates = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (displayName != null) updates['display_name'] = displayName;
    if (rashi != null) updates['rashi'] = rashi;
    if (preferredLanguage != null) {
      updates['preferred_language'] = preferredLanguage;
    }
    if (notificationsEnabled != null) {
      updates['notifications_enabled'] = notificationsEnabled;
    }
    try {
      await _client.from('profiles').update(updates).eq('id', user.id);
    } catch (_) {}
  }

  Future<AuthResponse> signIn(String email, String password) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<bool> signInWithGoogle() {
    return _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb
          ? null
          : 'com.sanatandharma.sanatan_dharma://login-callback/',
    );
  }

  Future<AuthResponse> signUp(
    String email,
    String password,
    String displayName,
  ) {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: {'display_name': displayName},
    );
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<void> adminInsertContent(
    String table,
    Map<String, dynamic> payload,
  ) async {
    await _client.from(table).insert(payload);
  }

  Future<List<Map<String, dynamic>>> adminListUsers() async {
    final res = await _client.functions.invoke(
      'admin-users',
      body: {'action': 'list'},
    );
    final data = res.data as Map<String, dynamic>?;
    if (data?['error'] != null) throw Exception(data!['error']);
    final users = (data?['users'] as List<dynamic>?) ?? const [];
    return users.whereType<Map<String, dynamic>>().toList();
  }

  Future<void> adminCreateUser({
    required String email,
    required String password,
    required String displayName,
    required String rashi,
    required String role,
  }) async {
    final res = await _client.functions.invoke(
      'admin-users',
      body: {
        'action': 'create',
        'email': email,
        'password': password,
        'displayName': displayName,
        'rashi': rashi,
        'role': role,
      },
    );
    final data = res.data as Map<String, dynamic>?;
    if (data?['error'] != null) throw Exception(data!['error']);
  }

  Future<void> adminUpdateUser({
    required String id,
    required String displayName,
    required String rashi,
    required String preferredLanguage,
    required String role,
  }) async {
    final res = await _client.functions.invoke(
      'admin-users',
      body: {
        'action': 'update',
        'id': id,
        'displayName': displayName,
        'rashi': rashi,
        'preferredLanguage': preferredLanguage,
        'role': role,
      },
    );
    final data = res.data as Map<String, dynamic>?;
    if (data?['error'] != null) throw Exception(data!['error']);
  }

  Future<void> adminDeleteUser(String id) async {
    final res = await _client.functions.invoke(
      'admin-users',
      body: {'action': 'delete', 'id': id},
    );
    final data = res.data as Map<String, dynamic>?;
    if (data?['error'] != null) throw Exception(data!['error']);
  }
}
