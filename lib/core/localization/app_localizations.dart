class AppStrings {
  final String lang;
  const AppStrings(this.lang);

  bool get isHindi => lang == 'hi';

  String pick(String en, String hi) => isHindi && hi.isNotEmpty ? hi : en;

  String get appName => pick('Sanatan Dharma', 'सनातन धर्म');
  String get tabHome => pick('Home', 'मुख्य');
  String get tabPanchang => pick('Panchang', 'पंचांग');
  String get tabGita => pick('Gita', 'गीता');
  String get tabDevotion => pick('Devotion', 'भक्ति');
  String get tabFestivals => pick('Festivals', 'पर्व');

  String get goodMorning => pick('Namaste', 'नमस्ते');
  String get dailyPanchang => pick('Daily Panchang', 'दैनिक पंचांग');
  String get dailyRashiFal => pick('Daily Rashi Fal', 'दैनिक राशिफल');
  String get gitaVerseOfDay => pick('Shloka of the Day', 'आज का श्लोक');
  String get selectRashi => pick('Select Your Rashi', 'अपनी राशि चुनें');
  String get bookmarks => pick('Bookmarks', 'सहेजे गए');
  String get profileAndSettings => pick('Profile & Settings', 'प्रोफ़ाइल और सेटिंग्स');
  String get offlineMode => pick('Offline Cache Active', 'ऑफ़लाइन कैश सक्रिय');
  String get guidedPuja => pick('Guided Puja', 'पूजा विधि');
  String get mantras => pick('Mantras', 'मंत्र');
  String get bhajans => pick('Bhajans', 'भजन');
  String get aartis => pick('Aartis', 'आरती');
  String get daily => pick('Daily', 'दैनिक');
  String get weekly => pick('Weekly', 'साप्ताहिक');
  String get monthly => pick('Monthly', 'मासिक');
  String get remindMe => pick('Remind Me', 'रिमाइंडर सेट करें');
  String get adminPanel => pick('Admin Content Manager', 'प्रबंधक सामग्री पैनल');
}
