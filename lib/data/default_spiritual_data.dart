import '../models/models.dart';

class DefaultSpiritualData {
  static const List<RashiInfo> allRashis = [
    RashiInfo(key: 'mesha', nameEn: 'Mesha', nameHi: 'मेष', westernName: 'Aries', symbol: '♈', element: 'Fire'),
    RashiInfo(key: 'vrishabha', nameEn: 'Vrishabha', nameHi: 'वृषभ', westernName: 'Taurus', symbol: '♉', element: 'Earth'),
    RashiInfo(key: 'mithuna', nameEn: 'Mithuna', nameHi: 'मिथुन', westernName: 'Gemini', symbol: '♊', element: 'Air'),
    RashiInfo(key: 'karka', nameEn: 'Karka', nameHi: 'कर्क', westernName: 'Cancer', symbol: '♋', element: 'Water'),
    RashiInfo(key: 'simha', nameEn: 'Simha', nameHi: 'सिंह', westernName: 'Leo', symbol: '♌', element: 'Fire'),
    RashiInfo(key: 'kanya', nameEn: 'Kanya', nameHi: 'कन्या', westernName: 'Virgo', symbol: '♍', element: 'Earth'),
    RashiInfo(key: 'tula', nameEn: 'Tula', nameHi: 'तुला', westernName: 'Libra', symbol: '♎', element: 'Air'),
    RashiInfo(key: 'vrishchika', nameEn: 'Vrishchika', nameHi: 'वृश्चिक', westernName: 'Scorpio', symbol: '♏', element: 'Water'),
    RashiInfo(key: 'dhanu', nameEn: 'Dhanu', nameHi: 'धनु', westernName: 'Sagittarius', symbol: '♐', element: 'Fire'),
    RashiInfo(key: 'makara', nameEn: 'Makara', nameHi: 'मकर', westernName: 'Capricorn', symbol: '♑', element: 'Earth'),
    RashiInfo(key: 'kumbha', nameEn: 'Kumbha', nameHi: 'कुंभ', westernName: 'Aquarius', symbol: '♒', element: 'Air'),
    RashiInfo(key: 'meena', nameEn: 'Meena', nameHi: 'मीन', westernName: 'Pisces', symbol: '♓', element: 'Water'),
  ];

  static PanchangModel panchangForToday() {
    final now = DateTime.now();
    const varas = [
      'Somavara (Monday)',
      'Mangalavara (Tuesday)',
      'Budhavara (Wednesday)',
      'Guruvara (Thursday)',
      'Shukravara (Friday)',
      'Shanivara (Saturday)',
      'Ravivara (Sunday)',
    ];
    const rahukaals = [
      '07:30 AM - 09:00 AM',
      '03:00 PM - 04:30 PM',
      '12:00 PM - 01:30 PM',
      '01:30 PM - 03:00 PM',
      '10:30 AM - 12:00 PM',
      '09:00 AM - 10:30 AM',
      '04:30 PM - 06:00 PM',
    ];
    final idx = (now.weekday - 1).clamp(0, 6);
    return PanchangModel(
      id: 'local-${now.toIso8601String().split('T').first}',
      date: now,
      tithi: 'Shukla Dwitiya',
      paksha: 'Shukla Paksha',
      nakshatra: 'Purva Ashadha',
      yoga: 'Vriddhi',
      karana: 'Balava',
      vara: varas[idx],
      sunrise: '06:48 AM',
      sunset: '05:42 PM',
      rahukaal: rahukaals[idx],
      abhijitMuhurat: '11:52 AM - 12:38 PM',
      samvat: 'Vikram Samvat 2083',
      notesEn: 'Auspicious window for meditation, Gita study, and selfless charity.',
      notesHi: 'ध्यान, गीता स्वाध्याय और सेवा के लिए अत्यंत शुभ दिन।',
    );
  }

  static RashiHoroscopeModel horoscopeFor(String rashiKey, String period) {
    final info = allRashis.firstWhere(
      (r) => r.key == rashiKey,
      orElse: () => allRashis.first,
    );

    final periodLabelEn = period == 'weekly'
        ? 'This week'
        : period == 'monthly'
            ? 'This month'
            : 'Today';
    final periodLabelHi = period == 'weekly'
        ? 'इस सप्ताह'
        : period == 'monthly'
            ? 'इस माह'
            : 'आज';

    return RashiHoroscopeModel(
      rashiKey: info.key,
      period: period,
      predictionEn:
          '$periodLabelEn brings steady clarity and inner balance for ${info.nameEn} (${info.westernName}). '
          'Focus on mindful communication, gratitude in family matters, and disciplined effort at work.',
      predictionHi:
          '${info.nameHi} राशि के जातकों के लिए $periodLabelHi मानसिक शांति और स्पष्टता लेकर आएगा। '
          'परिवार में सद्भाव बनाए रखें और अपने कर्तव्यों का निष्ठा से पालन करें।',
      luckyNumber: ((allRashis.indexOf(info) % 9) + 1).toString(),
      luckyColor: info.element == 'Fire'
          ? 'Saffron'
          : info.element == 'Water'
              ? 'Pearl White'
              : info.element == 'Earth'
                  ? 'Sandalwood Gold'
                  : 'Sky Cream',
      remedyEn: 'Chant Om Namah Shivaya 11 times and offer water to Surya.',
      remedyHi: 'प्रातः सूर्य को जल अर्पित करें और 11 बार ॐ नमः शिवाय का जप करें।',
    );
  }

  static final List<GitaShlokaModel> shlokas = [
    const GitaShlokaModel(
      id: '11111111-1111-1111-1111-111111111101',
      chapter: 2,
      verse: 47,
      sanskrit: 'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन ।\nमा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि ॥',
      transliteration:
          'karmaṇy-evādhikāras te mā phaleṣhu kadāchana\nmā karma-phala-hetur bhūr mā te saṅgo ’stvakarmaṇi',
      meaningEn:
          'You have a right to perform your prescribed duty, but you are not entitled to the fruits of action. Never consider yourself the cause of the results, nor be attached to inaction.',
      meaningHi:
          'तुम्हारा अधिकार केवल कर्म करने में है, फल में कभी नहीं। तुम कर्मफल के हेतु मत बनो और तुम्हारी अकर्मण्यता में भी आसक्ति न हो।',
      commentaryEn:
          'Nishkama Karma frees the mind from anxiety about outcomes and anchors you in excellence.',
      commentaryHi: 'निष्काम कर्म मन को चिंता से मुक्त कर श्रेष्ठता और शांति प्रदान करता है।',
    ),
    const GitaShlokaModel(
      id: '11111111-1111-1111-1111-111111111102',
      chapter: 4,
      verse: 7,
      sanskrit: 'यदा यदा हि धर्मस्य ग्लानिर्भवति भारत ।\nअभ्युत्थानमधर्मस्य तदात्मानं सृजाम्यहम् ॥',
      transliteration:
          'yadā yadā hi dharmasya glānir bhavati bhārata\nabhyutthānam adharmasya tadātmānaṁ sṛijāmyaham',
      meaningEn:
          'Whenever there is a decline of righteousness and a rise of unrighteousness, O Bharata, I manifest Myself.',
      meaningHi:
          'हे भारत! जब-जब धर्म की हानि और अधर्म की वृद्धि होती है, तब-तब मैं स्वयं प्रकट होता हूँ।',
      commentaryEn: 'Divine grace always restores harmony and protects dharma.',
      commentaryHi: 'ईश्वरीय कृपा सदैव धर्म की रक्षा और संतुलन स्थापित करती है।',
    ),
    const GitaShlokaModel(
      id: '11111111-1111-1111-1111-111111111103',
      chapter: 9,
      verse: 22,
      sanskrit: 'अनन्याश्चिन्तयन्तो मां ये जनाः पर्युपासते ।\nतेषां नित्याभियुक्तानां योगक्षेमं वहाम्यहम् ॥',
      transliteration:
          'ananyāśh chintayanto māṁ ye janāḥ paryupāsate\nteṣhāṁ nityābhiyuktānāṁ yoga-kṣhemaṁ vahāmyaham',
      meaningEn:
          'To those who worship Me alone with unwavering devotion, I personally carry what they lack and preserve what they have.',
      meaningHi:
          'जो अनन्य भाव से मेरा चिंतन करते हुए मेरी उपासना करते हैं, उन भक्तों का योगक्षेम मैं स्वयं वहन करता हूँ।',
      commentaryEn: 'Steadfast devotion invites divine protection in every step of life.',
      commentaryHi: 'अनन्य भक्ति जीवन के हर चरण में ईश्वर का संरक्षण प्रदान करती है।',
    ),
    const GitaShlokaModel(
      id: '11111111-1111-1111-1111-111111111104',
      chapter: 18,
      verse: 66,
      sanskrit: 'सर्वधर्मान्परित्यज्य मामेकं शरणं व्रज ।\nअहं त्वां सर्वपापेभ्यो मोक्षयिष्यामि मा शुचः ॥',
      transliteration:
          'sarva-dharmān parityajya mām ekaṁ śharaṇaṁ vraja\nahaṁ tvāṁ sarva-pāpebhyo mokṣhayiṣhyāmi mā śhuchaḥ',
      meaningEn:
          'Abandoning all anxieties of lesser duties, take refuge in Me alone. I shall liberate you from all sins; do not grieve.',
      meaningHi:
          'समस्त धर्मों का आश्रय छोड़कर केवल मेरी शरण में आ जाओ। मैं तुम्हें समस्त पापों से मुक्त कर दूँगा, शोक मत करो।',
      commentaryEn: 'Complete surrender brings fearless peace.',
      commentaryHi: 'पूर्ण समर्पण निर्भय शांति का द्वार है।',
    ),
  ];

  static final List<DevotionalItemModel> devotionalItems = [
    const DevotionalItemModel(
      id: '22222222-2222-2222-2222-222222222201',
      category: 'mantra',
      titleEn: 'Gayatri Mantra',
      titleHi: 'गायत्री मंत्र',
      deity: 'Surya / Savitr',
      lyricsSa: 'ॐ भूर्भुवः स्वः\nतत्सवितुर्वरेण्यं\nभर्गो देवस्य धीमहि\nधियो यो नः प्रचोदयात् ॥',
      lyricsHi: 'ॐ भूर्भुवः स्वः तत्सवितुर्वरेण्यं भर्गो देवस्य धीमहि धियो यो नः प्रचोदयात् ॥',
      meaningEn:
          'We meditate upon the radiant light of the divine Creator; may that supreme light illuminate our intellect.',
      durationSeconds: 108,
    ),
    const DevotionalItemModel(
      id: '22222222-2222-2222-2222-222222222202',
      category: 'mantra',
      titleEn: 'Maha Mrityunjaya Mantra',
      titleHi: 'महामृत्युंजय मंत्र',
      deity: 'Lord Shiva',
      lyricsSa: 'ॐ त्र्यम्बकं यजामहे\nसुगन्धिं पुष्टिवर्धनम् ।\nउर्वारुकमिव बन्धनान्\nमृत्योर्मुक्षीय माऽमृतात् ॥',
      lyricsHi: 'ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम् । उर्वारुकमिव बन्धनान्मृत्योर्मुक्षीय माऽमृतात् ॥',
      meaningEn:
          'We worship the three-eyed Lord Shiva who nourishes all beings; may He liberate us from bondage and bestow immortality.',
      durationSeconds: 180,
    ),
    const DevotionalItemModel(
      id: '22222222-2222-2222-2222-222222222203',
      category: 'aarti',
      titleEn: 'Om Jai Jagdish Hare',
      titleHi: 'ॐ जय जगदीश हरे',
      deity: 'Lord Vishnu',
      lyricsSa: 'ॐ जय जगदीश हरे, स्वामी जय जगदीश हरे ।\nभक्त जनों के संकट, क्षण में दूर करे ॥\nजो ध्यावे फल पावे, दुःख बिनसे मन का ।\nसुख सम्पत्ति घर आवे, कष्ट मिटे तन का ॥',
      lyricsHi: 'ॐ जय जगदीश हरे, स्वामी जय जगदीश हरे । भक्त जनों के संकट, क्षण में दूर करे ॥',
      meaningEn:
          'Glory to the Lord of the Universe, who removes the sorrows of devotees and fills their homes with peace and auspiciousness.',
      durationSeconds: 240,
    ),
    const DevotionalItemModel(
      id: '22222222-2222-2222-2222-222222222204',
      category: 'bhajan',
      titleEn: 'Achyutam Keshavam',
      titleHi: 'अच्युतं केशवं',
      deity: 'Lord Krishna',
      lyricsSa: 'अच्युतं केशवं कृष्ण दामोदरं,\nराम नारायणं जानकी वल्लभम् ॥\nकौन कहता है भगवान आते नहीं,\nतुम मीरा के जैसे बुलाते नहीं ॥',
      lyricsHi: 'अच्युतं केशवं कृष्ण दामोदरं, राम नारायणं जानकी वल्लभम् ॥',
      meaningEn:
          'I bow to the infallible Krishna, Damodara, Rama, Narayana, and beloved of Janaki.',
      durationSeconds: 210,
    ),
  ];

  static final List<PujaGuideModel> pujaGuides = [
    const PujaGuideModel(
      id: '33333333-3333-3333-3333-333333333301',
      titleEn: 'Morning Ganesha & Surya Puja',
      titleHi: 'प्रातः गणेश एवं सूर्य पूजा',
      deity: 'Lord Ganesha & Surya',
      durationMinutes: 15,
      descriptionEn: 'A serene daily morning worship for clarity, gratitude, and auspiciousness.',
      descriptionHi: 'स्पष्टता, कृतज्ञता और शुभता के लिए सरल दैनिक प्रातः पूजा।',
      samagri: [
        'Clean Water (Jal)',
        'Ghee Diya',
        'Incense (Agarbatti)',
        'Fresh Flowers & Durva',
        'Kumkum & Akshata',
        'Fruit / Jaggery Naivedya',
      ],
      steps: [
        PujaStepModel(
          step: 1,
          titleEn: 'Achamana & Purification',
          titleHi: 'आचमन एवं शुद्धि',
          instructionEn: 'Sit facing East, sip a drop of water three times while calming your breath.',
          instructionHi: 'पूर्व मुख बैठकर तीन बार आचमन करें और मन को शांत करें।',
        ),
        PujaStepModel(
          step: 2,
          titleEn: 'Light the Ghee Diya',
          titleHi: 'दीप प्रज्वलन',
          instructionEn: 'Light the diya and offer inner gratitude for the new day.',
          instructionHi: 'घी का दीपक जलाएँ और नए दिन के लिए कृतज्ञता व्यक्त करें।',
        ),
        PujaStepModel(
          step: 3,
          titleEn: 'Ganesha Vandana',
          titleHi: 'गणेश वंदना',
          instructionEn: 'Offer flowers and chant Vakratunda Mahakaya to remove obstacles.',
          instructionHi: 'पुष्प अर्पित कर वक्रतुण्ड महाकाय मंत्र का जप करें।',
        ),
        PujaStepModel(
          step: 4,
          titleEn: 'Surya Arghya & Aarti',
          titleHi: 'सूर्य अर्घ्य एवं आरती',
          instructionEn: 'Offer water to Surya, perform aarti, and sit in 2 minutes of silent dhyana.',
          instructionHi: 'सूर्य देव को जल अर्पित करें और आरती व ध्यान के साथ समापन करें।',
        ),
      ],
    ),
    const PujaGuideModel(
      id: '33333333-3333-3333-3333-333333333302',
      titleEn: 'Monday Shiva Abhishek',
      titleHi: 'सोमवार शिव अभिषेक',
      deity: 'Lord Shiva',
      durationMinutes: 20,
      descriptionEn: 'Guided Shiva worship with Jalabhishek, Bilva Patra, and Panchakshari mantra.',
      descriptionHi: 'जलाभिषेक, बिल्वपत्र और पंचाक्षरी मंत्र के साथ शिव पूजा।',
      samagri: [
        'Pure Water & Raw Milk',
        'Bilva Patra (Bel Leaves)',
        'White Flowers & Chandan',
        'Dhoop & Ghee Diya',
      ],
      steps: [
        PujaStepModel(
          step: 1,
          titleEn: 'Sankalpa',
          titleHi: 'संकल्प',
          instructionEn: 'Hold water in your right palm and set a pure intention for peace.',
          instructionHi: 'दाएँ हाथ में जल लेकर शांति और कल्याण का संकल्प लें।',
        ),
        PujaStepModel(
          step: 2,
          titleEn: 'Jalabhishek',
          titleHi: 'जलाभिषेक',
          instructionEn: 'Pour water gently over the Shivling while chanting Om Namah Shivaya.',
          instructionHi: 'ॐ नमः शिवाय का जप करते हुए शिवलिंग पर जल अर्पित करें।',
        ),
        PujaStepModel(
          step: 3,
          titleEn: 'Bilva Patra & Chandan',
          titleHi: 'बिल्वपत्र एवं चंदन',
          instructionEn: 'Apply white chandan and offer 3-leaved Bilva Patra.',
          instructionHi: 'चंदन लगाकर त्रिदल बिल्वपत्र अर्पित करें।',
        ),
        PujaStepModel(
          step: 4,
          titleEn: 'Karpoor Gauram Aarti',
          titleHi: 'कर्पूरगौरं आरती',
          instructionEn: 'Chant Karpoor Gauram Karunavataram and conclude with aarti.',
          instructionHi: 'कर्पूरगौरं करुणावतारं मंत्र का उच्चारण कर आरती करें।',
        ),
      ],
    ),
  ];

  static final List<FestivalModel> festivals = [
    FestivalModel(
      id: '44444444-4444-4444-4444-444444444401',
      nameEn: 'Makar Sankranti',
      nameHi: 'मकर संक्रांति',
      festivalDate: DateTime(2027, 1, 14),
      tithi: 'Pausha Shukla',
      significanceEn: 'Marks the Sun entering Makara (Capricorn) and the sacred Uttarayana period.',
      significanceHi: 'सूर्य के मकर राशि में प्रवेश और उत्तरायण के आरंभ का पावन पर्व।',
      ritualsEn: 'Holy bath, Surya Arghya, and sharing sesame-jaggery sweets.',
      ritualsHi: 'पवित्र स्नान, सूर्य अर्घ्य और तिल-गुड़ का दान।',
    ),
    FestivalModel(
      id: '44444444-4444-4444-4444-444444444402',
      nameEn: 'Vasant Panchami',
      nameHi: 'वसंत पंचमी',
      festivalDate: DateTime(2027, 2, 11),
      tithi: 'Magha Shukla Panchami',
      significanceEn: 'Celebrates Maa Saraswati, the goddess of wisdom, music, and learning.',
      significanceHi: 'विद्या, संगीत और ज्ञान की देवी माँ सरस्वती की आराधना का पर्व।',
      ritualsEn: 'Wearing yellow attire, Saraswati Vandana, and blessing books/instruments.',
      ritualsHi: 'पीले वस्त्र धारण कर सरस्वती वंदना और पुस्तक पूजन।',
    ),
    FestivalModel(
      id: '44444444-4444-4444-4444-444444444403',
      nameEn: 'Maha Shivaratri',
      nameHi: 'महाशिवरात्रि',
      festivalDate: DateTime(2027, 3, 6),
      tithi: 'Phalguna Krishna Chaturdashi',
      significanceEn: 'The great night of Lord Shiva celebrating inner awakening and stillness.',
      significanceHi: 'भगवान शिव की आराधना और आत्म-जागरण की महान रात्रि।',
      ritualsEn: 'Fasting, Bilva patra offering, Rudrabhishekam, and night-long chanting.',
      ritualsHi: 'उपवास, बिल्वपत्र अर्पण, रुद्राभिषेक और रात्रि जागरण।',
    ),
    FestivalModel(
      id: '44444444-4444-4444-4444-444444444404',
      nameEn: 'Rama Navami',
      nameHi: 'राम नवमी',
      festivalDate: DateTime(2027, 4, 15),
      tithi: 'Chaitra Shukla Navami',
      significanceEn: 'Celebrates the divine birth of Maryada Purushottam Shri Rama.',
      significanceHi: 'मर्यादा पुरुषोत्तम भगवान श्री राम के प्राकट्य का पावन उत्सव।',
      ritualsEn: 'Ramcharitmanas recitation, bhajans, and noon aarti.',
      ritualsHi: 'रामचरितमानस पाठ, भजन और मध्याह्न आरती।',
    ),
  ];
}
