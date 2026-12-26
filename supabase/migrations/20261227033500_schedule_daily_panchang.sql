-- Schedule daily Panchang sync at 5:00 AM IST (23:30 UTC)
select cron.schedule(
  'sync-daily-panchang-5am-ist',
  '30 23 * * *',
  $$
  select net.http_post(
    url := 'https://vhemkvtpbkfftvglswvk.supabase.co/functions/v1/sync-daily-panchang',
    headers := '{"Content-Type": "application/json"}'::jsonb,
    body := '{}'::jsonb
  );
  $$
);
