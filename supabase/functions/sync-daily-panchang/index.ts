import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const VARA_NAMES = [
  'Ravivara (Sunday)',
  'Somavara (Monday)',
  'Mangalavara (Tuesday)',
  'Budhavara (Wednesday)',
  'Guruvara (Thursday)',
  'Shukravara (Friday)',
  'Shanivara (Saturday)',
];

// Standard 1/8th-day Rahukaal slot index (0-based from sunrise) for Sun..Sat
const RAHUKAAL_SLOT = [7, 1, 6, 4, 5, 3, 2];

function formatIstTime(date: Date): string {
  return date.toLocaleTimeString('en-IN', {
    timeZone: 'Asia/Kolkata',
    hour: '2-digit',
    minute: '2-digit',
    hour12: true,
  }).toUpperCase();
}

Deno.serve(async () => {
  const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  const supabase = createClient(supabaseUrl, serviceRoleKey);

  // Current date in IST (UTC + 5:30)
  const nowUtc = new Date();
  const istMs = nowUtc.getTime() + 5.5 * 60 * 60 * 1000;
  const istDate = new Date(istMs);
  const dateKey = istDate.toISOString().split('T')[0];
  const dayOfWeek = istDate.getUTCDay(); // 0=Sun..6=Sat

  let sunrise = new Date(`${dateKey}T00:45:00Z`); // ~06:15 AM IST fallback
  let sunset = new Date(`${dateKey}T12:15:00Z`); // ~05:45 PM IST fallback

  try {
    const res = await fetch(
      `https://api.sunrise-sunset.org/json?lat=28.6139&lng=77.2090&date=${dateKey}&formatted=0`,
    );
    if (res.ok) {
      const json = await res.json();
      if (json?.results?.sunrise && json?.results?.sunset) {
        sunrise = new Date(json.results.sunrise);
        sunset = new Date(json.results.sunset);
      }
    }
  } catch (_) {
    // Keep safe fallback sunrise/sunset if API is unavailable
  }

  const dayDurationMs = sunset.getTime() - sunrise.getTime();
  const slotMs = dayDurationMs / 8;

  const rahuSlot = RAHUKAAL_SLOT[dayOfWeek];
  const rahuStart = new Date(sunrise.getTime() + rahuSlot * slotMs);
  const rahuEnd = new Date(rahuStart.getTime() + slotMs);

  const solarNoonMs = sunrise.getTime() + dayDurationMs / 2;
  const abhijitStart = new Date(solarNoonMs - 24 * 60 * 1000);
  const abhijitEnd = new Date(solarNoonMs + 24 * 60 * 1000);

  const { error } = await supabase.from('panchang_daily').upsert(
    {
      date: dateKey,
      vara: VARA_NAMES[dayOfWeek],
      tithi: 'Shukla Paksha',
      nakshatra: '—',
      yoga: '—',
      karana: '—',
      paksha: 'Shukla',
      samvat: 'Vikram Samvat 2083',
      sunrise: formatIstTime(sunrise),
      sunset: formatIstTime(sunset),
      rahukaal: `${formatIstTime(rahuStart)} - ${formatIstTime(rahuEnd)}`,
      abhijit_muhurat: `${formatIstTime(abhijitStart)} - ${formatIstTime(abhijitEnd)}`,
    },
    { onConflict: 'date' },
  );

  if (error) {
    return new Response(JSON.stringify({ ok: false, error: error.message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  return new Response(
    JSON.stringify({
      ok: true,
      date: dateKey,
      sunrise: formatIstTime(sunrise),
      sunset: formatIstTime(sunset),
      rahukaal: `${formatIstTime(rahuStart)} - ${formatIstTime(rahuEnd)}`,
    }),
    { headers: { 'Content-Type': 'application/json' } },
  );
});
