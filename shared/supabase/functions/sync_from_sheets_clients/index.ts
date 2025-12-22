import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

import * as djwt from "https://deno.land/x/djwt@v2.8/mod.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

// ---------------- GOOGLE AUTH ---------------------

interface GoogleServiceAccount {
  private_key: string;
  client_email: string;
  token_uri: string;
}

async function getAccessToken(sa: GoogleServiceAccount): Promise<string> {
  const now = Math.floor(Date.now() / 1000);

  const claim = {
    iss: sa.client_email,
    sub: sa.client_email,
    scope: "https://www.googleapis.com/auth/spreadsheets",
    aud: sa.token_uri,
    exp: now + 3600,
    iat: now,
  };

  const header = { alg: "RS256", typ: "JWT" };

  const keyDER = Uint8Array.from(
    atob(
      sa.private_key
        .replace("-----BEGIN PRIVATE KEY-----", "")
        .replace("-----END PRIVATE KEY-----", "")
        .replace(/\n/g, "")
        .trim()
    ),
    (c) => c.charCodeAt(0)
  );

  const key = await crypto.subtle.importKey(
    "pkcs8",
    keyDER,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"]
  );

  const assertion = await djwt.create(header, claim, key);

  const r = await fetch(sa.token_uri, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion,
    }),
  });

  if (!r.ok) throw new Error(await r.text());
  const data = await r.json();
  return data.access_token;
}

// ---------------- READ BASIC CLIENTS ---------------------

async function readBasicClients(sheetId: string, accessToken: string) {
  const range = "Client Profile!A2:K1000"; // Basic schema (ID, Name, Email, Phone, Age...)
  const url = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}/values/${range}`;

  const r = await fetch(url, { headers: { Authorization: `Bearer ${accessToken}` } });
  if (!r.ok) return [];

  const data = await r.json();
  const rows = data.values || [];

  return rows
    .filter((row) => row && row[0])
    .map((row) => {
      const [id, name, email, phone, age, area, source, aum, sip, risk] = row;

      return {
        id: id?.trim() || null,
        name: name?.trim() || "",
        email: email?.trim() || null,
        phone: phone?.trim() || null,
        age: age ? Number(age) : null,
        area: area?.trim() || null,
        source: source?.trim() || null,
        aum: aum ? (typeof aum === 'string' ? parseFloat(aum.replace(/[₹,\s]/g, '')) : Number(aum)) : 0,
        sip_amount: sip ? (typeof sip === 'string' ? parseFloat(sip.replace(/[₹,\s]/g, '')) : Number(sip)) : 0,
        risk_profile: risk?.trim() || null,
      };
    });
}

// --------------------------------------------------------

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "Method not allowed" }), {
      status: 405,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  try {
    const auth = req.headers.get("authorization");
    if (!auth) {
      return new Response(JSON.stringify({ error: "Missing authorization" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const token = auth.replace("Bearer ", "");

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    const { data: userData } = await supabase.auth.getUser(token);
    const user = userData?.user;

    if (!user) {
      return new Response(JSON.stringify({ error: "Invalid user" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // FETCH MFD FOR THIS USER (try user_id first, then email)
    let mfdProfiles: any[] | null = null;
    
    const { data: mfdByUserId } = await supabase
      .from("mfds")
      .select("id, email")
      .eq("user_id", user.id)
      .order("created_at", { ascending: false })
      .limit(1);
    
    if (mfdByUserId && mfdByUserId.length > 0) {
      mfdProfiles = mfdByUserId;
      console.log(`✅ Found MFD by user_id: ${user.id}`);
    } else {
      // Fallback: Try by email
      console.log(`⚠️ MFD not found by user_id, trying email: ${user.email}`);
      const { data: mfdByEmail } = await supabase
        .from("mfds")
        .select("id, email")
        .eq("email", user.email || "")
        .order("created_at", { ascending: false })
        .limit(1);
      
      if (mfdByEmail && mfdByEmail.length > 0) {
        mfdProfiles = mfdByEmail;
        console.log(`✅ Found MFD by email: ${user.email}`);
      }
    }

    if (!mfdProfiles || mfdProfiles.length === 0) {
      return new Response(
        JSON.stringify({ error: "MFD profile not found", user_id: user.id, email: user.email }),
        { status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const mfdId = mfdProfiles[0].id;
    console.log(`📋 Using MFD ID: ${mfdId}`);

    // FETCH SHEET FOR THIS MFD 
    const { data: registries, error: registryError } = await supabase
      .from("sheets_registry")
      .select("sheet_id")
      .eq("mfd_id", mfdId)
      .eq("is_active", true)
      .order("created_at", { ascending: false })
      .limit(1);

    if (registryError || !registries || registries.length === 0) {
      return new Response(
        JSON.stringify({ error: "No active sheet registered for this MFD", details: registryError?.message }),
        { status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const sheetId = registries[0].sheet_id;

    // GOOGLE AUTH
    const saRaw = Deno.env.get("GOOGLE_SERVICE_ACCOUNT_KEY");
    if (!saRaw) {
      return new Response(
        JSON.stringify({ error: "Service account credentials not configured" }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }
    const sa = JSON.parse(saRaw);
    const accessToken = await getAccessToken(sa);

    // READ BASIC CLIENT DATA
    const sheetClients = await readBasicClients(sheetId, accessToken);
    const valid = sheetClients.filter((c) => c.id);

    if (valid.length === 0) {
      return new Response(
        JSON.stringify({
          message: "No valid client entries",
          clients_read: sheetClients.length,
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // FETCH EXISTING CLIENTS
    const ids = valid.map((v) => v.id);
    const existing = new Map();

    for (let i = 0; i < ids.length; i += 50) {
      const chunk = ids.slice(i, i + 50);

      const { data: exist } = await supabase
        .from("clients")
        .select("id")
        .in("id", chunk)
        .eq("assigned_mfd_user_id", user.id);

      exist?.forEach((x) => existing.set(x.id, true));
    }

    // BATCH UPSERT
    const now = new Date().toISOString();
    const toUpsert = valid.map((c) => ({
      ...c,
      updated_at: now,
      created_at: existing.has(c.id) ? undefined : now,
      user_id: user.id,
      assigned_mfd_user_id: user.id,
    }));

    let updated = 0,
      created = 0,
      errors = 0;

    for (let i = 0; i < toUpsert.length; i += 100) {
      const chunk = toUpsert.slice(i, i + 100);

      const { error } = await supabase
        .from("clients")
        .upsert(chunk, { onConflict: "id" });

      if (error) {
        errors += chunk.length;
      } else {
        chunk.forEach((item) => {
          if (existing.has(item.id)) updated++;
          else created++;
        });
      }
    }

    return new Response(
      JSON.stringify({
        message: "Client basic sync successful",
        clients_read: sheetClients.length,
        clients_updated: updated,
        clients_created: created,
        errors,
        sheet_id: sheetId,
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );

  } catch (err) {
    return new Response(
      JSON.stringify({ error: err.message }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});

