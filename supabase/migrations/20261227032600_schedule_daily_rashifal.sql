-- Schedule daily Rashifal sync at 5:00 AM IST (23:30 UTC)
create extension if not exists pg_cron;
create extension if not exists pg_net;

select cron.schedule(
  'sync-daily-rashifal-5am-ist',
  '30 23 * * *',
  $$
  select net.http_post(
    url := 'https://vhemkvtpbkfftvglswvk.supabase.co/functions/v1/sync-daily-rashifal',
    headers := '{"Content-Type": "application/json"}'::jsonb,
    body := '{}'::jsonb
  );
  $$
);
