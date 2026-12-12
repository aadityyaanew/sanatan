-- Seed data for Sanatan Dharma App

-- 1. Panchang (current date + next days)
insert into public.panchang_daily (
  date, tithi, paksha, nakshatra, yoga, karana, vara, sunrise, sunset, rahukaal, abhijit_muhurat, samvat, notes_en, notes_hi
) values
(
  current_date,
  'Shukla Dwitiya',
  'Shukla Paksha',
  'Purva Ashadha',
  'Vriddhi',
  'Balava',
  'Guruvara (Thursday)',
  '06:58 AM',
  '05:31 PM',
  '01:33 PM - 02:53 PM',
  '11:53 AM - 12:35 PM',
  'Vikram Samvat 2083',
  'Auspicious day for spiritual study, charity, and guru vandana.',
  'आध्यात्मिक अध्ययन, दान और गुरु वंदना के लिए शुभ दिन।'
)
on conflict (date) do nothing;

-- 2. Gita Shlokas
insert into public.gita_shlokas (
  chapter, verse, sanskrit, transliteration, meaning_en, meaning_hi, commentary_en, commentary_hi
) values
(
  2, 47,
  'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन ।
मा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि ॥',
  'karmaṇy-evādhikāras te mā phaleṣhu kadāchana
mā karma-phala-hetur bhūr mā te saṅgo ''stvakarmaṇi',
  'You have a right to perform your prescribed duties, but you are not entitled to the fruits of your actions. Never consider yourself the cause of the results, nor be attached to inaction.',
  'तुम्हारा अधिकार केवल कर्म करने में है, फल में कभी नहीं। तुम कर्मफल के हेतु मत बनो और तुम्हारी अकर्मण्यता में भी आसक्ति न हो।',
  'Nishkama Karma (selfless action) frees the mind from anxiety and brings inner steadiness.',
  'निष्काम कर्म मन को चिंता से मुक्त कर आंतरिक स्थिरता प्रदान करता है।'
),
(
  4, 7,
  'यदा यदा हि धर्मस्य ग्लानिर्भवति भारत ।
अभ्युत्थानमधर्मस्य तदात्मानं सृजाम्यहम् ॥',
  'yadā yadā hi dharmasya glānir bhavati bhārata
abhyutthānam adharmasya tadātmānaṁ sṛijāmyaham',
  'Whenever there is a decline of righteousness and a rise of unrighteousness, O Bharata, I manifest Myself.',
  'हे भारत! जब-जब धर्म की हानि और अधर्म की वृद्धि होती है, तब-तब मैं स्वयं प्रकट होता हूँ।',
  'Divine grace restores cosmic balance whenever dharma is threatened.',
  'जब भी धर्म संकट में होता है, ईश्वरीय कृपा संतुलन पुनः स्थापित करती है।'
),
(
  9, 22,
  'अनन्याश्चिन्तयन्तो मां ये जनाः पर्युपासते ।
तेषां नित्याभियुक्तानां योगक्षेमं वहाम्यहम् ॥',
  'ananyāśh chintayanto māṁ ye janāḥ paryupāsate
teṣhāṁ nityābhiyuktānāṁ yoga-kṣhemaṁ vahāmyaham',
  'To those who worship Me alone, thinking of no other, and who are ever devoted, I personally carry what they lack and preserve what they have.',
  'जो अनन्य भाव से मेरा चिंतन करते हुए मेरी उपासना करते हैं, उन नित्य युक्त भक्तों का योगक्षेम मैं स्वयं वहन करता हूँ।',
  'Unwavering devotion invites divine protection and sustenance.',
  'अनन्य भक्ति से ईश्वर स्वयं भक्त की रक्षा और पालन करते हैं।'
)
on conflict (chapter, verse) do nothing;

-- 3. Devotional Items (Mantras, Bhajans, Aartis)
insert into public.devotional_items (
  category, title_en, title_hi, deity, lyrics_sa, lyrics_hi, meaning_en, duration_seconds, is_featured
) values
(
  'mantra',
  'Gayatri Mantra',
  'गायत्री मंत्र',
  'Surya / Savitr',
  'ॐ भूर्भुवः स्वः तत्सवितुर्वरेण्यं भर्गो देवस्य धीमहि धियो यो नः प्रचोदयात् ॥',
  'ॐ भूर्भुवः स्वः तत्सवितुर्वरेण्यं भर्गो देवस्य धीमहि धियो यो नः प्रचोदयात् ॥',
  'We meditate upon the radiant light of the divine Creator; may that supreme light illuminate our intellect.',
  108,
  true
),
(
  'mantra',
  'Maha Mrityunjaya Mantra',
  'महामृत्युंजय मंत्र',
  'Lord Shiva',
  'ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम् । उर्वारुकमिव बन्धनान्मृत्योर्मुक्षीय माऽमृतात् ॥',
  'ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम् । उर्वारुकमिव बन्धनान्मृत्योर्मुक्षीय माऽमृतात् ॥',
  'We worship the three-eyed Lord Shiva who nourishes all beings; may He liberate us from death for immortality.',
  180,
  true
),
(
  'aarti',
  'Om Jai Jagdish Hare',
  'ॐ जय जगदीश हरे',
  'Lord Vishnu',
  'ॐ जय जगदीश हरे, स्वामी जय जगदीश हरे । भक्त जनों के संकट, क्षण में दूर करे ॥',
  'ॐ जय जगदीश हरे, स्वामी जय जगदीश हरे । भक्त जनों के संकट, क्षण में दूर करे ॥',
  'Glory to the Lord of the Universe, who removes the sorrows of devotees in an instant.',
  240,
  true
),
(
  'bhajan',
  'Achyutam Keshavam',
  'अच्युतं केशवं',
  'Lord Krishna',
  'अच्युतं केशवं कृष्ण दामोदरं, राम नारायणं जानकी वल्लभम् ॥',
  'अच्युतं केशवं कृष्ण दामोदरं, राम नारायणं जानकी वल्लभम् ॥',
  'I bow to the infallible Krishna, Damodara, Rama, Narayana, and beloved of Janaki.',
  210,
  false
);

-- 4. Puja Guides
insert into public.puja_guides (
  title_en, title_hi, deity, duration_minutes, description_en, description_hi, samagri, steps
) values
(
  'Morning Ganesha & Surya Puja',
  'प्रातः गणेश एवं सूर्य पूजा',
  'Lord Ganesha & Surya',
  15,
  'A simple, serene daily morning worship to invite clarity, gratitude, and auspiciousness.',
  'स्पष्टता, कृतज्ञता और शुभता के लिए सरल दैनिक प्रातः पूजा।',
  '["Clean water (Jal)", "Ghee Diya", "Incense (Agarbatti)", "Fresh flowers & Durva grass", "Kumkum & Akshata", "Naivedya (fruit or jaggery)"]'::jsonb,
  '[
    {"step": 1, "title_en": "Achamana & Purification", "title_hi": "आचमन एवं शुद्धि", "instruction_en": "Sit facing East, sip a drop of water three times while chanting Om Keshavaya, Om Narayanaya, Om Madhavaya.", "instruction_hi": "पूर्व मुख बैठकर तीन बार आचमन करें और मन को शांत करें।"},
    {"step": 2, "title_en": "Light the Diya", "title_hi": "दीप प्रज्वलन", "instruction_en": "Light the ghee lamp and offer inner gratitude for the new day.", "instruction_hi": "घी का दीपक जलाएँ और नए दिन के लिए कृतज्ञता व्यक्त करें।"},
    {"step": 3, "title_en": "Ganesha Vandana", "title_hi": "गणेश वंदना", "instruction_en": "Offer flowers and chant Vakratunda Mahakaya to remove obstacles.", "instruction_hi": "पुष्प अर्पित कर वक्रतुण्ड महाकाय मंत्र का जप करें।"},
    {"step": 4, "title_en": "Surya Arghya & Aarti", "title_hi": "सूर्य अर्घ्य एवं आरती", "instruction_en": "Offer water to the rising sun and conclude with aarti and silent meditation.", "instruction_hi": "सूर्य देव को जल अर्पित करें और आरती व ध्यान के साथ समापन करें।"}
  ]'::jsonb
);

-- 5. Hindu Festivals
insert into public.festivals (
  name_en, name_hi, festival_date, tithi, significance_en, significance_hi, rituals_en, rituals_hi
) values
(
  'Makar Sankranti',
  'मकर संक्रांति',
  '2027-01-14',
  'Pausha Shukla',
  'Marks the sun''s transition into Makara (Capricorn) and the start of Uttarayana.',
  'सूर्य के मकर राशि में प्रवेश और उत्तरायण के आरंभ का पावन पर्व।',
  'Holy bath, Surya Arghya, and charity of sesame and jaggery.',
  'पवित्र स्नान, सूर्य अर्घ्य और तिल-गुड़ का दान।'
),
(
  'Maha Shivaratri',
  'महाशिवरात्रि',
  '2027-03-06',
  'Phalguna Krishna Chaturdashi',
  'The great night of Lord Shiva celebrating inner awakening and stillness.',
  'भगवान शिव की आराधना और आत्म-जागरण की महान रात्रि।',
  'Fasting, Bilva patra offering, Rudrabhishekam, and night-long chanting of Om Namah Shivaya.',
  'उपवास, बिल्वपत्र अर्पण, रुद्राभिषेक और रात्रि जागरण।'
);
