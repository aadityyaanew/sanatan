// Supabase Edge Function for Admin User Management (CRUD)
// Deploy with: npx supabase functions deploy admin-users --project-ref vhemkvtpbkfftvglswvk

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  const json = (data: unknown, status = 200) =>
    new Response(JSON.stringify(data), {
      status,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

    const authHeader = req.headers.get("Authorization") ?? "";
    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });

    const { data: { user }, error: authError } = await userClient.auth.getUser();
    if (authError || !user) return json({ error: "Unauthorized" }, 401);

    const adminClient = createClient(supabaseUrl, serviceRoleKey);
    const { data: callerProfile } = await adminClient
      .from("profiles")
      .select("role")
      .eq("id", user.id)
      .single();

    if (callerProfile?.role !== "admin") {
      return json({ error: "Forbidden: admin role required" }, 403);
    }

    const body = await req.json();
    const action = body.action as string;

    if (action === "list") {
      const { data: authUsers, error: listErr } =
        await adminClient.auth.admin.listUsers({ perPage: 200 });
      if (listErr) return json({ error: listErr.message }, 400);

      const { data: profiles, error: profErr } = await adminClient
        .from("profiles")
        .select("*")
        .order("created_at", { ascending: false });
      if (profErr) return json({ error: profErr.message }, 400);

      const emailById = new Map(
        (authUsers?.users ?? []).map((u) => [u.id, u.email ?? ""]),
      );

      const merged = (profiles ?? []).map((p) => ({
        ...p,
        email: emailById.get(p.id) ?? "",
      }));
      return json({ users: merged });
    }

    if (action === "create") {
      const { email, password, displayName, rashi, preferredLanguage, role } = body;
      const { data: created, error: createErr } =
        await adminClient.auth.admin.createUser({
          email,
          password,
          email_confirm: true,
          user_metadata: { display_name: displayName ?? "Devotee" },
        });
      if (createErr || !created.user) {
        return json({ error: createErr?.message ?? "Failed to create user" }, 400);
      }

      const { error: upErr } = await adminClient
        .from("profiles")
        .upsert({
          id: created.user.id,
          display_name: displayName ?? "Devotee",
          rashi: rashi ?? "mesha",
          preferred_language: preferredLanguage ?? "en",
          role: role ?? "user",
        });
      if (upErr) return json({ error: upErr.message }, 400);

      return json({ id: created.user.id });
    }

    if (action === "update") {
      const { id, displayName, rashi, preferredLanguage, role, notificationsEnabled } = body;
      if (!id) return json({ error: "id required" }, 400);

      const updates: Record<string, unknown> = {
        updated_at: new Date().toISOString(),
      };
      if (displayName !== undefined) updates.display_name = displayName;
      if (rashi !== undefined) updates.rashi = rashi;
      if (preferredLanguage !== undefined) updates.preferred_language = preferredLanguage;
      if (role !== undefined) updates.role = role;
      if (notificationsEnabled !== undefined) {
        updates.notifications_enabled = notificationsEnabled;
      }

      const { error: updErr } = await adminClient
        .from("profiles")
        .update(updates)
        .eq("id", id);
      if (updErr) return json({ error: updErr.message }, 400);

      return json({ ok: true });
    }

    if (action === "delete") {
      const { id } = body;
      if (!id) return json({ error: "id required" }, 400);
      if (id === user.id) {
        return json({ error: "Cannot delete your own active admin account" }, 400);
      }

      const { error: delErr } = await adminClient.auth.admin.deleteUser(id);
      if (delErr) return json({ error: delErr.message }, 400);

      return json({ ok: true });
    }

    return json({ error: "Invalid action" }, 400);
  } catch (e) {
    return json({ error: String(e) }, 500);
  }
});
