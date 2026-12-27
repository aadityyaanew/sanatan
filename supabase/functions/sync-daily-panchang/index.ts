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

async function fetchProkeralaPanchang(dateKey: string, clientId: string, clientSecret: string) {
  const tokenRes = await fetch('https://api.prokerala.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'client_credentials',
      client_id: clientId,
      client_secret: clientSecret,
    }),
  });
  if (!tokenRes.ok) return null;
  const tokenData = await tokenRes.json();
  const accessToken = tokenData?.access_token;
  if (!accessToken) return null;

  const datetime = `${dateKey}T06:00:00+05:30`;
  const url =
    `https://api.prokerala.com/v2/astrology/panchang?ayanamsa=1&coordinates=28.6139,77.2090&datetime=${encodeURIComponent(datetime)}`;
  const res = await fetch(url, {
    headers: { Authorization: `Bearer ${accessToken}` },
  });
  if (!res.ok) return null;
  const json = await res.json();
  return json?.data ?? null;
}

Deno.serve(async () => {
  const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  const prokeralaId = Deno.env.get('PROKERALA_CLIENT_ID');
  const prokeralaSecret = Deno.env.get('PROKERALA_CLIENT_SECRET');
  const supabase = createClient(supabaseUrl, serviceRoleKey);

  // Current date in IST (UTC + 5:30)
  const nowUtc = new Date();
  const istMs = nowUtc.getTime() + 5.5 * 60 * 60 * 1000;
  const istDate = new Date(istMs);
  const dateKey = istDate.toISOString().split('T')[0];
  const dayOfWeek = istDate.getUTCDay();

  let sunrise = new Date(`${dateKey}T01:42:00Z`);
  let sunset = new Date(`${dateKey}T12:02:00Z`);
  let tithi = 'Shukla Paksha';
  let nakshatra = '—';
  let yoga = '—';
  let karana = '—';
  let paksha = 'Shukla';
  let source = 'fallback';

  if (prokeralaId && prokeralaSecret) {
    try {
      const p = await fetchProkeralaPanchang(dateKey, prokeralaId, prokeralaSecret);
      if (p) {
        if (p.sunrise) sunrise = new Date(p.sunrise);
        if (p.sunset) sunset = new Date(p.sunset);
        if (Array.isArray(p.tithi) && p.tithi.length > 0) {
          tithi = p.tithi[0]?.name ?? tithi;
          paksha = p.tithi[0]?.paksha ?? paksha;
        }
        if (Array.isArray(p.nakshatra) && p.nakshatra.length > 0) {
          nakshatra = p.nakshatra[0]?.name ?? nakshatra;
        }
        if (Array.isArray(p.yoga) && p.yoga.length > 0) {
          yoga = p.yoga[0]?.name ?? yoga;
        }
        if (Array.isArray(p.karana) && p.karana.length > 0) {
          karana = p.karana[0]?.name ?? karana;
        }
        source = 'prokerala';
      }
    } catch (_) {}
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
      tithi,
      nakshatra,
      yoga,
      karana,
      paksha,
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
      source,
      date: dateKey,
      tithi,
      nakshatra,
      yoga,
      karana,
      sunrise: formatIstTime(sunrise),
      sunset: formatIstTime(sunset),
    }),
    { headers: { 'Content-Type': 'application/json' } },
  );
});
