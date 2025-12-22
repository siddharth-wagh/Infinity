import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  // Handle CORS preflight requests
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    const { user_id, name, email, phone, address } = await req.json()

    if (!user_id || !name || !email) {
      return new Response(
        JSON.stringify({ error: 'Missing required fields' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Check if MFD profile already exists
    const { data: existingProfile } = await supabaseClient
      .from('mfds')
      .select('id')
      .eq('user_id', user_id)
      .single()

    if (existingProfile) {
      return new Response(
        JSON.stringify({ message: 'MFD profile already exists', profile: existingProfile }),
        { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Create MFD profile
    const { data: newProfile, error } = await supabaseClient
      .from('mfds')
      .insert({
        user_id,
        name,
        email,
        phone,
        address,
        is_active: true
      })
      .select()
      .single()

    if (error) {
      console.error('Error creating MFD profile:', error)
      return new Response(
        JSON.stringify({ error: 'Failed to create MFD profile' }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Log the event
    await supabaseClient
      .from('audit_logs')
      .insert({
        event_type: 'mfd_profile_created',
        user_id,
        details: { mfd_id: newProfile.id, email }
      })

    return new Response(
      JSON.stringify({ message: 'MFD profile created successfully', profile: newProfile }),
      { status: 201, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )

  } catch (error) {
    console.error('Error in reconcile-mfd-profile:', error)
    return new Response(
      JSON.stringify({ error: 'Internal server error' }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )
  }
})













