import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type, x-mfd-token',
}

serve(async (req) => {
  // Handle CORS preflight requests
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
    // Create Supabase client with service role for admin operations
    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    // Get the authorization header from the request (check both lowercase and capitalized)
    const authHeader = req.headers.get('authorization') || req.headers.get('Authorization')
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: 'Invalid authentication', details: 'Auth session missing! Please log in again.' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Extract token from Bearer header
    const token = authHeader.replace(/^Bearer /i, '').trim()
    
    if (!token || token.length === 0) {
      return new Response(
        JSON.stringify({ error: 'Invalid authentication', details: 'Auth token is empty. Please log in again.' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }
    
    // Verify user token using service role client
    let verifiedUser: any = null
    
    const { data: { user }, error: authError } = await supabaseAdmin.auth.getUser(token)

    if (!authError && user) {
      verifiedUser = user
    } else {
      // Try alternative method: decode JWT manually if getUser fails
      try {
        const parts = token.split('.')
        if (parts.length === 3) {
          const payload = JSON.parse(atob(parts[1]))
          const userId = payload.sub
          
          if (userId) {
            const { data: userData, error: userError } = await supabaseAdmin.auth.admin.getUserById(userId)
            if (!userError && userData?.user) {
              verifiedUser = userData.user
            } else {
              return new Response(
                JSON.stringify({ error: 'Invalid authentication', details: authError?.message || 'User not found. Please log in again.' }),
                { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
              )
            }
          } else {
            return new Response(
              JSON.stringify({ error: 'Invalid authentication', details: authError?.message || 'Invalid token. Please log in again.' }),
              { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
            )
          }
        } else {
          return new Response(
            JSON.stringify({ error: 'Invalid authentication', details: authError?.message || 'Invalid token format. Please log in again.' }),
            { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
          )
        }
      } catch (decodeError) {
        console.error('JWT decode failed:', decodeError)
        return new Response(
          JSON.stringify({ error: 'Invalid authentication', details: authError?.message || 'Token validation failed. Please log in again.' }),
          { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }
    }
    
    if (!verifiedUser) {
      return new Response(
        JSON.stringify({ error: 'Invalid authentication', details: 'User verification failed. Please log in again.' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    const { sheet_url } = await req.json()

    if (!sheet_url) {
      return new Response(
        JSON.stringify({ error: 'Missing sheet_url' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Extract sheet_id from Google Sheets URL
    // Format: https://docs.google.com/spreadsheets/d/{SHEET_ID}/edit...
    const sheetIdMatch = sheet_url.match(/\/spreadsheets\/d\/([a-zA-Z0-9-_]+)/)
    if (!sheetIdMatch) {
      return new Response(
        JSON.stringify({ error: 'Invalid Google Sheets URL format' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    const sheetId = sheetIdMatch[1]

    // Get MFD profile for this user
    const { data: mfdProfile, error: mfdError } = await supabaseAdmin
      .from('mfds')
      .select('id')
      .eq('user_id', verifiedUser.id)
      .single()

    if (mfdError || !mfdProfile) {
      return new Response(
        JSON.stringify({ error: 'MFD profile not found', details: mfdError?.message }),
        { status: 404, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    const mfdId = mfdProfile.id
    const userId = verifiedUser.id

    // Generate secret token for this sheet
    const secretToken = crypto.randomUUID() + '-' + crypto.randomUUID()

    // Check if sheet already registered for this MFD
    const { data: existing, error: existingError } = await supabaseAdmin
      .from('sheets_registry')
      .select('id, secret_token')
      .eq('mfd_id', mfdId)
      .eq('sheet_id', sheetId)
      .maybeSingle()

    let result
    if (existing && !existingError) {
      // Update existing registration
      const { data, error } = await supabaseAdmin
        .from('sheets_registry')
        .update({
          secret_token: secretToken,
          updated_at: new Date().toISOString(),
          is_active: true
        })
        .eq('id', existing.id)
        .select()
        .single()

      if (error) {
        console.error('Error updating sheet registration:', error)
        return new Response(
          JSON.stringify({ error: 'Failed to update sheet registration', details: error.message }),
          { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }

      result = data
    } else {
      // Create new registration
      const { data, error } = await supabaseAdmin
        .from('sheets_registry')
        .insert({
          mfd_id: mfdId,
          sheet_id: sheetId,
          secret_token: secretToken,
          is_active: true
        })
        .select()
        .single()

      if (error) {
        console.error('Error creating sheet registration:', error)
        return new Response(
          JSON.stringify({ error: 'Failed to register sheet', details: error.message }),
          { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }

      result = data
    }

    return new Response(
      JSON.stringify({
        message: 'Sheet registered successfully',
        sheet_id: sheetId,
        secret_token: secretToken, // Return token for Apps Script setup
        registry_id: result.id
      }),
      { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )

  } catch (error) {
    console.error('Error in register_sheet:', error)
    return new Response(
      JSON.stringify({ error: 'Internal server error', details: error.message }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )
  }
})

