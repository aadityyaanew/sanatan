class AppLanguage {
  final String code;
  final String nativeName;
  final String englishName;

  const AppLanguage({
    required this.code,
    required this.nativeName,
    required this.englishName,
  });
}

class AppStrings {
  final String lang;
  const AppStrings(this.lang);

  static const String defaultLang = 'hi';
  static const String fallbackLang = 'en';

  static const List<AppLanguage> supportedLanguages = [
    AppLanguage(code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi'),
    AppLanguage(code: 'en', nativeName: 'English', englishName: 'English'),
    // Add future languages here, e.g.:
    // AppLanguage(code: 'mr', nativeName: 'मराठी', englishName: 'Marathi'),
    // AppLanguage(code: 'gu', nativeName: 'ગુજરાતી', englishName: 'Gujarati'),
  ];

  bool get isHindi => lang == 'hi';

  /// Translates a key using the active language, falling back to English.
  String t(String key) {
    return _translations[lang]?[key] ??
        _translations[fallbackLang]?[key] ??
        key;
  }

  /// Picks localized text for dynamic database fields (e.g. en/hi columns)
  /// with optional extra language overrides.
  String pick(
    String en,
    String hi, {
    Map<String, String>? extra,
  }) {
    final override = extra?[lang];
    if (override != null && override.isNotEmpty) return override;
    if (lang == 'hi' && hi.isNotEmpty) return hi;
    return en.isNotEmpty ? en : hi;
  }

  String formatShortDate(DateTime date) {
    final names = _dateNames[lang] ?? _dateNames[fallbackLang]!;
    return '${names.shortWeekdays[date.weekday - 1]}, ${date.day} ${names.shortMonths[date.month - 1]}';
  }

  String formatFullDate(DateTime date) {
    final names = _dateNames[lang] ?? _dateNames[fallbackLang]!;
    return '${names.fullWeekdays[date.weekday - 1]}, ${date.day} ${names.fullMonths[date.month - 1]} ${date.year}';
  }

  String localizePanchangText(String text) {
    if (lang == 'en') return text;
    return text
        .replaceAll('Vikram Samvat', t('vikramSamvat'))
        .replaceAll('Shukla Paksha', t('shuklaPaksha'))
        .replaceAll('Krishna Paksha', t('krishnaPaksha'));
  }

  String get appName => t('appName');
  String get tabHome => t('tabHome');
  String get tabPanchang => t('tabPanchang');
  String get tabGita => t('tabGita');
  String get tabDevotion => t('tabDevotion');
  String get tabFestivals => t('tabFestivals');

  String get goodMorning => t('goodMorning');
  String get devotee => t('devotee');
  String get dailyPanchang => t('dailyPanchang');
  String get dailyRashiFal => t('dailyRashiFal');
  String get gitaVerseOfDay => t('gitaVerseOfDay');
  String get selectRashi => t('selectRashi');
  String get bookmarks => t('bookmarks');
  String get profileAndSettings => t('profileAndSettings');
  String get offlineMode => t('offlineMode');
  String get guidedPuja => t('guidedPuja');
  String get mantras => t('mantras');
  String get bhajans => t('bhajans');
  String get aartis => t('aartis');
  String get daily => t('daily');
  String get weekly => t('weekly');
  String get monthly => t('monthly');
  String get remindMe => t('remindMe');
  String get adminPanel => t('adminPanel');

  // Panchang & Horoscope labels
  String get tithi => t('tithi');
  String get nakshatra => t('nakshatra');
  String get yoga => t('yoga');
  String get karana => t('karana');
  String get vara => t('vara');
  String get sunrise => t('sunrise');
  String get sunset => t('sunset');
  String get abhijitMuhurat => t('abhijitMuhurat');
  String get rahukaal => t('rahukaal');
  String get luckyNumber => t('luckyNumber');
  String get luckyColor => t('luckyColor');
  String get bhagavadGita => t('bhagavadGita');

  static const Map<String, Map<String, String>> _translations = {
    'en': {
      'appName': 'Sanatan Dharma',
      'tabHome': 'Home',
      'tabPanchang': 'Panchang',
      'tabGita': 'Gita',
      'tabDevotion': 'Devotion',
      'tabFestivals': 'Festivals',
      'goodMorning': 'Namaste',
      'devotee': 'Devotee',
      'dailyPanchang': 'Daily Panchang',
      'dailyRashiFal': 'Daily Rashi Fal',
      'gitaVerseOfDay': 'Shloka of the Day',
      'selectRashi': 'Select Your Rashi',
      'bookmarks': 'Bookmarks',
      'profileAndSettings': 'Profile & Settings',
      'offlineMode': 'Offline Cache Active',
      'guidedPuja': 'Guided Puja',
      'mantras': 'Mantras',
      'bhajans': 'Bhajans',
      'aartis': 'Aartis',
      'daily': 'Daily',
      'weekly': 'Weekly',
      'monthly': 'Monthly',
      'remindMe': 'Remind Me',
      'adminPanel': 'Admin Content Manager',
      'tithi': 'Tithi',
      'nakshatra': 'Nakshatra',
      'yoga': 'Yoga',
      'karana': 'Karana',
      'vara': 'Vara',
      'sunrise': 'Sunrise',
      'sunset': 'Sunset',
      'abhijitMuhurat': 'Abhijit Muhurat',
      'rahukaal': 'Rahu',
      'luckyNumber': 'Lucky Number',
      'luckyColor': 'Lucky Color',
      'vikramSamvat': 'Vikram Samvat',
      'shuklaPaksha': 'Shukla Paksha',
      'krishnaPaksha': 'Krishna Paksha',
      'bhagavadGita': 'Bhagavad Gita',
    },
    'hi': {
      'appName': 'सनातन धर्म',
      'tabHome': 'मुख्य',
      'tabPanchang': 'पंचांग',
      'tabGita': 'गीता',
      'tabDevotion': 'भक्ति',
      'tabFestivals': 'पर्व',
      'goodMorning': 'नमस्ते',
      'devotee': 'भक्त',
      'dailyPanchang': 'दैनिक पंचांग',
      'dailyRashiFal': 'दैनिक राशिफल',
      'gitaVerseOfDay': 'आज का श्लोक',
      'selectRashi': 'अपनी राशि चुनें',
      'bookmarks': 'सहेजे गए',
      'profileAndSettings': 'प्रोफ़ाइल और सेटिंग्स',
      'offlineMode': 'ऑफ़लाइन कैश सक्रिय',
      'guidedPuja': 'पूजा विधि',
      'mantras': 'मंत्र',
      'bhajans': 'भजन',
      'aartis': 'आरती',
      'daily': 'दैनिक',
      'weekly': 'साप्ताहिक',
      'monthly': 'मासिक',
      'remindMe': 'रिमाइंडर सेट करें',
      'adminPanel': 'प्रबंधक सामग्री पैनल',
      'tithi': 'तिथि',
      'nakshatra': 'नक्षत्र',
      'yoga': 'योग',
      'karana': 'करण',
      'vara': 'वार',
      'sunrise': 'सूर्योदय',
      'sunset': 'सूर्यास्त',
      'abhijitMuhurat': 'अभिजीत मुहूर्त',
      'rahukaal': 'राहुकाल',
      'luckyNumber': 'शुभ अंक',
      'luckyColor': 'शुभ रंग',
      'vikramSamvat': 'विक्रम संवत',
      'shuklaPaksha': 'शुक्ल पक्ष',
      'krishnaPaksha': 'कृष्ण पक्ष',
      'bhagavadGita': 'भगवद्गीता',
    },
  };

  static const Map<String, _LocaleDateNames> _dateNames = {
    'en': _LocaleDateNames(
      shortWeekdays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      fullWeekdays: [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ],
      shortMonths: [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ],
      fullMonths: [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ],
    ),
    'hi': _LocaleDateNames(
      shortWeekdays: ['सोम', 'मंगल', 'बुध', 'गुरु', 'शुक्र', 'शनि', 'रवि'],
      fullWeekdays: [
        'सोमवार',
        'मंगलवार',
        'बुधवार',
        'गुरुवार',
        'शुक्रवार',
        'शनिवार',
        'रविवार',
      ],
      shortMonths: [
        'जनवरी',
        'फ़रवरी',
        'मार्च',
        'अप्रैल',
        'मई',
        'जून',
        'जुलाई',
        'अगस्त',
        'सितंबर',
        'अक्टूबर',
        'नवंबर',
        'दिसंबर',
      ],
      fullMonths: [
        'जनवरी',
        'फ़रवरी',
        'मार्च',
        'अप्रैल',
        'मई',
        'जून',
        'जुलाई',
        'अगस्त',
        'सितंबर',
        'अक्टूबर',
        'नवंबर',
        'दिसंबर',
      ],
    ),
  };
}

class _LocaleDateNames {
  final List<String> shortWeekdays;
  final List<String> fullWeekdays;
  final List<String> shortMonths;
  final List<String> fullMonths;

  const _LocaleDateNames({
    required this.shortWeekdays,
    required this.fullWeekdays,
    required this.shortMonths,
    required this.fullMonths,
  });
}
