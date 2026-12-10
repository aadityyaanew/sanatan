# Supabase Backend Setup

1. Open your Supabase project (`vhemkvtpbkfftvglswvk`) in the Supabase Dashboard.
2. Go to **SQL Editor** and run `supabase/migrations/001_initial_schema.sql`.
3. Run `supabase/seed/001_seed_data.sql` to populate initial Panchang, Gita Shlokas, Mantras, Aartis, Bhajans, Puja Guides, and Festivals.
4. To grant admin access to your account, run:
   ```sql
   update public.profiles set role = 'admin' where id = '<your-auth-user-uuid>';
   ```
5. (Optional) Deploy the Edge Function:
   ```bash
   supabase functions deploy admin-content --project-ref vhemkvtpbkfftvglswvk
   ```
