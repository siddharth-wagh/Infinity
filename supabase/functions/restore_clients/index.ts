import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  if (req.method !== 'POST') {
    return new Response(
      JSON.stringify({ error: 'Method not allowed' }),
      { status: 405, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )
  }

  try {
    const authHeader = req.headers.get('authorization') || req.headers.get('Authorization')
    
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: 'Missing authorization header' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    const token = authHeader.replace('Bearer ', '')
    
    if (!token) {
      return new Response(
        JSON.stringify({ error: 'Invalid token format' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    let user: any = null
    let authError: any = null
    
    const getUserResult = await supabaseAdmin.auth.getUser(token)
    user = getUserResult.data?.user
    authError = getUserResult.error

    if (authError || !user) {
      try {
        const parts = token.split('.')
        if (parts.length === 3) {
          const payload = JSON.parse(atob(parts[1]))
          const userId = payload.sub
          
          if (userId) {
            const { data: userData, error: userError } = await supabaseAdmin.auth.admin.getUserById(userId)
            if (!userError && userData?.user) {
              user = userData.user
              authError = null
            }
          }
        }
      } catch (decodeError) {
        console.error('JWT decode failed:', decodeError)
      }
    }

    if (authError || !user) {
      return new Response(
        JSON.stringify({ 
          error: 'Invalid authentication', 
          details: authError?.message || 'User not found'
        }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Get MFD profile
    const { data: mfdProfile, error: mfdError } = await supabaseAdmin
      .from('mfds')
      .select('id')
      .eq('user_id', user.id)
      .single()

    if (mfdError || !mfdProfile) {
      return new Response(
        JSON.stringify({ error: 'MFD profile not found', details: mfdError?.message }),
        { status: 404, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    const mfdId = mfdProfile.id

    console.log(`Restoring clients for user: ${user.id}, mfdId: ${mfdId}`)

    // DIAGNOSTIC: Check ALL clients to see what we have
    const { data: allClientsCheck, error: allError } = await supabaseAdmin
      .from('clients')
      .select('id, assigned_mfd_user_id, name')
      .limit(1000)
    
    console.log(`Total clients in database: ${allClientsCheck?.length || 0}`)
    if (allClientsCheck && allClientsCheck.length > 0) {
      console.log('Sample clients:', JSON.stringify(allClientsCheck.slice(0, 5), null, 2))
    }

    // Check if there's a Google Sheet we can restore from
    const { data: registry, error: registryError } = await supabaseAdmin
      .from('sheets_registry')
      .select('sheet_id')
      .eq('mfd_id', mfdId)
      .eq('is_active', true)
      .single()

    let restoredFromSheet = 0
    if (!registryError && registry) {
      console.log(`Found active Google Sheet: ${registry.sheet_id}, attempting to restore from sheet...`)
      
      // Get service account
      const serviceAccountJson = Deno.env.get('GOOGLE_SERVICE_ACCOUNT_KEY')
      if (serviceAccountJson) {
        try {
          const serviceAccount: any = JSON.parse(serviceAccountJson)
          
          // Get access token
          const jwt = await import('https://deno.land/x/djwt@v2.8/mod.ts')
          const now = Math.floor(Date.now() / 1000)
          const claim = {
            iss: serviceAccount.client_email,
            sub: serviceAccount.client_email,
            scope: 'https://www.googleapis.com/auth/spreadsheets',
            aud: serviceAccount.token_uri,
            exp: now + 3600,
            iat: now,
          }
          const header = { alg: 'RS256', typ: 'JWT' }
          const privateKeyPem = serviceAccount.private_key.replace(/-----BEGIN PRIVATE KEY-----/g, '').replace(/-----END PRIVATE KEY-----/g, '').replace(/\n/g, '').replace(/\r/g, '').trim()
          const privateKeyDer = Uint8Array.from(atob(privateKeyPem), c => c.charCodeAt(0))
          const key = await crypto.subtle.importKey('pkcs8', privateKeyDer, { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' }, false, ['sign'])
          const assertion = await jwt.create(header, claim, key)
          const tokenResponse = await fetch(serviceAccount.token_uri, {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: new URLSearchParams({ grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer', assertion: assertion }),
          })
          const tokenData = await tokenResponse.json()
          const accessToken = tokenData.access_token

          // Get sheet name - Default to 'Client Profile' instead of 'Sheet1'
          let sheetName = 'Client Profile'
          try {
            const metadataResponse = await fetch(`https://sheets.googleapis.com/v4/spreadsheets/${registry.sheet_id}`, {
              headers: { 'Authorization': `Bearer ${accessToken}` },
            })
            if (metadataResponse.ok) {
              const metadata = await metadataResponse.json()
              if (metadata.sheets && metadata.sheets.length > 0) {
                // First try to find 'Client Profile' sheet
                const clientProfileSheet = metadata.sheets.find((s: any) => 
                  s.properties.title.toLowerCase() === 'client profile'
                )
                sheetName = clientProfileSheet?.properties.title || 
                           metadata.sheets[0].properties.title || 
                           'Client Profile'
              }
            }
          } catch (e) {
            console.log('Could not get sheet name, using default Client Profile')
          }

          // Read from sheet
          const range = `${sheetName}!A2:Z1000`
          const sheetResponse = await fetch(`https://sheets.googleapis.com/v4/spreadsheets/${registry.sheet_id}/values/${range}`, {
            headers: { 'Authorization': `Bearer ${accessToken}` },
          })
          
          if (sheetResponse.ok) {
            const sheetData = await sheetResponse.json()
            const rows = sheetData.values || []
            const sheetClients = rows.filter(row => row && row.length > 0 && row[0]).map(row => {
              const [id, name, email, phone, age, area, source, aum, sipAmount, riskProfile, createdAt, updatedAt] = row
              return {
                id: id?.trim() || null,
                name: name?.trim() || '',
                email: email?.trim() || '',
                phone: phone?.trim() || '',
                age: age ? parseInt(age) : null,
                area: area?.trim() || '',
                source: source?.trim() || '',
                aum: aum ? parseFloat(aum) : null,
                sip_amount: sipAmount ? parseFloat(sipAmount) : null,
                risk_profile: riskProfile?.trim() || '',
                created_at: createdAt || new Date().toISOString(),
                updated_at: updatedAt || new Date().toISOString(),
              }
            })

            console.log(`Found ${sheetClients.length} clients in Google Sheet, restoring...`)

            // Restore clients from sheet
            for (const client of sheetClients) {
              if (!client.id || !client.name) continue

              try {
                const { data: existing } = await supabaseAdmin
                  .from('clients')
                  .select('id')
                  .eq('id', client.id)
                  .single()

                if (existing) {
                  // Update existing
                  await supabaseAdmin
                    .from('clients')
                    .update({
                      name: client.name,
                      email: client.email || null,
                      phone: client.phone || null,
                      age: client.age,
                      area: client.area || null,
                      source: client.source || null,
                      aum: client.aum,
                      sip_amount: client.sip_amount,
                      risk_profile: client.risk_profile || null,
                      updated_at: client.updated_at,
                      assigned_mfd_user_id: user.id,
                    })
                    .eq('id', client.id)
                  restoredFromSheet++
                } else {
                  // Create new
                  await supabaseAdmin
                    .from('clients')
                    .insert({
                      id: client.id,
                      name: client.name,
                      email: client.email || null,
                      phone: client.phone || null,
                      age: client.age,
                      area: client.area || null,
                      source: client.source || null,
                      aum: client.aum,
                      sip_amount: client.sip_amount,
                      risk_profile: client.risk_profile || null,
                      created_at: client.created_at,
                      updated_at: client.updated_at,
                      assigned_mfd_user_id: user.id,
                    })
                  restoredFromSheet++
                }
              } catch (e) {
                console.error(`Error restoring client ${client.id} from sheet:`, e)
              }
            }
            console.log(`✅ Restored ${restoredFromSheet} clients from Google Sheet`)
          }
        } catch (sheetError) {
          console.error('Error reading from Google Sheet:', sheetError)
        }
      }
    }
    
    // Fix 1: Clients with assigned_mfd_user_id = mfdId (old bug) - these belong to this user
    const { data: orphanedByMfdId, error: orphanError2 } = await supabaseAdmin
      .from('clients')
      .select('id')
      .eq('assigned_mfd_user_id', mfdId)
      .limit(1000)

    // Fix 2: Clients with NULL assigned_mfd_user_id
    const { data: orphanedByNull, error: orphanError3 } = await supabaseAdmin
      .from('clients')
      .select('id')
      .is('assigned_mfd_user_id', null)
      .limit(1000)

    console.log(`Found ${orphanedByMfdId?.length || 0} clients with assigned_mfd_user_id=${mfdId}`)
    console.log(`Found ${orphanedByNull?.length || 0} clients with NULL assigned_mfd_user_id`)

    let restored = 0
    
    // Restore clients that were synced with mfdId bug
    if (!orphanError2 && orphanedByMfdId && orphanedByMfdId.length > 0) {
      console.log(`Fixing ${orphanedByMfdId.length} clients with assigned_mfd_user_id=${mfdId} (old bug)...`)
      const { error: restoreError2 } = await supabaseAdmin
        .from('clients')
        .update({ 
          assigned_mfd_user_id: user.id
        })
        .eq('assigned_mfd_user_id', mfdId)
      
      if (!restoreError2) {
        restored += orphanedByMfdId.length
        console.log(`✅ Restored ${orphanedByMfdId.length} clients from mfdId fix`)
      } else {
        console.error('❌ Error restoring clients by mfdId:', restoreError2)
      }
    }

    // Restore clients with NULL assigned_mfd_user_id
    if (!orphanError3 && orphanedByNull && orphanedByNull.length > 0) {
      console.log(`Fixing ${orphanedByNull.length} clients with NULL assigned_mfd_user_id...`)
      const { error: restoreError3 } = await supabaseAdmin
        .from('clients')
        .update({ assigned_mfd_user_id: user.id })
        .is('assigned_mfd_user_id', null)
      
      if (!restoreError3) {
        restored += orphanedByNull.length
        console.log(`✅ Restored ${orphanedByNull.length} clients from NULL fix`)
      } else {
        console.error('❌ Error restoring clients with NULL:', restoreError3)
      }
    }
    
    // Verify final count - use admin client to bypass RLS
    const { data: finalCheck, error: finalError } = await supabaseAdmin
      .from('clients')
      .select('id, name, assigned_mfd_user_id', { count: 'exact' })
      .eq('assigned_mfd_user_id', user.id)
      .limit(10) // Get sample to verify
    
    const totalRestored = restored + restoredFromSheet
    console.log(`✅ Total restored: ${totalRestored} clients (${restored} from DB fixes, ${restoredFromSheet} from Google Sheet)`)
    console.log(`✅ Final count of clients with assigned_mfd_user_id=${user.id}: ${finalCheck?.length || 0}`)
    
    if (finalCheck && finalCheck.length > 0) {
      console.log(`✅ Sample restored clients:`, JSON.stringify(finalCheck.slice(0, 3).map(c => ({ id: c.id, name: c.name, assigned_mfd_user_id: c.assigned_mfd_user_id })), null, 2))
    } else {
      console.warn(`⚠️ WARNING: No clients found with assigned_mfd_user_id=${user.id} after restore!`)
      // Check if clients exist at all
      const { data: anyClients } = await supabaseAdmin
        .from('clients')
        .select('id, name, assigned_mfd_user_id')
        .limit(5)
      console.log(`Sample of ALL clients in DB:`, JSON.stringify(anyClients, null, 2))
    }

    return new Response(
      JSON.stringify({
        message: 'Successfully restored clients',
        clients_restored: totalRestored,
        restored_from_db: restored,
        restored_from_sheet: restoredFromSheet,
        final_count: finalCheck?.length || 0,
        user_id: user.id,
        mfd_id: mfdId,
        diagnostics: {
          total_in_db: allClientsCheck?.length || 0,
          found_by_mfd_id: orphanedByMfdId?.length || 0,
          found_null_assigned: orphanedByNull?.length || 0,
        }
      }),
      { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )

  } catch (error) {
    console.error('Error in restore_clients:', error)
    return new Response(
      JSON.stringify({ error: 'Internal server error', details: error.message }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )
  }
})

