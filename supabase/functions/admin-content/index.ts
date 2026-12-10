// Supabase Edge Function for Admin Content Management
// Deploy with: supabase functions deploy admin-content

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const ALLOWED_TABLES = new Set([
  "panchang_daily",
  "rashi_horoscopes",
  "gita_shlokas",
  "devotional_items",
  "puja_guides",
  "festivals",
]);

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "Method not allowed" }), {
      status: 405,
      headers: { "Content-Type": "application/json" },
    });
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const publishableKey = Deno.env.get("SUPABASE_ANON_KEY")!;
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

  const authHeader = req.headers.get("Authorization") ?? "";
  const userClient = createClient(supabaseUrl, publishableKey, {
    global: { headers: { Authorization: authHeader } },
  });

  const {
    data: { user },
    error: authError,
  } = await userClient.auth.getUser();

  if (authError || !user) {
    return new Response(JSON.stringify({ error: "Unauthorized" }), {
      status: 401,
      headers: { "Content-Type": "application/json" },
    });
  }

  const adminClient = createClient(supabaseUrl, serviceRoleKey);
  const { data: profile } = await adminClient
    .from("profiles")
    .select("role")
    .eq("id", user.id)
    .single();

  if (profile?.role !== "admin") {
    return new Response(JSON.stringify({ error: "Forbidden: admin role required" }), {
      status: 403,
      headers: { "Content-Type": "application/json" },
    });
  }

  const { table, action, payload, id } = await req.json();
  if (!ALLOWED_TABLES.has(table)) {
    return new Response(JSON.stringify({ error: "Invalid table" }), {
      status: 400,
      headers: { "Content-Type": "application/json" },
    });
  }

  let result;
  if (action === "upsert") {
    result = await adminClient.from(table).upsert(payload).select();
  } else if (action === "delete" && id) {
    result = await adminClient.from(table).delete().eq("id", id);
  } else {
    return new Response(JSON.stringify({ error: "Invalid action" }), {
      status: 400,
      headers: { "Content-Type": "application/json" },
    });
  }

  if (result.error) {
    return new Response(JSON.stringify({ error: result.error.message }), {
      status: 400,
      headers: { "Content-Type": "application/json" },
    });
  }

  return new Response(JSON.stringify({ data: result.data }), {
    status: 200,
    headers: { "Content-Type": "application/json" },
  });
});
