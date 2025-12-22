import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type, x-mfd-token',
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

  // Parse PEM-formatted private key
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

  // Create JWT assertion
  const assertion = await jwt.create(header, claim, key)
  
  // Exchange JWT for OAuth 2.0 access token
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

async function ensureSheetExists(
  sheetId: string,
  accessToken: string,
  sheetName: string
): Promise<void> {
  try {
    // Get spreadsheet metadata
    const metadataUrl = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}`
    const metadataResponse = await fetch(metadataUrl, {
      headers: {
        'Authorization': `Bearer ${accessToken}`,
      },
    })
    
    if (!metadataResponse.ok) {
      throw new Error(`Failed to get spreadsheet metadata: ${metadataResponse.status}`)
    }
    
    const metadata = await metadataResponse.json()
    const existingSheets = metadata.sheets || []
    const sheetExists = existingSheets.some((s: any) => s.properties.title === sheetName)
    
    if (!sheetExists) {
      // Create the sheet
      console.log(`Creating new sheet tab: "${sheetName}"`)
      const batchUpdateUrl = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}:batchUpdate`
      const batchUpdateResponse = await fetch(batchUpdateUrl, {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${accessToken}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          requests: [{
            addSheet: {
              properties: {
                title: sheetName,
              },
            },
          }],
        }),
      })
      
      if (!batchUpdateResponse.ok) {
        const errorText = await batchUpdateResponse.text()
        throw new Error(`Failed to create sheet: ${batchUpdateResponse.status} ${errorText}`)
      }
      
      console.log(`✅ Successfully created sheet tab: "${sheetName}"`)
    }
  } catch (e) {
    console.error(`Error ensuring sheet exists: ${e}`)
    throw e
  }
}

async function updateGoogleSheet(
  sheetId: string,
  accessToken: string,
  data: any[],
  sheetName: string // REQUIRED - must be explicitly specified, no default
): Promise<void> {
  // Ensure sheet exists
  await ensureSheetExists(sheetId, accessToken, sheetName)
  
  // Calculate dynamic range based on data size
  const totalRows = data.length + 1 // +1 for header
  const rangeEndRow = Math.max(totalRows + 10, 1000) // At least 1000 rows, or more if needed
  const range = `${sheetName}!A1:Z${rangeEndRow}`
  
  console.log(`Updating sheet "${sheetName}" with ${data.length} rows (using range ${range})`)
  
  // Clear existing data
  const clearUrl = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}/values/${range}:clear`
  const clearResponse = await fetch(clearUrl, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
  })

  if (!clearResponse.ok) {
    // Don't fallback to different sheets - this causes data to go to wrong places
    // If clearing fails, throw an error instead
    const errorText = await clearResponse.text()
    console.error(`Failed to clear sheet "${sheetName}": ${clearResponse.status} ${errorText}`)
    throw new Error(`Failed to clear sheet "${sheetName}": ${clearResponse.status} ${errorText}`)
  }

  // Write headers
  const headers = [
    'ID', 'Name', 'Email', 'Phone', 'Age', 'Area', 'Source', 
    'AUM', 'SIP Amount', 'Risk Profile', 'Created At', 'Updated At'
  ]

  // Convert data to rows with proper date formatting
  const rows = data.map(client => [
    client.id || '',
    client.name || '',
    client.email || '',
    client.phone || '',
    client.age?.toString() || '',
    client.area || '',
    client.source || '',
    client.aum?.toString() || '',
    client.sip_amount?.toString() || '',
    client.risk_profile || '',
    client.created_at ? new Date(client.created_at).toLocaleString() : '',
    client.updated_at ? new Date(client.updated_at).toLocaleString() : '',
  ])

  const values = [headers, ...rows]

  console.log(`Writing ${values.length} rows to sheet (${rows.length} data rows + 1 header row)`)

  // Calculate the exact range for writing (only the rows we need)
  const writeRange = `${sheetName}!A1:Z${values.length}`
  console.log(`Writing to range: ${writeRange}`)

  // Write data to sheet
  const updateUrl = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}/values/${writeRange}?valueInputOption=RAW`
  const response = await fetch(updateUrl, {
    method: 'PUT',
    headers: {
      'Authorization': `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ values }),
  })

  if (!response.ok) {
    const error = await response.text()
    console.error('Failed to update sheet:', error)
    throw new Error(`Failed to update sheet: ${error}`)
  }

  console.log(`Successfully wrote ${rows.length} client rows to sheet`)
}

async function updateClientProfileSheet(
  sheetId: string,
  accessToken: string,
  data: any[],
  sheetName: string = 'Client Profile'
): Promise<void> {
  // Ensure sheet exists
  await ensureSheetExists(sheetId, accessToken, sheetName)
  
  const dataStartRow = 4 // Data starts from row 4 (rows 1-3 are headers)
  
  console.log(`🔄 Updating Client Profile sheet "${sheetName}" with ${data.length} entries (maintaining alphabetical order and positions)`)
  
  // FIRST: Read current sheet to get existing client positions
  const readRange = `${sheetName}!A${dataStartRow}:AD1000`
  const readUrl = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}/values/${readRange}`
  const readResponse = await fetch(readUrl, {
    headers: { 'Authorization': `Bearer ${accessToken}` },
  })
  
  const existingSheetData: Map<string, number> = new Map() // clientId -> row number
  if (readResponse.ok) {
    const readData = await readResponse.json()
    const existingRows = readData.values || []
    existingRows.forEach((row: any[], index: number) => {
      if (row && row[0]) { // row[0] is the ID
        const clientId = row[0].toString().trim()
        existingSheetData.set(clientId, dataStartRow + index)
      }
    })
    console.log(`📖 Read ${existingSheetData.size} existing clients from sheet`)
  }

  // Helper function to format date
  const formatDate = (dateStr: string | null | undefined): string => {
    if (!dateStr) return ''
    try {
      const date = new Date(dateStr)
      if (isNaN(date.getTime())) return ''
      const year = date.getFullYear()
      const month = String(date.getMonth() + 1).padStart(2, '0')
      const day = String(date.getDate()).padStart(2, '0')
      return `${year}-${month}-${day}`
    } catch (e) {
      return ''
    }
  }

  // Helper function to get month name
  const getMonthName = (dateStr: string | null | undefined): string => {
    if (!dateStr) return ''
    try {
      const date = new Date(dateStr)
      if (isNaN(date.getTime())) return ''
      const monthNames = ['January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December']
      return monthNames[date.getMonth()]
    } catch (e) {
      return ''
    }
  }

  // Exact column order as specified by user (matching row 3 headers)
  // ID, Client Name, notes, Touchpoints, Client Creation Year, Source, Source Description,
  // Birthdate, Birthmonth, Gender, Marital Status, Occupation, Income Group, Dependants,
  // Contact no., Email ID, Area, Client Risk Profile, Goals Mapped, Total AUM of Client,
  // SIP, Term, Health, PA, SWP Corpus, PMS, AIF, LAS, LI Premium (Savings Plan), ULIPs

  // Sort data alphabetically by name (case-insensitive) FIRST
  const sortedData = [...data].sort((a, b) => {
    const nameA = (a.name || '').toLowerCase().trim()
    const nameB = (b.name || '').toLowerCase().trim()
    return nameA.localeCompare(nameB)
  })
  console.log(`📊 Sorted ${sortedData.length} clients alphabetically by name`)
  
  // Helper function to convert client to row data
  const clientToRow = (client: any): any[] => {
    const birthdate = client.date_of_birth ? formatDate(client.date_of_birth) : ''
    const birthmonth = client.date_of_birth ? getMonthName(client.date_of_birth) : ''
    const touchpointsCount = typeof client.touchpoints === 'number' ? client.touchpoints : (client.touchpoints?.length || 0)
    const goalsCount = typeof client.goals === 'number' ? client.goals : (client.goals?.length || 0)
    
    return [
      client.id || '', // 1. ID
      client.name || '', // 2. Client Name
      client.notes || '', // 3. notes
      touchpointsCount.toString(), // 4. Touchpoints
      client.client_creation_year?.toString() || '', // 5. Client Creation Year
      client.source || '', // 6. Source
      client.source_description || '', // 7. Source Description
      birthdate, // 8. Birthdate
      birthmonth, // 9. Birthmonth
      client.gender || '', // 10. Gender
      client.marital_status || '', // 11. Marital Status
      client.occupation || '', // 12. Occupation
      client.income_group || '', // 13. Income Group
      client.dependants?.toString() || '', // 14. Dependants
      client.phone || '', // 15. Contact no.
      client.email || '', // 16. Email ID
      client.area || '', // 17. Area
      client.risk_profile || '', // 18. Client Risk Profile
      goalsCount.toString(), // 19. Goals Mapped
      client.aum?.toString() || '', // 20. Total AUM of Client
      client.sip_amount?.toString() || '', // 21. SIP
      client.term?.toString() || '', // 22. Term
      client.health?.toString() || '', // 23. Health
      client.pa?.toString() || '', // 24. PA
      client.swp_corpus?.toString() || '', // 25. SWP Corpus
      client.pms_aif?.toString() || '', // 26. PMS
      '', // 27. AIF
      client.las?.toString() || '', // 28. LAS
      client.li_premium?.toString() || '', // 29. LI Premium
      client.ulips?.toString() || '', // 30. ULIPs
    ]
  }
  
  // Get sheet ID for batch updates
  const sheetIdNum = await getSheetId(sheetId, accessToken, sheetName)
  
  // Build batch update requests: update existing rows in place, insert new ones
  const requests: any[] = []
  let currentRow = dataStartRow
  
  for (const client of sortedData) {
    const clientId = client.id?.toString().trim() || ''
    const existingRow = existingSheetData.get(clientId)
    const rowData = clientToRow(client)
    
    if (existingRow) {
      // Update existing row in place (maintains position)
      requests.push({
        updateCells: {
          range: {
            sheetId: sheetIdNum,
            startRowIndex: existingRow - 1, // 0-indexed
            endRowIndex: existingRow,
            startColumnIndex: 0,
            endColumnIndex: 30, // AD column
          },
          rows: [{
            values: rowData.map((val: any) => ({ userEnteredValue: { stringValue: String(val || '') } }))
          }],
          fields: 'userEnteredValue'
        }
      })
      console.log(`📝 Updating client ${clientId} at row ${existingRow} (maintaining position)`)
    } else {
      // New client - insert in alphabetical position
      requests.push({
        insertDimension: {
          range: {
            sheetId: sheetIdNum,
            dimension: 'ROWS',
            startIndex: currentRow - 1,
            endIndex: currentRow
          }
        }
      })
      requests.push({
        updateCells: {
          range: {
            sheetId: sheetIdNum,
            startRowIndex: currentRow - 1,
            endRowIndex: currentRow,
            startColumnIndex: 0,
            endColumnIndex: 30,
          },
          rows: [{
            values: rowData.map((val: any) => ({ userEnteredValue: { stringValue: String(val || '') } }))
          }],
          fields: 'userEnteredValue'
        }
      })
      console.log(`➕ Inserting new client ${clientId} at row ${currentRow}`)
      currentRow++
    }
  }
  
  // Execute batch update
  if (requests.length > 0) {
    const batchUrl = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}:batchUpdate`
    const batchResponse = await fetch(batchUrl, {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${accessToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ requests }),
    })
    
    if (!batchResponse.ok) {
      const error = await batchResponse.text()
      console.error('Failed to batch update Client Profile sheet:', error)
      // Fallback to simple write if batch update fails
      console.log('⚠️ Falling back to simple write method (alphabetical order)...')
      const allRows = sortedData.map(clientToRow)
      await simpleWriteMethod(sheetId, accessToken, sheetName, allRows, dataStartRow)
    } else {
      console.log(`✅ Successfully updated ${requests.length} operations in Client Profile sheet (positions maintained, alphabetical order)`)
    }
  } else {
    console.log('ℹ️ No changes to sync')
  }
}

// Helper to get sheet ID by name
async function getSheetId(spreadsheetId: string, accessToken: string, sheetName: string): Promise<number> {
  const metadataUrl = `https://sheets.googleapis.com/v4/spreadsheets/${spreadsheetId}`
  const response = await fetch(metadataUrl, {
    headers: { 'Authorization': `Bearer ${accessToken}` },
  })
  if (!response.ok) throw new Error('Failed to get sheet metadata')
  const data = await response.json()
  const sheet = data.sheets?.find((s: any) => s.properties.title === sheetName)
  return sheet?.properties.sheetId || 0
}

// Fallback: Simple write method (clears and writes, maintains alphabetical order)
async function simpleWriteMethod(
  sheetId: string,
  accessToken: string,
  sheetName: string,
  rows: any[][],
  dataStartRow: number
): Promise<void> {
  const rangeEndRow = Math.max(dataStartRow + rows.length + 10, 1000)
  const dataRange = `${sheetName}!A${dataStartRow}:AD${rangeEndRow}`
  
  // Clear existing data
  const clearUrl = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}/values/${dataRange}:clear`
  const clearResponse = await fetch(clearUrl, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
  })
  
  if (!clearResponse.ok) {
    console.error('Failed to clear sheet:', await clearResponse.text())
  }
  
  // Write sorted data
  const writeRange = `${sheetName}!A${dataStartRow}:AD${dataStartRow + rows.length - 1}`
  const writeUrl = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}/values/${writeRange}?valueInputOption=RAW`
  const response = await fetch(writeUrl, {
    method: 'PUT',
    headers: {
      'Authorization': `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ values: rows }),
  })
  
  if (!response.ok) {
    const error = await response.text()
    throw new Error(`Failed to write Client Profile sheet: ${response.status} ${error}`)
  }
  
  console.log(`✅ Successfully wrote ${rows.length} Client Profile rows (alphabetical order)`)
}

async function updateNCASheet(
  sheetId: string,
  accessToken: string,
  data: any[],
  sheetName: string = 'NCA'
): Promise<void> {
  // Ensure sheet exists
  await ensureSheetExists(sheetId, accessToken, sheetName)
  
  // Calculate dynamic range based on data size
  const totalRows = data.length + 1 // +1 for header
  const rangeEndRow = Math.max(totalRows + 10, 1000)
  const range = `${sheetName}!A1:R${rangeEndRow}`
  
  console.log(`Updating NCA sheet "${sheetName}" with ${data.length} entries (using range ${range})`)
  
  // Clear existing data
  const clearUrl = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}/values/${range}:clear`
  const clearResponse = await fetch(clearUrl, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
  })

  if (!clearResponse.ok) {
    const errorText = await clearResponse.text()
    throw new Error(`Failed to clear NCA sheet: ${clearResponse.status} ${errorText}`)
  }

  // NCA headers matching the user's specification
  const headers = [
    'Sr No',
    'Month',
    'Date',
    'Prospect Name',
    'Age Group',
    'Gender',
    'Marital Status',
    'Occupation',
    'Income Group',
    'Dependants',
    'Contact No',
    'Area',
    'Sourced By',
    'Source of Data',
    'Source Description',
    'Remarks',
    'Conversion Date',
    'Turn Around Time (TAT)'
  ]

  // Helper function to format date (works in Deno/Edge Functions)
  const formatDate = (dateStr: string | null | undefined): string => {
    if (!dateStr) return ''
    try {
      const date = new Date(dateStr)
      if (isNaN(date.getTime())) return ''
      // Format as YYYY-MM-DD for consistency
      const year = date.getFullYear()
      const month = String(date.getMonth() + 1).padStart(2, '0')
      const day = String(date.getDate()).padStart(2, '0')
      return `${year}-${month}-${day}`
    } catch (e) {
      console.error('Error formatting date:', dateStr, e)
      return ''
    }
  }

  // Convert NCA data to rows
  const rows = data.map((nca, index) => {
    const date = nca.date ? formatDate(nca.date) : ''
    const srNo = nca.id || (index + 1).toString() // Use NCA ID as Sr No for matching
    const conversionDate = nca.conversion_date ? formatDate(nca.conversion_date) : ''
    
    // Calculate TAT
    let tat = ''
    if (nca.turnaround_time != null) {
      tat = `${nca.turnaround_time} days`
    } else if (nca.date && nca.conversion_date) {
      try {
        const date1 = new Date(nca.date)
        const date2 = new Date(nca.conversion_date)
        if (!isNaN(date1.getTime()) && !isNaN(date2.getTime())) {
          const days = Math.floor((date2.getTime() - date1.getTime()) / (1000 * 60 * 60 * 24))
          tat = days > 0 ? `${days} days` : ''
        }
      } catch (e) {
        console.error('Error calculating TAT:', e)
      }
    }
    
    return [
      srNo, // Sr No (use NCA ID for matching during pull sync)
      nca.month || '',
      date,
      nca.prospect_name || '',
      nca.age_group || '',
      nca.gender || '',
      nca.marital_status || '',
      nca.occupation || '',
      nca.income_group || '',
      nca.dependants?.toString() || '',
      nca.contact || '',
      nca.area || '',
      nca.sourced_by || '',
      nca.source || '', // Source of Data
      nca.source_description || '',
      nca.remark || '',
      conversionDate,
      tat,
    ]
  })

  const values = [headers, ...rows]

  console.log(`Writing ${values.length} rows to NCA sheet (${rows.length} data rows + 1 header row)`)
  
  // Log sample row for debugging
  if (rows.length > 0) {
    console.log('Sample row data:', JSON.stringify(rows[0], null, 2))
  }
  
  if (rows.length === 0) {
    console.warn('⚠️ No data rows to write - only headers will be written')
  }

  // Calculate the exact range for writing
  const writeRange = `${sheetName}!A1:R${values.length}`
  console.log(`Writing to range: ${writeRange}`)
  console.log(`Sheet ID: ${sheetId}, Sheet Name: ${sheetName}`)

  // Write data to sheet
  const updateUrl = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}/values/${writeRange}?valueInputOption=RAW`
  const response = await fetch(updateUrl, {
    method: 'PUT',
    headers: {
      'Authorization': `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ values }),
  })

  if (!response.ok) {
    const error = await response.text()
    console.error('Failed to update NCA sheet:', error)
    console.error('Response status:', response.status)
    console.error('Response headers:', Object.fromEntries(response.headers.entries()))
    throw new Error(`Failed to update NCA sheet: ${response.status} ${error}`)
  }

  const responseData = await response.json()
  console.log('Google Sheets API response:', JSON.stringify(responseData, null, 2))
  console.log(`✅ Successfully wrote ${rows.length} NCA rows to sheet "${sheetName}"`)
  
  // Verify the write by reading back
  try {
    const verifyUrl = `https://sheets.googleapis.com/v4/spreadsheets/${sheetId}/values/${sheetName}!A1:R${Math.min(values.length, 5)}`
    const verifyResponse = await fetch(verifyUrl, {
      headers: {
        'Authorization': `Bearer ${accessToken}`,
      },
    })
    if (verifyResponse.ok) {
      const verifyData = await verifyResponse.json()
      console.log('Verification - First few rows:', JSON.stringify(verifyData.values, null, 2))
    }
  } catch (verifyError) {
    console.warn('Could not verify write (non-critical):', verifyError)
  }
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
    // Get authorization header first
    const authHeader = req.headers.get('authorization') || req.headers.get('Authorization')
    
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: 'Missing authorization header' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Extract token from Bearer header
    const token = authHeader.replace('Bearer ', '')
    
    if (!token) {
      return new Response(
        JSON.stringify({ error: 'Invalid token format' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Parse request body to get module
    const body = await req.json().catch(() => ({}))
    const module = body.module || 'clients' // Default to clients for backward compatibility

    // Create admin client
    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    // Try to verify user token
    let user: any = null
    let authError: any = null
    
    const getUserResult = await supabaseAdmin.auth.getUser(token)
    user = getUserResult.data?.user
    authError = getUserResult.error

    // If getUser fails, try manual JWT decode as fallback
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
      console.error('Auth verification failed:', {
        error: authError?.message,
        errorStatus: authError?.status,
        tokenLength: token.length
      })
      return new Response(
        JSON.stringify({ 
          error: 'Invalid authentication', 
          details: authError?.message || 'User not found'
        }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Get MFD profile - try user_id first, then email as fallback
    let mfdProfiles: any[] | null = null
    
    // First try: Find by user_id
    const { data: mfdByUserId } = await supabaseAdmin
      .from('mfds')
      .select('id, email')
      .eq('user_id', user.id)
      .order('created_at', { ascending: false })
      .limit(1)
    
    if (mfdByUserId && mfdByUserId.length > 0) {
      mfdProfiles = mfdByUserId
      console.log(`✅ Found MFD by user_id: ${user.id}`)
    } else {
      // Fallback: Try by email
      console.log(`⚠️ MFD not found by user_id, trying email: ${user.email}`)
      const { data: mfdByEmail } = await supabaseAdmin
        .from('mfds')
        .select('id, email')
        .eq('email', user.email || '')
        .order('created_at', { ascending: false })
        .limit(1)
      
      if (mfdByEmail && mfdByEmail.length > 0) {
        mfdProfiles = mfdByEmail
        console.log(`✅ Found MFD by email: ${user.email}`)
      }
    }

    if (!mfdProfiles || mfdProfiles.length === 0) {
      return new Response(
        JSON.stringify({ error: 'MFD profile not found', user_id: user.id, email: user.email }),
        { status: 404, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // If multiple profiles exist, use the most recent one
    const mfdProfile = mfdProfiles[0]
    const mfdId = mfdProfile.id
    console.log(`📋 Using MFD ID: ${mfdId}`)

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

    // Route based on module
    if (module === 'client_profile') {
      // Sync Client Profile data with all fields
      const { data: clients, error: clientsError } = await supabaseAdmin
        .from('clients')
        .select('*')
        .eq('assigned_mfd_user_id', user.id)
        .order('name', { ascending: true }) // Sort alphabetically by name

      if (clientsError) {
        return new Response(
          JSON.stringify({ error: 'Failed to fetch clients', details: clientsError.message }),
          { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }

      // Get touchpoints and goals counts for each client
      const clientsWithCounts = await Promise.all((clients || []).map(async (client) => {
        // Get touchpoints count
        const { count: touchpointsCount } = await supabaseAdmin
          .from('touchpoints')
          .select('*', { count: 'exact', head: true })
          .eq('client_id', client.id)
        
        // Get goals count
        const { count: goalsCount } = await supabaseAdmin
          .from('goals')
          .select('*', { count: 'exact', head: true })
          .eq('client_id', client.id)
        
        return {
          ...client,
          touchpoints: touchpointsCount || 0,
          goals: goalsCount || 0,
        }
      }))

      const clientCount = clientsWithCounts?.length || 0
      console.log(`Found ${clientCount} clients for Client Profile sync (user.id: ${user.id})`)

      if (clientCount === 0) {
        return new Response(
          JSON.stringify({
            message: 'No clients found to sync',
            client_profile_count: 0,
            sheet_id: registry.sheet_id,
            sheet_name: 'Client Profile',
            warning: 'No clients found for this user'
          }),
          { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }

      // Sort clients alphabetically by name (case-insensitive)
      const sortedClients = [...clientsWithCounts].sort((a, b) => {
        const nameA = (a.name || '').toLowerCase().trim()
        const nameB = (b.name || '').toLowerCase().trim()
        return nameA.localeCompare(nameB)
      })
      console.log(`📊 Sorted ${sortedClients.length} clients alphabetically by name`)
      
      // Update Client Profile sheet
      try {
        await updateClientProfileSheet(registry.sheet_id, accessToken, sortedClients, 'Client Profile')
        console.log('✅ Successfully updated Client Profile sheet')
      } catch (updateError) {
        console.error('❌ Error updating Client Profile sheet:', updateError)
        return new Response(
          JSON.stringify({ 
            error: 'Failed to update Client Profile sheet', 
            details: updateError.message,
            client_profile_count: clientsWithCounts?.length || 0
          }),
          { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }

      // Update last_synced_at
      await supabaseAdmin
        .from('sheets_registry')
        .update({ last_synced_at: new Date().toISOString() })
        .eq('mfd_id', mfdId)
        .eq('sheet_id', registry.sheet_id)

      return new Response(
        JSON.stringify({
          message: 'Successfully synced Client Profile to Google Sheets',
          client_profile_count: clientsWithCounts?.length || 0,
          sheet_id: registry.sheet_id,
          sheet_name: 'Client Profile'
        }),
        { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    } else if (module === 'nca') {
      // Sync NCA data - try multiple approaches to find NCA entries
      let ncaEntries: any[] | null = null
      let ncaError: any = null
      
      // First try: assigned_mfd_user_id = user.id
      console.log(`📋 Fetching NCA entries for user.id: ${user.id}`)
      const { data: ncaByUserId, error: errorByUserId } = await supabaseAdmin
        .from('nca')
        .select('*')
        .eq('assigned_mfd_user_id', user.id)
        .order('date', { ascending: false })
      
      if (!errorByUserId && ncaByUserId && ncaByUserId.length > 0) {
        ncaEntries = ncaByUserId
        console.log(`✅ Found ${ncaEntries.length} NCA entries by assigned_mfd_user_id`)
      } else {
        // Fallback: Try user_id column
        console.log(`⚠️ No NCA by assigned_mfd_user_id, trying user_id...`)
        const { data: ncaByUserIdCol, error: errorByUserIdCol } = await supabaseAdmin
          .from('nca')
          .select('*')
          .eq('user_id', user.id)
          .order('date', { ascending: false })
        
        if (!errorByUserIdCol && ncaByUserIdCol && ncaByUserIdCol.length > 0) {
          ncaEntries = ncaByUserIdCol
          console.log(`✅ Found ${ncaEntries.length} NCA entries by user_id`)
        } else {
          // Last fallback: Try mfd_id
          console.log(`⚠️ No NCA by user_id, trying mfd_id: ${mfdId}...`)
          const { data: ncaByMfdId, error: errorByMfdId } = await supabaseAdmin
            .from('nca')
            .select('*')
            .eq('mfd_id', mfdId)
            .order('date', { ascending: false })
          
          if (!errorByMfdId && ncaByMfdId && ncaByMfdId.length > 0) {
            ncaEntries = ncaByMfdId
            console.log(`✅ Found ${ncaEntries.length} NCA entries by mfd_id`)
          } else {
            ncaError = errorByUserId || errorByUserIdCol || errorByMfdId
          }
        }
      }

      if (ncaError) {
        return new Response(
          JSON.stringify({ error: 'Failed to fetch NCA entries', details: ncaError.message }),
          { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }

      const ncaCount = ncaEntries?.length || 0
      console.log(`Found ${ncaCount} NCA entries total`)
      
      // Log first NCA entry for debugging
      if (ncaEntries && ncaEntries.length > 0) {
        console.log('Sample NCA entry:', JSON.stringify(ncaEntries[0], null, 2))
      } else {
        console.log('⚠️ No NCA entries found to sync after all fallbacks')
        
        // Still return success but with 0 count
        return new Response(
          JSON.stringify({
            message: 'No NCA entries found to sync',
            nca_count: 0,
            sheet_id: registry.sheet_id,
            sheet_name: 'NCA',
            warning: 'No NCA entries found for this user'
          }),
          { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }

      // Update NCA sheet with error handling
      try {
        await updateNCASheet(registry.sheet_id, accessToken, ncaEntries || [], 'NCA')
        console.log('✅ Successfully updated NCA sheet')
      } catch (updateError) {
        console.error('❌ Error updating NCA sheet:', updateError)
        return new Response(
          JSON.stringify({ 
            error: 'Failed to update NCA sheet', 
            details: updateError.message,
            nca_count: ncaEntries?.length || 0
          }),
          { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }

      // Update last_synced_at
      await supabaseAdmin
        .from('sheets_registry')
        .update({ last_synced_at: new Date().toISOString() })
        .eq('mfd_id', mfdId)
        .eq('sheet_id', registry.sheet_id)

      return new Response(
        JSON.stringify({
          message: 'Successfully synced NCA to Google Sheets',
          nca_count: ncaEntries?.length || 0,
          sheet_id: registry.sheet_id,
          sheet_name: 'NCA'
        }),
        { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    } else {
      // Sync Clients data (default) - DEPRECATED: Use 'client_profile' module instead
      // This is kept for backward compatibility but should use client_profile module
      console.warn('⚠️ Using deprecated "clients" sync (default). Consider using "client_profile" module instead.')
      
      const { data: clientsByAssignment, error: assignmentError } = await supabaseAdmin
        .from('clients')
        .select('*')
        .eq('assigned_mfd_user_id', user.id)
        .order('created_at', { ascending: false })

      const { data: clientsByUser, error: userError } = await supabaseAdmin
        .from('clients')
        .select('*')
        .eq('user_id', user.id)
        .order('created_at', { ascending: false })

      const allClients = [...(clientsByAssignment || []), ...(clientsByUser || [])]
      const uniqueClients = Array.from(
        new Map(allClients.map(client => [client.id, client])).values()
      )

      console.log(`Found ${uniqueClients.length} clients for MFD user`)

      // CRITICAL: Always use 'Client Profile' sheet - NEVER sync to NCA or any other sheet
      const sheetName = 'Client Profile'
      console.log(`⚠️ DEPRECATED: Syncing clients to "${sheetName}" sheet (use client_profile module instead)`)
      console.log(`✅ Ensuring we're writing to "${sheetName}" and NOT to NCA sheet`)

      // Ensure Client Profile sheet exists
      await ensureSheetExists(registry.sheet_id, accessToken, sheetName)

      // CRITICAL: Use updateClientProfileSheet instead of updateGoogleSheet to ensure correct format
      // This prevents any possibility of writing to wrong sheet
      await updateClientProfileSheet(registry.sheet_id, accessToken, uniqueClients, sheetName)

      // Update last_synced_at
      await supabaseAdmin
        .from('sheets_registry')
        .update({ last_synced_at: new Date().toISOString() })
        .eq('mfd_id', mfdId)
        .eq('sheet_id', registry.sheet_id)

      return new Response(
        JSON.stringify({
          message: 'Successfully synced to Google Sheets',
          clients_count: uniqueClients?.length || 0,
          sheet_id: registry.sheet_id,
          sheet_name: sheetName
        }),
        { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

  } catch (error) {
    console.error('Error in sync_to_sheets:', error)
    return new Response(
      JSON.stringify({ error: 'Internal server error', details: error.message }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )
  }
})
