-- Schedule daily Bhagavad Gita Shlok sync at 5:00 AM IST (23:30 UTC)
select cron.schedule(
  'sync-daily-shlok-5am-ist',
  '30 23 * * *',
  $$
  select net.http_post(
    url := 'https://vhemkvtpbkfftvglswvk.supabase.co/functions/v1/sync-daily-shlok',
    headers := '{"Content-Type": "application/json"}'::jsonb,
    body := '{}'::jsonb
  );
  $$
);
