import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

interface GoogleServiceAccount {
  type: string
  project_id: string
  private_key_id: string
  private_key: string
  client_email: string
  client_id: string
  auth_uri: string
  token_uri: string
  auth_provider_x509_cert_url: string
  client_x509_cert_url: string
}

async function getAccessToken(serviceAccount: GoogleServiceAccount): Promise<string> {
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

  const header = {
    alg: 'RS256',
    typ: 'JWT',
  }

  const privateKeyPem = serviceAccount.private_key
    .replace(/-----BEGIN PRIVATE KEY-----/g, '')
    .replace(/-----END PRIVATE KEY-----/g, '')
    .replace(/\n/g, '')
    .replace(/\r/g, '')
    .trim()

  const privateKeyDer = Uint8Array.from(atob(privateKeyPem), c => c.charCodeAt(0))

  const key = await crypto.subtle.importKey(
    'pkcs8',
    privateKeyDer,
    {
      name: 'RSASSA-PKCS1-v1_5',
      hash: 'SHA-256',
    },
    false,
    ['sign']
  )

  const assertion = await jwt.create(header, claim, key)
  
  const tokenResponse = await fetch(serviceAccount.token_uri, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: assertion,
    }),
  })

  if (!tokenResponse.ok) {
    const errorText = await tokenResponse.text()
    throw new Error(`Failed to get access token: ${tokenResponse.status} ${errorText}`)
  }

  const tokenData = await tokenResponse.json()
  return tokenData.access_token
}

async function readGoogleSheet(
  sheetId: string,
  accessToken: string,
  sheetName: string = 'Client Profile'
): Promise<any[]> {
  const range = `${sheetName}!A2:Z1000` // Skip header row
  
  const url = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}/values/${range}`
  const response = await fetch(url, {
    headers: {
      'Authorization': `Bearer ${accessToken}`,
    },
  })

  if (!response.ok) {
    const errorText = await response.text()
    throw new Error(`Failed to read sheet: ${response.status} ${errorText}`)
  }

  const data = await response.json()
  const rows = data.values || []

  // Convert rows to client objects
  const clients = rows
    .filter(row => row && row.length > 0 && row[0]) // Filter out empty rows
    .map(row => {
      const [
        id,
        name,
        email,
        phone,
        age,
        area,
        source,
        aum,
        sipAmount,
        riskProfile,
        createdAt,
        updatedAt
      ] = row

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

  return clients
}

async function readNCASheet(
  sheetId: string,
  accessToken: string,
  sheetName: string = 'NCA'
): Promise<any[]> {
  const range = `${sheetName}!A2:R1000` // Skip header row, 18 columns (A-R)
  
  const url = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}/values/${range}`
  const response = await fetch(url, {
    headers: {
      'Authorization': `Bearer ${accessToken}`,
    },
  })

  if (!response.ok) {
    // If NCA sheet doesn't exist, return empty array
    if (response.status === 400) {
      console.log(`NCA sheet "${sheetName}" not found, returning empty array`)
      return []
    }
    const errorText = await response.text()
    throw new Error(`Failed to read NCA sheet: ${response.status} ${errorText}`)
  }

  const data = await response.json()
  const rows = data.values || []

  console.log(`Reading NCA sheet: found ${rows.length} rows`)
  if (rows.length > 0 && rows[0]) {
    console.log('First row sample:', rows[0])
  }
  
  // Convert rows to NCA objects
  const ncaEntries = rows
    .filter(row => row && row.length > 0 && row[2]) // Filter out empty rows (require Date column)
    .map((row, index) => {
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
        source, // Source of Data
        sourceDescription,
        remarks,
        conversionDateStr,
        tatStr
      ] = row

      // Parse dates
      let date: Date | null = null
      if (dateStr) {
        date = new Date(dateStr)
        if (isNaN(date.getTime())) {
          date = null
        }
      }
      
      let conversionDate: Date | null = null
      if (conversionDateStr) {
        conversionDate = new Date(conversionDateStr)
        if (isNaN(conversionDate.getTime())) {
          conversionDate = null
        }
      }

      // Parse TAT
      let turnaroundTime: number | null = null
      if (tatStr) {
        const tatMatch = tatStr.toString().match(/(\d+)\s*days?/i)
        if (tatMatch) {
          turnaroundTime = parseInt(tatMatch[1])
        }
      }

      // Use Sr No as stable identifier, or generate based on prospect name + date
      let id: string
      if (srNo) {
        id = srNo.toString().trim()
      } else if (prospectName && date) {
        id = `nca_${prospectName.toLowerCase().replace(/\s+/g, '_')}_${date.toISOString().split('T')[0]}`
      } else {
        id = `nca_${index}_${Date.now()}`
      }

      return {
        id: id,
        client_id: `prospect_${id}`, // Generate prospect client ID
        date: date || new Date(),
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
        source: source?.trim() || null, // Source of Data
        source_description: sourceDescription?.trim() || null,
        remark: remarks?.trim() || null,
        conversion_date: conversionDate?.toISOString() || null,
        turnaround_time: turnaroundTime,
      }
    })

  return ncaEntries
}

async function readClientProfileSheet(
  sheetId: string,
  accessToken: string,
  sheetName: string = 'Client Profile'
): Promise<any[]> {
  const range = `${sheetName}!A4:AD1000` // Skip rows 1-3 (section headings + header), start from row 4, 30 columns (A-AD)
  
  const url = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}/values/${range}`
  const response = await fetch(url, {
    headers: {
      'Authorization': `Bearer ${accessToken}`,
    },
  })

  if (!response.ok) {
    // If Client Profile sheet doesn't exist, return empty array
    if (response.status === 400) {
      console.log(`Client Profile sheet "${sheetName}" not found, returning empty array`)
      return []
    }
    const errorText = await response.text()
    throw new Error(`Failed to read Client Profile sheet: ${response.status} ${errorText}`)
  }

  const data = await response.json()
  const rows = data.values || []

  console.log(`Reading Client Profile sheet: found ${rows.length} rows`)
  if (rows.length > 0 && rows[0]) {
    console.log('First row sample:', rows[0])
  }
  
  // Convert rows to Client Profile objects
  const clientProfiles = rows
    .filter(row => row && row.length > 0 && row[0]) // Filter out empty rows (require ID column)
    .map((row) => {
      // Match exact column order: ID, Client Name, notes, Touchpoints, Client Creation Year, Source, Source Description,
      // Birthdate, Birthmonth, Gender, Marital Status, Occupation, Income Group, Dependants, Contact no., Email ID,
      // Area, Client Risk Profile, Goals Mapped, Total AUM of Client, SIP, Term, Health, PA, SWP Corpus, PMS, AIF, LAS, LI Premium (Savings Plan), ULIPs
      const [
        id,                    // 1. ID
        clientName,            // 2. Client Name
        notes,                 // 3. notes
        touchpoints,           // 4. Touchpoints
        clientCreationYear,    // 5. Client Creation Year
        source,                // 6. Source
        sourceDescription,     // 7. Source Description
        birthdateStr,          // 8. Birthdate
        birthmonth,            // 9. Birthmonth
        gender,                // 10. Gender
        maritalStatus,         // 11. Marital Status
        occupation,            // 12. Occupation
        incomeGroup,           // 13. Income Group
        dependants,            // 14. Dependants
        contactNo,             // 15. Contact no.
        emailId,               // 16. Email ID
        area,                  // 17. Area
        clientRiskProfile,     // 18. Client Risk Profile
        goalsMapped,           // 19. Goals Mapped
        totalAum,              // 20. Total AUM of Client
        sip,                   // 21. SIP
        term,                  // 22. Term
        health,                // 23. Health
        pa,                    // 24. PA
        swpCorpus,             // 25. SWP Corpus
        pms,                   // 26. PMS
        aif,                   // 27. AIF
        las,                   // 28. LAS
        liPremium,             // 29. LI Premium (Savings Plan)
        ulips                  // 30. ULIPs
      ] = row

      // Parse birthdate from string (format: YYYY-MM-DD)
      let dateOfBirth: Date | null = null
      if (birthdateStr) {
        try {
          dateOfBirth = new Date(birthdateStr)
          if (isNaN(dateOfBirth.getTime())) {
            dateOfBirth = null
          }
        } catch (e) {
          console.error('Error parsing birthdate:', birthdateStr, e)
        }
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
        aum: totalAum ? parseFloat(totalAum) : null,
        sip_amount: sip ? parseFloat(sip) : null,
        term: term ? parseFloat(term) : null,
        health: health ? parseFloat(health) : null,
        pa: pa ? parseFloat(pa) : null,
        swp_corpus: swpCorpus ? parseFloat(swpCorpus) : null,
        pms_aif: (pms ? parseFloat(pms) : null) || (aif ? parseFloat(aif) : null), // Combine PMS and AIF if both exist, or use whichever is available
        las: las ? parseFloat(las) : null,
        li_premium: liPremium ? parseFloat(liPremium) : null,
        ulips: ulips ? parseFloat(ulips) : null,
      }
    })

  return clientProfiles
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

    // Get MFD profile - handle multiple profiles by taking the first one
    const { data: mfdProfiles, error: mfdError } = await supabaseAdmin
      .from('mfds')
      .select('id')
      .eq('user_id', user.id)
      .order('created_at', { ascending: false })
      .limit(1)

    if (mfdError || !mfdProfiles || mfdProfiles.length === 0) {
      return new Response(
        JSON.stringify({ error: 'MFD profile not found', details: mfdError?.message }),
        { status: 404, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // If multiple profiles exist, use the most recent one
    const mfdProfile = mfdProfiles[0]
    const mfdId = mfdProfile.id

    // Get sheet registry - handle multiple registries by taking the first active one
    const { data: registries, error: registryError } = await supabaseAdmin
      .from('sheets_registry')
      .select('sheet_id')
      .eq('mfd_id', mfdId)
      .eq('is_active', true)
      .order('created_at', { ascending: false })
      .limit(1)

    if (registryError || !registries || registries.length === 0) {
      return new Response(
        JSON.stringify({ error: 'No active sheet registered for this MFD', details: registryError?.message }),
        { status: 404, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // If multiple registries exist, use the most recent one
    const registry = registries[0]

    // Get service account
    const serviceAccountJson = Deno.env.get('GOOGLE_SERVICE_ACCOUNT_KEY')
    if (!serviceAccountJson) {
      return new Response(
        JSON.stringify({ error: 'Service account credentials not configured' }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    const serviceAccount: GoogleServiceAccount = JSON.parse(serviceAccountJson)
    const accessToken = await getAccessToken(serviceAccount)

    // Parse request body to get module (store for error handling)
    let module = 'clients' // Default to clients for backward compatibility
    try {
      const body = await req.json().catch(() => ({}))
      module = body.module || 'clients'
    } catch (parseError) {
      console.warn('Could not parse request body, using default module:', parseError)
    }

    // Route based on module
    if (module === 'client_profile') {
      // Sync Client Profile from sheets - OPTIMIZED with batch operations
      const sheetClientProfiles = await readClientProfileSheet(registry.sheet_id, accessToken, 'Client Profile')
      console.log(`Read ${sheetClientProfiles.length} Client Profile entries from Google Sheet`)

      // Filter valid entries
      const validProfiles = sheetClientProfiles.filter(p => p.id && p.name)
      console.log(`Processing ${validProfiles.length} valid client profiles`)

      if (validProfiles.length === 0) {
        return new Response(
          JSON.stringify({
            message: 'No valid client profiles to sync',
            client_profile_read: sheetClientProfiles.length,
            client_profile_updated: 0,
            client_profile_created: 0,
            errors: 0,
            sheet_id: registry.sheet_id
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
          .eq('assigned_mfd_user_id', user.id)
        
        if (fetchError) {
          console.error(`Error fetching existing clients (chunk ${i}-${Math.min(i + chunkSize, clientIds.length)}):`, fetchError)
          // Continue with other chunks even if one fails
          continue
        }
        
        // Add to map
        if (chunkClients) {
          for (const client of chunkClients) {
            existingClientsMap.set(client.id, client)
          }
        }
      }
      
      // Use the map directly (no need to convert to array)
      const existingMap = existingClientsMap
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
        } catch {
          return 0
        }
      }

      // Prepare batch operations
      for (const clientProfile of validProfiles) {
        const existing = existingMap.get(clientProfile.id)
        
        if (existing) {
          // Check if changes exist (simplified check)
          const hasChanges = 
            existing.name !== clientProfile.name ||
            existing.client_creation_year !== clientProfile.client_creation_year ||
            existing.source !== clientProfile.source ||
            existing.source_description !== clientProfile.source_description ||
            existing.notes !== clientProfile.notes ||
            existing.date_of_birth !== clientProfile.date_of_birth ||
            existing.gender !== clientProfile.gender ||
            existing.marital_status !== clientProfile.marital_status ||
            existing.occupation !== clientProfile.occupation ||
            existing.income_group !== clientProfile.income_group ||
            existing.dependants !== clientProfile.dependants ||
            existing.phone !== clientProfile.phone ||
            existing.email !== clientProfile.email ||
            existing.area !== clientProfile.area ||
            existing.risk_profile !== clientProfile.risk_profile ||
            Math.abs((existing.aum || 0) - (clientProfile.aum || 0)) > 0.01 ||
            Math.abs((existing.sip_amount || 0) - (clientProfile.sip_amount || 0)) > 0.01 ||
            Math.abs((existing.term || 0) - (clientProfile.term || 0)) > 0.01 ||
            Math.abs((existing.health || 0) - (clientProfile.health || 0)) > 0.01 ||
            Math.abs((existing.pa || 0) - (clientProfile.pa || 0)) > 0.01 ||
            Math.abs((existing.swp_corpus || 0) - (clientProfile.swp_corpus || 0)) > 0.01 ||
            Math.abs((existing.pms_aif || 0) - (clientProfile.pms_aif || 0)) > 0.01 ||
            Math.abs((existing.las || 0) - (clientProfile.las || 0)) > 0.01 ||
            Math.abs((existing.li_premium || 0) - (clientProfile.li_premium || 0)) > 0.01 ||
            Math.abs((existing.ulips || 0) - (clientProfile.ulips || 0)) > 0.01

          if (hasChanges) {
            toUpdate.push({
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
              risk_profile: clientProfile.risk_profile,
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
              assigned_mfd_user_id: user.id,
            })
          }
        } else {
          // New client
          const age = calculateAge(clientProfile.date_of_birth)
          toInsert.push({
            id: clientProfile.id,
            name: clientProfile.name,
            age: age || 0,
            risk_profile: clientProfile.risk_profile || 'moderate',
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
            created_at: now,
            updated_at: now,
            user_id: user.id,
            assigned_mfd_user_id: user.id,
          })
        }
      }

      console.log(`Batch operations: ${toUpdate.length} to update, ${toInsert.length} to insert`)

      // Batch update (process in chunks of 100)
      let updated = 0
      let created = 0
      let errors = 0

      const upsertChunkSize = 100
      for (let i = 0; i < toUpdate.length; i += upsertChunkSize) {
        const chunk = toUpdate.slice(i, i + upsertChunkSize)
        const { error: updateError } = await supabaseAdmin
          .from('clients')
          .upsert(chunk, { onConflict: 'id' })
        
        if (updateError) {
          console.error(`Error batch updating clients (chunk ${i}-${Math.min(i + upsertChunkSize, toUpdate.length)}):`, updateError)
          errors += chunk.length
        } else {
          updated += chunk.length
        }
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
        }
      }

      return new Response(
        JSON.stringify({
          message: 'Successfully synced Client Profile from Google Sheets',
          client_profile_read: sheetClientProfiles.length,
          client_profile_updated: updated,
          client_profile_created: created,
          clients_updated: updated, // Also include for backward compatibility
          clients_created: created, // Also include for backward compatibility
          updated: updated, // Also include for backward compatibility
          created: created, // Also include for backward compatibility
          errors: errors,
          sheet_id: registry.sheet_id
        }),
        { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    } else if (module === 'nca') {
      // Sync NCA from sheets - OPTIMIZED with batch operations
      const sheetNCA = await readNCASheet(registry.sheet_id, accessToken, 'NCA')
      console.log(`Read ${sheetNCA.length} NCA entries from Google Sheet`)

      // Filter valid entries
      const validNCA = sheetNCA.filter(n => n.id && n.date)
      console.log(`Processing ${validNCA.length} valid NCA entries`)

      if (validNCA.length === 0) {
        return new Response(
          JSON.stringify({
            message: 'No valid NCA entries to sync',
            nca_read: sheetNCA.length,
            nca_updated: 0,
            nca_created: 0,
            errors: 0,
            sheet_id: registry.sheet_id
          }),
          { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }

      // Fetch all existing NCA entries for this user - CHUNKED to avoid URL length limits
      const ncaIds = validNCA.map(n => n.id)
      const existingNCAMap = new Map()
      
      // Process in chunks of 50 to avoid URL length limits
      const chunkSize = 50
      for (let i = 0; i < ncaIds.length; i += chunkSize) {
        const chunk = ncaIds.slice(i, i + chunkSize)
        const { data: chunkNCA, error: fetchError } = await supabaseAdmin
          .from('nca')
          .select('id, prospect_name, date')
          .in('id', chunk)
          .eq('assigned_mfd_user_id', user.id)
        
        if (fetchError) {
          console.error(`Error fetching existing NCA (chunk ${i}-${i + chunk.length}):`, fetchError)
          // Continue with other chunks even if one fails
          continue
        }
        
        // Add to map
        if (chunkNCA) {
          for (const nca of chunkNCA) {
            existingNCAMap.set(nca.id, nca)
          }
        }
      }
      
      const existingMap = existingNCAMap
      const toUpsert: any[] = []

      // Prepare batch upsert
      for (const nca of validNCA) {
        const existing = existingMap.get(nca.id)
        // Always upsert (upsert handles both insert and update)
        toUpsert.push({
          id: nca.id,
          client_id: nca.client_id,
          date: nca.date,
          amount: nca.amount || 0,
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
          assigned_mfd_user_id: user.id,
        })
      }

      console.log(`Batch upsert: ${toUpsert.length} NCA entries to sync`)

      // Batch upsert (process in chunks of 100)
      let ncaUpdated = 0
      let ncaCreated = 0
      let ncaErrors = 0

      const chunkSize = 100
      for (let i = 0; i < toUpsert.length; i += chunkSize) {
        const chunk = toUpsert.slice(i, i + chunkSize)
        const { data: result, error: upsertError } = await supabaseAdmin
          .from('nca')
          .upsert(chunk, { onConflict: 'id' })
          .select('id')
        
        if (upsertError) {
          console.error(`Error batch upserting NCA (chunk ${i}-${Math.min(i + chunkSize, toUpsert.length)}):`, upsertError)
          ncaErrors += chunk.length
        } else {
          // Count updates vs creates
          for (const item of chunk) {
            if (existingMap.has(item.id)) {
              ncaUpdated++
            } else {
              ncaCreated++
            }
          }
        }
      }

      return new Response(
        JSON.stringify({
          message: 'Successfully synced NCA from Google Sheets',
          nca_read: sheetNCA.length,
          nca_updated: ncaUpdated,
          nca_created: ncaCreated,
          errors: ncaErrors,
          sheet_id: registry.sheet_id
        }),
        { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Default: Sync Clients - OPTIMIZED with batch operations
    const sheetName = 'Client Profile'
    console.log(`Reading clients from "${sheetName}" sheet only`)

    // Read data from Google Sheet
    const sheetClients = await readGoogleSheet(registry.sheet_id, accessToken, sheetName)
    console.log(`Read ${sheetClients.length} clients from Google Sheet`)

    // Filter valid clients
    const validClients = sheetClients.filter(c => c.id && c.name)
    console.log(`Processing ${validClients.length} valid clients`)

    if (validClients.length === 0) {
      return new Response(
        JSON.stringify({
          message: 'No valid clients to sync',
          clients_read: sheetClients.length,
          clients_updated: 0,
          clients_created: 0,
          errors: 0,
          sheet_id: registry.sheet_id
        }),
        { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Fetch all existing clients for this user - CHUNKED to avoid URL length limits
    const clientIds = validClients.map(c => c.id)
    const existingClientsMap = new Map()
    
    // Process in chunks of 50 to avoid URL length limits
    const chunkSize = 50
    for (let i = 0; i < clientIds.length; i += chunkSize) {
      const chunk = clientIds.slice(i, i + chunkSize)
      const { data: chunkClients, error: fetchError } = await supabaseAdmin
        .from('clients')
        .select('id, name, email, phone, age, area, source, aum, sip_amount, risk_profile')
        .in('id', chunk)
        .eq('assigned_mfd_user_id', user.id)
      
      if (fetchError) {
        console.error(`Error fetching existing clients (chunk ${i}-${i + chunk.length}):`, fetchError)
        // Continue with other chunks even if one fails
        continue
      }
      
      // Add to map
      if (chunkClients) {
        for (const client of chunkClients) {
          existingClientsMap.set(client.id, client)
        }
      }
    }
    
    const existingMap = existingClientsMap
    const toUpsert: any[] = []
    const now = new Date().toISOString()

    // Prepare batch upsert (upsert handles both insert and update)
    for (const client of validClients) {
      const existing = existingMap.get(client.id)
      const hasChanges = !existing || 
        existing.name !== client.name ||
        existing.email !== client.email ||
        existing.phone !== client.phone ||
        existing.age !== client.age ||
        existing.area !== client.area ||
        existing.source !== client.source ||
        Math.abs((existing.aum || 0) - (client.aum || 0)) > 0.01 ||
        Math.abs((existing.sip_amount || 0) - (client.sip_amount || 0)) > 0.01 ||
        existing.risk_profile !== client.risk_profile

      if (hasChanges || !existing) {
        toUpsert.push({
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
          created_at: existing ? undefined : (client.created_at || now),
          updated_at: client.updated_at || now,
          user_id: user.id,
          assigned_mfd_user_id: user.id,
        })
      }
    }

    console.log(`Batch upsert: ${toUpsert.length} clients to sync`)

    // Batch upsert (process in chunks of 100)
    let updated = 0
    let created = 0
    let errors = 0

    const chunkSize = 100
    for (let i = 0; i < toUpsert.length; i += chunkSize) {
      const chunk = toUpsert.slice(i, i + chunkSize)
      const { data: result, error: upsertError } = await supabaseAdmin
        .from('clients')
        .upsert(chunk, { onConflict: 'id' })
        .select('id')
      
      if (upsertError) {
        console.error(`Error batch upserting clients (chunk ${i}-${Math.min(i + chunkSize, toUpsert.length)}):`, upsertError)
        errors += chunk.length
      } else {
        // Count updates vs creates based on whether they existed before
        for (const item of chunk) {
          if (existingMap.has(item.id)) {
            updated++
          } else {
            created++
          }
        }
      }
    }

    return new Response(
      JSON.stringify({
        message: 'Successfully synced from Google Sheets',
        clients_read: sheetClients.length,
        clients_updated: updated,
        clients_created: created,
        errors: errors,
        sheet_id: registry.sheet_id
      }),
      { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )

  } catch (error) {
    console.error('Error in sync_from_sheets:', error)
    console.error('Error stack:', error.stack)
    console.error('Error name:', error.name)
    
    // Provide more detailed error information
    const errorMessage = error.message || error.toString() || 'Unknown error'
    const errorDetails = {
      error: 'Internal server error',
      details: errorMessage,
      type: error.name || 'Error',
      message: errorMessage
    }
    
    return new Response(
      JSON.stringify(errorDetails),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )
  }
})
