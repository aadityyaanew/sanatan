class PanchangModel {
  final String id;
  final DateTime date;
  final String tithi;
  final String paksha;
  final String nakshatra;
  final String yoga;
  final String karana;
  final String vara;
  final String sunrise;
  final String sunset;
  final String rahukaal;
  final String abhijitMuhurat;
  final String samvat;
  final String notesEn;
  final String notesHi;

  const PanchangModel({
    required this.id,
    required this.date,
    required this.tithi,
    required this.paksha,
    required this.nakshatra,
    required this.yoga,
    required this.karana,
    required this.vara,
    required this.sunrise,
    required this.sunset,
    required this.rahukaal,
    required this.abhijitMuhurat,
    required this.samvat,
    required this.notesEn,
    required this.notesHi,
  });

  factory PanchangModel.fromJson(Map<String, dynamic> json) {
    return PanchangModel(
      id: json['id']?.toString() ?? '',
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      tithi: json['tithi']?.toString() ?? '',
      paksha: json['paksha']?.toString() ?? '',
      nakshatra: json['nakshatra']?.toString() ?? '',
      yoga: json['yoga']?.toString() ?? '',
      karana: json['karana']?.toString() ?? '',
      vara: json['vara']?.toString() ?? '',
      sunrise: json['sunrise']?.toString() ?? '',
      sunset: json['sunset']?.toString() ?? '',
      rahukaal: json['rahukaal']?.toString() ?? '',
      abhijitMuhurat: json['abhijit_muhurat']?.toString() ?? '11:53 AM - 12:35 PM',
      samvat: json['samvat']?.toString() ?? 'Vikram Samvat 2083',
      notesEn: json['notes_en']?.toString() ?? '',
      notesHi: json['notes_hi']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String().split('T').first,
        'tithi': tithi,
        'paksha': paksha,
        'nakshatra': nakshatra,
        'yoga': yoga,
        'karana': karana,
        'vara': vara,
        'sunrise': sunrise,
        'sunset': sunset,
        'rahukaal': rahukaal,
        'abhijit_muhurat': abhijitMuhurat,
        'samvat': samvat,
        'notes_en': notesEn,
        'notes_hi': notesHi,
      };
}

class RashiInfo {
  final String key;
  final String nameEn;
  final String nameHi;
  final String westernName;
  final String symbol;
  final String element;

  const RashiInfo({
    required this.key,
    required this.nameEn,
    required this.nameHi,
    required this.westernName,
    required this.symbol,
    required this.element,
  });
}

class RashiHoroscopeModel {
  final String rashiKey;
  final String period;
  final String predictionEn;
  final String predictionHi;
  final String luckyNumber;
  final String luckyColor;
  final String remedyEn;
  final String remedyHi;

  const RashiHoroscopeModel({
    required this.rashiKey,
    required this.period,
    required this.predictionEn,
    required this.predictionHi,
    required this.luckyNumber,
    required this.luckyColor,
    required this.remedyEn,
    required this.remedyHi,
  });

  factory RashiHoroscopeModel.fromJson(Map<String, dynamic> json) {
    return RashiHoroscopeModel(
      rashiKey: json['rashi_key']?.toString() ?? 'mesha',
      period: json['period']?.toString() ?? 'daily',
      predictionEn: json['prediction_en']?.toString() ?? '',
      predictionHi: json['prediction_hi']?.toString() ?? '',
      luckyNumber: json['lucky_number']?.toString() ?? '9',
      luckyColor: json['lucky_color']?.toString() ?? 'Saffron',
      remedyEn: json['remedy_en']?.toString() ?? '',
      remedyHi: json['remedy_hi']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'rashi_key': rashiKey,
        'period': period,
        'prediction_en': predictionEn,
        'prediction_hi': predictionHi,
        'lucky_number': luckyNumber,
        'lucky_color': luckyColor,
        'remedy_en': remedyEn,
        'remedy_hi': remedyHi,
      };
}

class GitaShlokaModel {
  final String id;
  final int chapter;
  final int verse;
  final String sanskrit;
  final String transliteration;
  final String meaningEn;
  final String meaningHi;
  final String commentaryEn;
  final String commentaryHi;

  const GitaShlokaModel({
    required this.id,
    required this.chapter,
    required this.verse,
    required this.sanskrit,
    required this.transliteration,
    required this.meaningEn,
    required this.meaningHi,
    required this.commentaryEn,
    required this.commentaryHi,
  });

  factory GitaShlokaModel.fromJson(Map<String, dynamic> json) {
    return GitaShlokaModel(
      id: json['id']?.toString() ?? '',
      chapter: (json['chapter'] as num?)?.toInt() ?? 1,
      verse: (json['verse'] as num?)?.toInt() ?? 1,
      sanskrit: json['sanskrit']?.toString() ?? '',
      transliteration: json['transliteration']?.toString() ?? '',
      meaningEn: json['meaning_en']?.toString() ?? '',
      meaningHi: json['meaning_hi']?.toString() ?? '',
      commentaryEn: json['commentary_en']?.toString() ?? '',
      commentaryHi: json['commentary_hi']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'chapter': chapter,
        'verse': verse,
        'sanskrit': sanskrit,
        'transliteration': transliteration,
        'meaning_en': meaningEn,
        'meaning_hi': meaningHi,
        'commentary_en': commentaryEn,
        'commentary_hi': commentaryHi,
      };
}

class DevotionalItemModel {
  final String id;
  final String category; // mantra | bhajan | aarti
  final String titleEn;
  final String titleHi;
  final String deity;
  final String lyricsSa;
  final String lyricsHi;
  final String meaningEn;
  final String? audioUrl;
  final int durationSeconds;

  const DevotionalItemModel({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleHi,
    required this.deity,
    required this.lyricsSa,
    required this.lyricsHi,
    required this.meaningEn,
    this.audioUrl,
    required this.durationSeconds,
  });

  factory DevotionalItemModel.fromJson(Map<String, dynamic> json) {
    return DevotionalItemModel(
      id: json['id']?.toString() ?? '',
      category: json['category']?.toString() ?? 'mantra',
      titleEn: json['title_en']?.toString() ?? '',
      titleHi: json['title_hi']?.toString() ?? '',
      deity: json['deity']?.toString() ?? '',
      lyricsSa: json['lyrics_sa']?.toString() ?? '',
      lyricsHi: json['lyrics_hi']?.toString() ?? '',
      meaningEn: json['meaning_en']?.toString() ?? '',
      audioUrl: json['audio_url']?.toString(),
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 180,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'title_en': titleEn,
        'title_hi': titleHi,
        'deity': deity,
        'lyrics_sa': lyricsSa,
        'lyrics_hi': lyricsHi,
        'meaning_en': meaningEn,
        'audio_url': audioUrl,
        'duration_seconds': durationSeconds,
      };
}

class PujaStepModel {
  final int step;
  final String titleEn;
  final String titleHi;
  final String instructionEn;
  final String instructionHi;

  const PujaStepModel({
    required this.step,
    required this.titleEn,
    required this.titleHi,
    required this.instructionEn,
    required this.instructionHi,
  });

  factory PujaStepModel.fromJson(Map<String, dynamic> json) {
    return PujaStepModel(
      step: (json['step'] as num?)?.toInt() ?? 1,
      titleEn: json['title_en']?.toString() ?? '',
      titleHi: json['title_hi']?.toString() ?? '',
      instructionEn: json['instruction_en']?.toString() ?? '',
      instructionHi: json['instruction_hi']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'step': step,
        'title_en': titleEn,
        'title_hi': titleHi,
        'instruction_en': instructionEn,
        'instruction_hi': instructionHi,
      };
}

class PujaGuideModel {
  final String id;
  final String titleEn;
  final String titleHi;
  final String deity;
  final int durationMinutes;
  final String descriptionEn;
  final String descriptionHi;
  final List<String> samagri;
  final List<PujaStepModel> steps;

  const PujaGuideModel({
    required this.id,
    required this.titleEn,
    required this.titleHi,
    required this.deity,
    required this.durationMinutes,
    required this.descriptionEn,
    required this.descriptionHi,
    required this.samagri,
    required this.steps,
  });

  factory PujaGuideModel.fromJson(Map<String, dynamic> json) {
    final rawSamagri = (json['samagri'] as List<dynamic>?) ?? const [];
    final rawSteps = (json['steps'] as List<dynamic>?) ?? const [];
    return PujaGuideModel(
      id: json['id']?.toString() ?? '',
      titleEn: json['title_en']?.toString() ?? '',
      titleHi: json['title_hi']?.toString() ?? '',
      deity: json['deity']?.toString() ?? '',
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 15,
      descriptionEn: json['description_en']?.toString() ?? '',
      descriptionHi: json['description_hi']?.toString() ?? '',
      samagri: rawSamagri.map((e) => e.toString()).toList(),
      steps: rawSteps
          .whereType<Map<String, dynamic>>()
          .map(PujaStepModel.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title_en': titleEn,
        'title_hi': titleHi,
        'deity': deity,
        'duration_minutes': durationMinutes,
        'description_en': descriptionEn,
        'description_hi': descriptionHi,
        'samagri': samagri,
        'steps': steps.map((e) => e.toJson()).toList(),
      };
}

class FestivalModel {
  final String id;
  final String nameEn;
  final String nameHi;
  final DateTime festivalDate;
  final String tithi;
  final String significanceEn;
  final String significanceHi;
  final String ritualsEn;
  final String ritualsHi;

  const FestivalModel({
    required this.id,
    required this.nameEn,
    required this.nameHi,
    required this.festivalDate,
    required this.tithi,
    required this.significanceEn,
    required this.significanceHi,
    required this.ritualsEn,
    required this.ritualsHi,
  });

  factory FestivalModel.fromJson(Map<String, dynamic> json) {
    return FestivalModel(
      id: json['id']?.toString() ?? '',
      nameEn: json['name_en']?.toString() ?? '',
      nameHi: json['name_hi']?.toString() ?? '',
      festivalDate: DateTime.tryParse(json['festival_date']?.toString() ?? '') ??
          DateTime.now(),
      tithi: json['tithi']?.toString() ?? '',
      significanceEn: json['significance_en']?.toString() ?? '',
      significanceHi: json['significance_hi']?.toString() ?? '',
      ritualsEn: json['rituals_en']?.toString() ?? '',
      ritualsHi: json['rituals_hi']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name_en': nameEn,
        'name_hi': nameHi,
        'festival_date': festivalDate.toIso8601String().split('T').first,
        'tithi': tithi,
        'significance_en': significanceEn,
        'significance_hi': significanceHi,
        'rituals_en': ritualsEn,
        'rituals_hi': ritualsHi,
      };
}

class BookmarkModel {
  final String id;
  final String itemType;
  final String itemId;
  final String titleSnapshot;
  final DateTime createdAt;

  const BookmarkModel({
    required this.id,
    required this.itemType,
    required this.itemId,
    required this.titleSnapshot,
    required this.createdAt,
  });

  factory BookmarkModel.fromJson(Map<String, dynamic> json) {
    return BookmarkModel(
      id: json['id']?.toString() ?? '',
      itemType: json['item_type']?.toString() ?? 'shloka',
      itemId: json['item_id']?.toString() ?? '',
      titleSnapshot: json['title_snapshot']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'item_type': itemType,
        'item_id': itemId,
        'title_snapshot': titleSnapshot,
        'created_at': createdAt.toIso8601String(),
      };
}

class UserProfileModel {
  final String id;
  final String displayName;
  final String rashi;
  final String preferredLanguage;
  final bool notificationsEnabled;
  final String role;

  const UserProfileModel({
    required this.id,
    required this.displayName,
    required this.rashi,
    required this.preferredLanguage,
    required this.notificationsEnabled,
    required this.role,
  });

  bool get isAdmin => role == 'admin';

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? 'Devotee',
      rashi: json['rashi']?.toString() ?? 'mesha',
      preferredLanguage: json['preferred_language']?.toString() ?? 'en',
      notificationsEnabled: (json['notifications_enabled'] as bool?) ?? true,
      role: json['role']?.toString() ?? 'user',
    );
  }
}
