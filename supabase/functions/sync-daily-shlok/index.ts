import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

// Key Bhagavad Gita verses (chapter, verse) rotated daily
const FEATURED_VERSES = [
  [2, 47], [2, 20], [2, 22], [2, 70], [3, 21],
  [4, 7], [4, 8], [4, 38], [5, 10], [6, 5],
  [6, 6], [6, 35], [7, 7], [9, 22], [9, 27],
  [10, 20], [11, 32], [12, 13], [14, 22], [15, 7],
  [17, 3], [18, 66],
];

Deno.serve(async () => {
  const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  const supabase = createClient(supabaseUrl, serviceRoleKey);

  const dayOfYear = Math.floor(
    (Date.now() - Date.UTC(new Date().getUTCFullYear(), 0, 0)) / 86400000,
  );
  const [chapter, verse] = FEATURED_VERSES[dayOfYear % FEATURED_VERSES.length];

  const res = await fetch(
    `https://vedicscriptures.github.io/slok/${chapter}/${verse}`,
  );
  if (!res.ok) {
    return new Response(
      JSON.stringify({ ok: false, error: `Gita API HTTP ${res.status}` }),
      { status: 502, headers: { 'Content-Type': 'application/json' } },
    );
  }

  const data = await res.json();
  const sanskrit = (data?.slok ?? '').toString().trim();
  const transliteration = (data?.transliteration ?? '').toString().trim();
  const meaningEn = (
    data?.tej?.et ??
    data?.siva?.et ??
    data?.purohit?.et ??
    ''
  ).toString().trim();
  const meaningHi = (
    data?.tej?.ht ??
    data?.chinmay?.hc ??
    meaningEn
  ).toString().trim();

  const { error } = await supabase.from('gita_shlokas').upsert(
    {
      chapter,
      verse,
      sanskrit,
      transliteration,
      meaning_en: meaningEn,
      meaning_hi: meaningHi,
    },
    { onConflict: 'chapter,verse' },
  );

  if (error) {
    return new Response(JSON.stringify({ ok: false, error: error.message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  return new Response(
    JSON.stringify({ ok: true, chapter, verse }),
    { headers: { 'Content-Type': 'application/json' } },
  );
});
