import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const RASHIS = [
  { key: 'mesha', sign: 'aries', luckyNumber: '1', colorEn: 'Saffron', colorHi: 'केसरिया' },
  { key: 'vrishabha', sign: 'taurus', luckyNumber: '6', colorEn: 'White', colorHi: 'सफ़ेद' },
  { key: 'mithuna', sign: 'gemini', luckyNumber: '5', colorEn: 'Green', colorHi: 'हरा' },
  { key: 'karka', sign: 'cancer', luckyNumber: '2', colorEn: 'Silver', colorHi: 'चांदी' },
  { key: 'simha', sign: 'leo', luckyNumber: '1', colorEn: 'Gold', colorHi: 'सुनहरा' },
  { key: 'kanya', sign: 'virgo', luckyNumber: '5', colorEn: 'Emerald', colorHi: 'पन्ना' },
  { key: 'tula', sign: 'libra', luckyNumber: '6', colorEn: 'Sky Blue', colorHi: 'आसमानी' },
  { key: 'vrishchika', sign: 'scorpio', luckyNumber: '9', colorEn: 'Crimson', colorHi: 'लाल' },
  { key: 'dhanu', sign: 'sagittarius', luckyNumber: '3', colorEn: 'Yellow', colorHi: 'पीला' },
  { key: 'makara', sign: 'capricorn', luckyNumber: '8', colorEn: 'Royal Blue', colorHi: 'नीला' },
  { key: 'kumbha', sign: 'aquarius', luckyNumber: '8', colorEn: 'Teal', colorHi: 'फ़िरोज़ी' },
  { key: 'meena', sign: 'pisces', luckyNumber: '3', colorEn: 'Amber', colorHi: 'अंबर' },
];

const REMEDIES = [
  { en: 'Offer water to Surya in the morning.', hi: 'प्रातः सूर्य देव को अर्घ्य दें।' },
  { en: 'Chant Om Namah Shivaya 11 times.', hi: '11 बार ॐ नमः शिवाय का जप करें।' },
  { en: 'Light a ghee diya before sunrise.', hi: 'सूर्योदय से पूर्व घी का दीपक जलाएँ।' },
  { en: 'Read Hanuman Chalisa once today.', hi: 'आज एक बार हनुमान चालीसा का पाठ करें।' },
  { en: 'Offer yellow flowers to Lord Vishnu.', hi: 'भगवान विष्णु को पीले फूल अर्पित करें।' },
  { en: 'Feed green grass or fruit to a cow.', hi: 'गाय को हरा चारा या फल खिलाएँ।' },
  { en: 'Chant Gayatri Mantra 11 times.', hi: '11 बार गायत्री मंत्र का जप करें।' },
  { en: 'Donate food or sweets to the needy.', hi: 'जरूरतमंद को अन्न या मिठाई दान करें।' },
  { en: 'Apply a saffron or chandan tilak.', hi: 'केसर या चंदन का तिलक लगाएँ।' },
  { en: 'Offer tulsi leaves to Shri Krishna.', hi: 'श्री कृष्ण को तुलसी दल अर्पित करें।' },
  { en: 'Recite Mahamrityunjaya Mantra 9 times.', hi: '9 बार महामृत्युंजय मंत्र का जप करें।' },
  { en: 'Keep a small copper vessel of water nearby.', hi: 'तांबे के पात्र में जल रखें और ग्रहण करें।' },
];

async function translateToHindi(text: string): Promise<string> {
  try {
    const trimmed = text.length > 460
      ? text.slice(0, 460).replace(/[^.!?]*$/, '').trim() || text.slice(0, 460)
      : text;
    const url =
      `https://api.mymemory.translated.net/get?q=${encodeURIComponent(trimmed)}&langpair=en|hi`;
    const res = await fetch(url);
    if (!res.ok) return text;
    const data = await res.json();
    const translated = data?.responseData?.translatedText;
    if (
      typeof translated === 'string' &&
      translated.trim().length > 0 &&
      !translated.includes('QUERY LENGTH LIMIT')
    ) {
      return translated.trim();
    }
    return text;
  } catch (_) {
    return text;
  }
}

Deno.serve(async () => {
  const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  const supabase = createClient(supabaseUrl, serviceRoleKey);

  const today = new Date().toISOString().split('T')[0];
  const dayOfYear = Math.floor(
    (Date.now() - Date.UTC(new Date().getUTCFullYear(), 0, 0)) / 86400000,
  );

  const rows = await Promise.all(
    RASHIS.map(async (r, i) => {
      const remedy = REMEDIES[(dayOfYear + i) % REMEDIES.length];
      let summaryEn =
        `Today brings clarity and steady progress for ${r.sign}. Stay mindful and focus on your priorities.`;

      try {
        const res = await fetch(
          `https://freehoroscopeapi.com/api/v1/get-horoscope/daily?sign=${r.sign}&day=TODAY`,
        );
        if (res.ok) {
          const json = await res.json();
          const fetched = json?.data?.horoscope ?? json?.data?.horoscope_data;
          if (typeof fetched === 'string' && fetched.trim().length > 0) {
            summaryEn = fetched.trim();
          }
        }
      } catch (_) {}

      const summaryHi = await translateToHindi(summaryEn);

      return {
        rashi_key: r.key,
        period: 'daily',
        effective_date: today,
        prediction_en: summaryEn,
        prediction_hi: summaryHi,
        lucky_number: r.luckyNumber,
        lucky_color: r.colorEn,
        remedy_en: remedy.en,
        remedy_hi: remedy.hi,
      };
    }),
  );

  const { error } = await supabase
    .from('rashi_horoscopes')
    .upsert(rows, { onConflict: 'rashi_key,period,effective_date' });

  if (error) {
    return new Response(JSON.stringify({ ok: false, error: error.message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  return new Response(
    JSON.stringify({ ok: true, date: today, synced: rows.length }),
    { headers: { 'Content-Type': 'application/json' } },
  );
});
