import 'package:flutter_test/flutter_test.dart';
import 'package:sanatan_dharma/core/localization/app_localizations.dart';
import 'package:sanatan_dharma/data/default_spiritual_data.dart';

void main() {
  test('All 12 Rashis are defined with valid keys and horoscopes', () {
    expect(DefaultSpiritualData.allRashis.length, 12);
    for (final rashi in DefaultSpiritualData.allRashis) {
      for (final period in ['daily', 'weekly', 'monthly']) {
        final h = DefaultSpiritualData.horoscopeFor(rashi.key, period);
        expect(h.predictionEn.isNotEmpty, isTrue);
        expect(h.predictionHi.isNotEmpty, isTrue);
      }
    }
  });

  test('Localization switches cleanly between English and Hindi', () {
    const en = AppStrings('en');
    const hi = AppStrings('hi');
    expect(en.appName, 'Sanatan Dharma');
    expect(hi.appName, 'सनातन धर्म');
    expect(en.tabPanchang, 'Panchang');
    expect(hi.tabPanchang, 'पंचांग');
  });

  test('Default spiritual content has Panchang, Gita, Devotional, Puja, and Festivals', () {
    final panchang = DefaultSpiritualData.panchangForToday();
    expect(panchang.tithi.isNotEmpty, isTrue);
    expect(panchang.rahukaal.isNotEmpty, isTrue);
    expect(DefaultSpiritualData.shlokas.isNotEmpty, isTrue);
    expect(DefaultSpiritualData.devotionalItems.isNotEmpty, isTrue);
    expect(DefaultSpiritualData.pujaGuides.isNotEmpty, isTrue);
    expect(DefaultSpiritualData.festivals.isNotEmpty, isTrue);
  });
}
