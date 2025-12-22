import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type, x-secret-token',
}

/// Webhook endpoint for Google Sheets Apps Script to trigger sync
/// This allows Sheets → App sync when user edits Google Sheets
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
    // Check for apikey header (required by Supabase Edge Functions)
    const apikey = req.headers.get('apikey')
    if (!apikey) {
      console.error('Missing apikey header')
      console.error('Headers:', Object.fromEntries(req.headers.entries()))
      
      return new Response(
        JSON.stringify({ 
          error: 'Missing authorization header',
          details: 'Please ensure your Google Apps Script sends the apikey header with the Supabase anon key.',
          help: 'Add "apikey" header to your Apps Script request with the SUPABASE_ANON_KEY value.'
        }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Get secret token from request
    const body = await req.json().catch(() => ({}))
    const secretToken = body.secret_token || req.headers.get('x-secret-token')
    const module = body.module || 'clients' // 'clients', 'nca', or 'client_profile'
    
    if (!secretToken) {
      console.error('Missing secret_token in request')
      console.error('Body:', JSON.stringify(body))
      console.error('Headers:', Object.fromEntries(req.headers.entries()))
      
      return new Response(
        JSON.stringify({ 
          error: 'Missing secret_token',
          details: 'Please ensure your Google Apps Script sends the secret_token in the request body or x-secret-token header.',
          help: 'Check that SECRET_TOKEN is set correctly in your Apps Script and that it matches the token from your app.'
        }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    // Find MFD by secret token - handle multiple registries by taking the first active one
    console.log(`🔍 Looking for registry with secret_token: ${secretToken.substring(0, 8)}...`)
    
    const { data: registries, error: registryError } = await supabaseAdmin
      .from('sheets_registry')
      .select('mfd_id, sheet_id, secret_token, is_active')
      .eq('secret_token', secretToken)
      .eq('is_active', true)
      .order('created_at', { ascending: false })
      .limit(1)

    if (registryError) {
      console.error('❌ Error querying sheets_registry:', registryError)
      return new Response(
        JSON.stringify({ 
          error: 'Database error',
          details: registryError.message,
          help: 'Please check your database connection and try again.'
        }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    if (!registries || registries.length === 0) {
      // Check if token exists but is inactive
      const { data: inactiveRegistries } = await supabaseAdmin
        .from('sheets_registry')
        .select('mfd_id, is_active')
        .eq('secret_token', secretToken)
        .limit(1)
      
      if (inactiveRegistries && inactiveRegistries.length > 0) {
        console.error(`❌ Found registry but it's inactive`)
        return new Response(
          JSON.stringify({ 
            error: 'Sheet registry is inactive',
            details: 'Your Google Sheet is registered but marked as inactive. Please activate it in the app.',
            help: 'Go to Profile → Google Sheets Sync → Activate Sheet'
          }),
          { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }
      
      console.error(`❌ No registry found with secret_token: ${secretToken.substring(0, 8)}...`)
      return new Response(
        JSON.stringify({ 
          error: 'Invalid secret token',
          details: 'The secret token from your Google Apps Script does not match any registered sheet.',
          help: 'Please check:\n1. Your SECRET_TOKEN in Google Apps Script matches the token shown in the app (Profile → Google Sheets Sync)\n2. Your sheet is properly registered in the app\n3. You have internet connection'
        }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }
    
    console.log(`✅ Found registry: mfd_id=${registries[0].mfd_id}, sheet_id=${registries[0].sheet_id}`)

    // If multiple registries exist, use the most recent one
    const registry = registries[0]

    // Get MFD user_id - handle multiple MFDs by taking the first one
    const { data: mfds, error: mfdError } = await supabaseAdmin
      .from('mfds')
      .select('user_id')
      .eq('id', registry.mfd_id)
      .limit(1)

    if (mfdError || !mfds || mfds.length === 0) {
      return new Response(
        JSON.stringify({ error: 'MFD not found' }),
        { status: 404, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // If multiple MFDs exist, use the first one
    const mfd = mfds[0]

    // Get user's auth token by creating a session for the user
    // We'll use service role to get user and then perform sync
    const { data: userData, error: userError } = await supabaseAdmin.auth.admin.getUserById(mfd.user_id)
    
    if (userError || !userData?.user) {
      return new Response(
        JSON.stringify({ error: 'User not found' }),
        { status: 404, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    const userId = userData.user.id
    console.log(`Webhook triggered: Syncing ${module} from sheets for user ${userId}`)
    
    // Get service account for Google Sheets API
    const serviceAccountJson = Deno.env.get('GOOGLE_SERVICE_ACCOUNT_KEY')
    if (!serviceAccountJson) {
      return new Response(
        JSON.stringify({ error: 'Service account credentials not configured' }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Get access token for Google Sheets
    const serviceAccount = JSON.parse(serviceAccountJson)
    const getAccessToken = async (serviceAccount: any): Promise<string> => {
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
      const privateKeyPem = serviceAccount.private_key
        .replace(/-----BEGIN PRIVATE KEY-----/g, '')
        .replace(/-----END PRIVATE KEY-----/g, '')
        .replace(/\n/g, '')
        .replace(/\r/g, '')
        .trim()
      const privateKeyDer = Uint8Array.from(atob(privateKeyPem), c => c.charCodeAt(0))
      const key = await crypto.subtle.importKey('pkcs8', privateKeyDer, {
        name: 'RSASSA-PKCS1-v1_5',
        hash: 'SHA-256',
      }, false, ['sign'])
      const assertion = await jwt.create(header, claim, key)
      const tokenResponse = await fetch(serviceAccount.token_uri, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({
          grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
          assertion: assertion,
        }),
      })
      if (!tokenResponse.ok) {
        throw new Error(`Failed to get access token: ${tokenResponse.status}`)
      }
      const tokenData = await tokenResponse.json()
      return tokenData.access_token
    }
    
    const accessToken = await getAccessToken(serviceAccount)
    
    // Perform the sync based on module
    if (module === 'client_profile') {
      // Read Client Profile sheet
      // Skip rows 1-3 (section headings + header), start from row 4, 30 columns (A-AD)
      const range = `Client Profile!A4:AD1000`
      const url = `https://sheets.googleapis.com/v4/spreadsheets/${registry.sheet_id}/values/${range}`
      const response = await fetch(url, {
        headers: { 'Authorization': `Bearer ${accessToken}` },
      })
      
      if (!response.ok) {
        if (response.status === 400) {
          return new Response(
            JSON.stringify({ message: 'Client Profile sheet not found or empty', module: 'client_profile' }),
            { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
          )
        }
        throw new Error(`Failed to read Client Profile sheet: ${response.status}`)
      }
      
      const data = await response.json()
      const rows = data.values || []
      const clientProfiles = rows
        .filter(row => row && row.length > 0 && row[0])
        .map((row) => {
          // Match exact column order: ID, Client Name, notes, Touchpoints, Client Creation Year, Source, Source Description,
          // Birthdate, Birthmonth, Gender, Marital Status, Occupation, Income Group, Dependants, Contact no., Email ID,
          // Area, Client Risk Profile, Goals Mapped, Total AUM of Client, SIP, Term, Health, PA, SWP Corpus, PMS, AIF, LAS, LI Premium (Savings Plan), ULIPs
          const [id, clientName, notes, touchpoints, clientCreationYear, source, sourceDescription, birthdateStr, birthmonth, gender, maritalStatus, occupation, incomeGroup, dependants, contactNo, emailId, area, clientRiskProfile, goalsMapped, totalAum, sip, term, health, pa, swpCorpus, pms, aif, las, liPremium, ulips] = row
          let dateOfBirth: Date | null = null
          if (birthdateStr) {
            try {
              dateOfBirth = new Date(birthdateStr)
              if (isNaN(dateOfBirth.getTime())) dateOfBirth = null
            } catch (e) {}
          }
          return {
            id: id?.trim() || '',
            client_creation_year: clientCreationYear ? parseInt(clientCreationYear) : null,
            source: source?.trim() || null,
            source_description: sourceDescription?.trim() || null,
            name: clientName?.trim() || '',
            notes: notes?.trim() || null,
            date_of_birth: dateOfBirth ? dateOfBirth.toISOString().split('T')[0] : null,
            gender: gender?.trim() || null,
            marital_status: maritalStatus?.trim() || null,
            occupation: occupation?.trim() || null,
            income_group: incomeGroup?.trim() || null,
            dependants: dependants ? parseInt(dependants) : null,
            phone: contactNo?.trim() || null,
            email: emailId?.trim() || null,
            area: area?.trim() || null,
            risk_profile: clientRiskProfile?.trim() || null,
            aum: totalAum ? (typeof totalAum === 'string' ? parseFloat(totalAum.replace(/[₹,\s]/g, '')) : parseFloat(totalAum)) : null,
            sip_amount: sip ? (typeof sip === 'string' ? parseFloat(sip.replace(/[₹,\s]/g, '')) : parseFloat(sip)) : null,
            term: term ? parseFloat(term) : null,
            health: health ? parseFloat(health) : null,
            pa: pa ? parseFloat(pa) : null,
            swp_corpus: swpCorpus ? parseFloat(swpCorpus) : null,
            pms_aif: (pms ? parseFloat(pms) : null) || (aif ? parseFloat(aif) : null), // Combine PMS and AIF
            las: las ? parseFloat(las) : null,
            li_premium: liPremium ? parseFloat(liPremium) : null,
            ulips: ulips ? parseFloat(ulips) : null,
          }
        })
      
      // Filter valid profiles
      const validProfiles = clientProfiles.filter(p => p.id && p.name)
      console.log(`Processing ${validProfiles.length} valid client profiles from webhook`)
      
      if (validProfiles.length === 0) {
        return new Response(
          JSON.stringify({
            message: 'No valid client profiles to sync',
            client_profile_read: clientProfiles.length,
            client_profile_updated: 0,
            client_profile_created: 0,
            errors: 0,
          }),
          { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }

      // Fetch all existing clients for this user - CHUNKED to avoid URL length limits
      const clientIds = validProfiles.map(p => p.id)
      const existingClientsMap = new Map()
      
      // Process in chunks of 50 to avoid URL length limits
      const chunkSize = 50
      for (let i = 0; i < clientIds.length; i += chunkSize) {
        const chunk = clientIds.slice(i, i + chunkSize)
        const { data: chunkClients, error: fetchError } = await supabaseAdmin
          .from('clients')
          .select('id, name, client_creation_year, source, source_description, notes, date_of_birth, gender, marital_status, occupation, income_group, dependants, phone, email, area, risk_profile, aum, sip_amount, term, health, pa, swp_corpus, pms_aif, las, li_premium, ulips')
          .in('id', chunk)
          .eq('assigned_mfd_user_id', userId)
        
        if (fetchError) {
          console.error(`Error fetching existing clients (chunk ${i}-${Math.min(i + chunkSize, clientIds.length)}):`, fetchError)
          continue
        }
        
        if (chunkClients) {
          for (const client of chunkClients) {
            existingClientsMap.set(client.id, client)
          }
        }
      }

      const toUpdate: any[] = []
      const toInsert: any[] = []
      const now = new Date().toISOString()

      // Helper to calculate age
      const calculateAge = (dateOfBirth: string | null): number => {
        if (!dateOfBirth) return 0
        try {
          const birthDate = new Date(dateOfBirth)
          const today = new Date()
          let age = today.getFullYear() - birthDate.getFullYear()
          const monthDiff = today.getMonth() - birthDate.getMonth()
          if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < birthDate.getDate())) {
            age--
          }
          return age
        } catch (e) {
          return 0
        }
      }

      // Prepare batch upsert
      for (const clientProfile of validProfiles) {
        const existing = existingClientsMap.get(clientProfile.id)
        
        const clientData = {
          id: clientProfile.id,
          name: clientProfile.name,
          client_creation_year: clientProfile.client_creation_year,
          source: clientProfile.source,
          source_description: clientProfile.source_description,
          notes: clientProfile.notes,
          date_of_birth: clientProfile.date_of_birth,
          gender: clientProfile.gender,
          marital_status: clientProfile.marital_status,
          occupation: clientProfile.occupation,
          income_group: clientProfile.income_group,
          dependants: clientProfile.dependants,
          phone: clientProfile.phone,
          email: clientProfile.email,
          area: clientProfile.area,
          risk_profile: clientProfile.risk_profile || 'moderate',
          aum: clientProfile.aum,
          sip_amount: clientProfile.sip_amount,
          term: clientProfile.term,
          health: clientProfile.health,
          pa: clientProfile.pa,
          swp_corpus: clientProfile.swp_corpus,
          pms_aif: clientProfile.pms_aif,
          las: clientProfile.las,
          li_premium: clientProfile.li_premium,
          ulips: clientProfile.ulips,
          updated_at: now,
          assigned_mfd_user_id: userId,
          user_id: userId,
        }

        if (existing) {
          // Helper to compare numeric values
          const numEqual = (a: any, b: any): boolean => {
            const valA = a == null ? null : Number(a)
            const valB = b == null ? null : Number(b)
            if (valA == null && valB == null) return true
            if (valA == null || valB == null) return false
            return Math.abs(valA - valB) <= 0.01
          }
          
          // Build update object with ONLY changed fields (preserve existing values)
          const updateData: any = {
            id: clientData.id,
            updated_at: now,
            assigned_mfd_user_id: existing.assigned_mfd_user_id || userId,
          }
          
          // Only update fields that actually changed AND are not null/empty
          if (existing.name !== clientData.name && clientData.name) updateData.name = clientData.name
          if (existing.client_creation_year !== clientData.client_creation_year && clientData.client_creation_year != null) updateData.client_creation_year = clientData.client_creation_year
          if (existing.source !== clientData.source && clientData.source != null) updateData.source = clientData.source
          if (existing.source_description !== clientData.source_description && clientData.source_description != null) updateData.source_description = clientData.source_description
          if (existing.notes !== clientData.notes && clientData.notes != null) updateData.notes = clientData.notes
          if (existing.date_of_birth !== clientData.date_of_birth && clientData.date_of_birth != null) {
            updateData.date_of_birth = clientData.date_of_birth
            const age = calculateAge(clientProfile.date_of_birth)
            updateData.age = age || existing.age || 0
          }
          if (existing.gender !== clientData.gender && clientData.gender != null) updateData.gender = clientData.gender
          if (existing.marital_status !== clientData.marital_status && clientData.marital_status != null) updateData.marital_status = clientData.marital_status
          if (existing.occupation !== clientData.occupation && clientData.occupation != null) updateData.occupation = clientData.occupation
          if (existing.income_group !== clientData.income_group && clientData.income_group != null) updateData.income_group = clientData.income_group
          if (existing.dependants !== clientData.dependants && clientData.dependants != null) updateData.dependants = clientData.dependants
          if (existing.phone !== clientData.phone && clientData.phone != null) updateData.phone = clientData.phone
          if (existing.email !== clientData.email && clientData.email != null) updateData.email = clientData.email
          if (existing.area !== clientData.area && clientData.area != null) updateData.area = clientData.area
          if (existing.risk_profile !== clientData.risk_profile && clientData.risk_profile != null) updateData.risk_profile = clientData.risk_profile
          
          // Numeric fields - only update if changed AND not null
          if (!numEqual(existing.aum, clientData.aum) && clientData.aum != null) updateData.aum = clientData.aum
          if (!numEqual(existing.sip_amount, clientData.sip_amount) && clientData.sip_amount != null) {
            updateData.sip_amount = clientData.sip_amount
            console.log(`🔄 Client ${clientData.id}: SIP changed from ${existing.sip_amount} → ${clientData.sip_amount}`)
          }
          if (!numEqual(existing.term, clientData.term) && clientData.term != null) updateData.term = clientData.term
          if (!numEqual(existing.health, clientData.health) && clientData.health != null) updateData.health = clientData.health
          if (!numEqual(existing.pa, clientData.pa) && clientData.pa != null) updateData.pa = clientData.pa
          if (!numEqual(existing.swp_corpus, clientData.swp_corpus) && clientData.swp_corpus != null) updateData.swp_corpus = clientData.swp_corpus
          if (!numEqual(existing.pms_aif, clientData.pms_aif) && clientData.pms_aif != null) updateData.pms_aif = clientData.pms_aif
          if (!numEqual(existing.las, clientData.las) && clientData.las != null) updateData.las = clientData.las
          if (!numEqual(existing.li_premium, clientData.li_premium) && clientData.li_premium != null) updateData.li_premium = clientData.li_premium
          if (!numEqual(existing.ulips, clientData.ulips) && clientData.ulips != null) updateData.ulips = clientData.ulips
          
          // Ensure age is set
          if (!updateData.age) {
            updateData.age = existing.age || calculateAge(clientProfile.date_of_birth) || 0
          }
          
          // Only add to update queue if there are actual changes
          const changedFields = Object.keys(updateData).filter(k => k !== 'id' && k !== 'updated_at' && k !== 'assigned_mfd_user_id')
          if (changedFields.length > 0) {
            toUpdate.push(updateData)
            console.log(`✅ Client ${clientData.id}: ${changedFields.length} fields changed (${changedFields.join(', ')})`)
          }
        } else {
          // New client - calculate age
          clientData.age = calculateAge(clientProfile.date_of_birth)
          clientData.created_at = now
          toInsert.push(clientData)
        }
      }

      console.log(`Batch operations: ${toUpdate.length} to update, ${toInsert.length} to insert`)

      // Batch update (process in chunks of 100)
      let updated = 0
      let created = 0
      let errors = 0

      const upsertChunkSize = 100
      // Use UPDATE instead of UPSERT to preserve unchanged fields
      for (let i = 0; i < toUpdate.length; i += upsertChunkSize) {
        const chunk = toUpdate.slice(i, i + upsertChunkSize)
        
        // Update each client individually to preserve unchanged fields
        for (const updateData of chunk) {
          const { id, ...fieldsToUpdate } = updateData
          const { error: updateError } = await supabaseAdmin
            .from('clients')
            .update(fieldsToUpdate)
            .eq('id', id)
            .eq('assigned_mfd_user_id', userId)
          
          if (updateError) {
            console.error(`Error updating client ${id}:`, updateError)
            errors++
          } else {
            updated++
          }
        }
        
        console.log(`✅ Processed chunk ${i}-${Math.min(i + upsertChunkSize, toUpdate.length)}: ${chunk.length} clients`)
      }

      // Batch insert (process in chunks of 100)
      for (let i = 0; i < toInsert.length; i += upsertChunkSize) {
        const chunk = toInsert.slice(i, i + upsertChunkSize)
        const { error: insertError } = await supabaseAdmin
          .from('clients')
          .insert(chunk)
        
        if (insertError) {
          console.error(`Error batch inserting clients (chunk ${i}-${Math.min(i + upsertChunkSize, toInsert.length)}):`, insertError)
          errors += chunk.length
        } else {
          created += chunk.length
          console.log(`✅ Created ${chunk.length} clients`)
        }
      }
      
      return new Response(
        JSON.stringify({
          message: 'Successfully synced Client Profile from Google Sheets',
          client_profile_read: clientProfiles.length,
          client_profile_updated: updated,
          client_profile_created: created,
          errors: errors,
        }),
        { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    } else if (module === 'nca') {
      // Read NCA sheet
      const range = `NCA!A2:R1000` // Skip header row, 18 columns (A-R)
      const url = `https://sheets.googleapis.com/v4/spreadsheets/${registry.sheet_id}/values/${range}`
      const response = await fetch(url, {
        headers: { 'Authorization': `Bearer ${accessToken}` },
      })
      
      if (!response.ok) {
        if (response.status === 400) {
          return new Response(
            JSON.stringify({ message: 'NCA sheet not found or empty', module: 'nca' }),
            { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
          )
        }
        throw new Error(`Failed to read NCA sheet: ${response.status}`)
      }
      
      const data = await response.json()
      const rows = data.values || []
      
      // Convert rows to NCA objects
      // Filter: require Sr No (col 0) OR Prospect Name (col 3) - don't require Date
      const ncaEntries = rows
        .filter(row => row && row.length > 0 && (row[0] || row[3]))
        .map((row) => {
          const [
            srNo,
            month,
            dateStr,
            prospectName,
            ageGroup,
            gender,
            maritalStatus,
            occupation,
            incomeGroup,
            dependants,
            contact,
            area,
            sourcedBy,
            source,
            sourceDescription,
            remarks,
            conversionDateStr,
            tatStr
          ] = row

          // Parse dates
          let date: Date | null = null
          if (dateStr) {
            try {
              date = new Date(dateStr)
              if (isNaN(date.getTime())) date = null
            } catch (e) {}
          }

          let conversionDate: Date | null = null
          if (conversionDateStr) {
            try {
              conversionDate = new Date(conversionDateStr)
              if (isNaN(conversionDate.getTime())) conversionDate = null
            } catch (e) {}
          }

          // Parse TAT (Turnaround Time)
          let turnaroundTime: number | null = null
          if (tatStr) {
            const tatMatch = tatStr.toString().match(/(\d+)/)
            if (tatMatch) {
              turnaroundTime = parseInt(tatMatch[1])
            }
          }

          // Use Sr No as ID if available, otherwise generate one
          const id = srNo?.trim() || `nca_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`

          return {
            id: id,
            client_id: null,  // NCA entries are prospects, not linked to clients yet
            date: date ? date.toISOString().split('T')[0] : null,
            amount: 0,
            month: month?.trim() || null,
            prospect_name: prospectName?.trim() || null,
            age_group: ageGroup?.trim() || null,
            gender: gender?.trim() || null,
            marital_status: maritalStatus?.trim() || null,
            occupation: occupation?.trim() || null,
            income_group: incomeGroup?.trim() || null,
            dependants: dependants ? parseInt(dependants) : null,
            contact: contact?.trim() || null,
            area: area?.trim() || null,
            sourced_by: sourcedBy?.trim() || null,
            source: source?.trim() || null,
            source_description: sourceDescription?.trim() || null,
            remark: remarks?.trim() || null,
            conversion_date: conversionDate ? conversionDate.toISOString().split('T')[0] : null,
            turnaround_time: turnaroundTime,
          }
        })
      
      let updated = 0
      let created = 0
      let errors = 0
      
      // Batch upsert NCA entries
      const chunkSize = 100
      for (let i = 0; i < ncaEntries.length; i += chunkSize) {
        const chunk = ncaEntries.slice(i, i + chunkSize)
        
        // Check which ones exist
        const ncaIds = chunk.map(n => n.id)
        const { data: existingNCA } = await supabaseAdmin
          .from('nca')
          .select('id')
          .in('id', ncaIds)
          .eq('assigned_mfd_user_id', userId)
        
        const existingIds = new Set((existingNCA || []).map(n => n.id))
        
        // Prepare upsert data - only include fields that exist in the nca table
        // NOTE: nca table does NOT have updated_at column
        // NOTE: client_id has FK constraint to clients - OMIT it for prospects
        const toUpsert = chunk.map(nca => ({
          id: nca.id,
          // client_id: OMITTED - has FK constraint, NCA are prospects not clients yet
          date: nca.date,
          amount: 0,
          month: nca.month,
          prospect_name: nca.prospect_name,
          age_group: nca.age_group,
          gender: nca.gender,
          marital_status: nca.marital_status,
          occupation: nca.occupation,
          income_group: nca.income_group,
          dependants: nca.dependants,
          contact: nca.contact,
          area: nca.area,
          sourced_by: nca.sourced_by,
          source: nca.source,
          source_description: nca.source_description,
          remark: nca.remark,
          conversion_date: nca.conversion_date,
          turnaround_time: nca.turnaround_time,
          assigned_mfd_user_id: userId,
        }))
        
        console.log(`📝 Upserting NCA chunk ${i}-${Math.min(i + chunkSize, ncaEntries.length)} (${toUpsert.length} entries)`)
        if (toUpsert.length > 0) {
          console.log('Sample NCA entry:', JSON.stringify(toUpsert[0], null, 2))
        }
        
        const { error: upsertError } = await supabaseAdmin
          .from('nca')
          .upsert(toUpsert, { onConflict: 'id' })
        
        if (upsertError) {
          console.error(`❌ Error upserting NCA chunk:`, upsertError.message, upsertError.details, upsertError.hint)
          errors += chunk.length
        } else {
          console.log(`✅ Successfully upserted NCA chunk`)
          // Count updates vs creates
          for (const item of chunk) {
            if (existingIds.has(item.id)) {
              updated++
            } else {
              created++
            }
          }
        }
      }
      
      return new Response(
        JSON.stringify({
          message: 'Successfully synced NCA from Google Sheets',
          nca_read: ncaEntries.length,
          nca_updated: updated,
          nca_created: created,
          errors: errors,
        }),
        { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }
    
    return new Response(
      JSON.stringify({
        message: 'Webhook received successfully',
        module: module,
      }),
      { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )

  } catch (error) {
    console.error('Error in sync_from_sheets_webhook:', error)
    return new Response(
      JSON.stringify({ error: 'Internal server error', details: error.message }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )
  }
})

