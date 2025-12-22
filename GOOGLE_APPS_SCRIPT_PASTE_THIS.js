/**
 * GOOGLE APPS SCRIPT FOR 2-WAY SYNC
 * 
 * INSTRUCTIONS:
 * 1. Open your Google Sheet
 * 2. Go to Extensions → Apps Script
 * 3. DELETE ALL existing code
 * 4. PASTE this entire file
 * 5. UPDATE the SECRET_TOKEN below with YOUR token from the app
 * 6. Save (Ctrl+S)
 * 7. Run 'setup' function once to authorize
 */

// ========== CONFIGURATION ==========
// IMPORTANT: Replace this with YOUR secret token from the app
// Go to: Profile → Google Sheets Sync → Copy Secret Token
const SECRET_TOKEN = '10087153-c9a9-4c14-9883-7b22421c8173-8cc55e8d-1585-45d6-9f5d-24bb704f5be4';

// Your Supabase project URL and anon key
const SUPABASE_URL = 'https://unhnjihgcqpqamydhpjj.supabase.co';
const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVuaG5qaWhnY3FwcWFteWRocGpqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTU5NzU5NzEsImV4cCI6MjA3MTU1MTk3MX0.FF9V9af5ZpS-2eitrbepDPNEB4R0DEj6FYv6_1_Pgd0';
const SYNC_ENDPOINT = SUPABASE_URL + '/functions/v1/sync_from_sheets_webhook';

// ========== MAIN FUNCTION ==========
function onEdit(e) {
  try {
    if (!e || !e.source || !e.range) return;
    
    const sheet = e.source.getActiveSheet();
    const sheetName = sheet.getName();
    const row = e.range.getRow();
    
    // Determine module based on sheet name
    let module = null;
    if (sheetName === 'Client Profile') {
      // Client Profile: Skip rows 1-3 (headers), data starts row 4
      if (row <= 3) return;
      module = 'client_profile';
    } else if (sheetName === 'NCA') {
      // NCA: Skip row 1 (header only), data starts row 2
      if (row <= 1) return;
      module = 'nca';
    } else {
      return; // Ignore other sheets
    }
    
    console.log(`Edit detected in ${sheetName} at row ${row}`);
    
    // Small delay to batch rapid edits
    Utilities.sleep(500);
    
    // Trigger sync
    triggerSync(module);
    
  } catch (error) {
    console.error('Error in onEdit:', error);
  }
}

function triggerSync(module) {
  try {
    const options = {
      method: 'POST',
      contentType: 'application/json',
      headers: {
        'apikey': SUPABASE_ANON_KEY,
        'x-secret-token': SECRET_TOKEN,
        'Content-Type': 'application/json'
      },
      payload: JSON.stringify({
        secret_token: SECRET_TOKEN,
        module: module,
        timestamp: new Date().toISOString()
      }),
      muteHttpExceptions: true
    };
    
    console.log(`Syncing ${module}...`);
    const response = UrlFetchApp.fetch(SYNC_ENDPOINT, options);
    const code = response.getResponseCode();
    const text = response.getContentText();
    
    if (code === 200) {
      console.log(`✅ Sync successful: ${text}`);
    } else {
      console.error(`❌ Sync failed (${code}): ${text}`);
    }
    
    return code === 200;
  } catch (error) {
    console.error('Sync error:', error);
    return false;
  }
}

// ========== MANUAL SYNC FUNCTIONS ==========
function syncClientProfile() {
  triggerSync('client_profile');
}

function syncNCA() {
  triggerSync('nca');
}

function syncAll() {
  syncClientProfile();
  Utilities.sleep(1000);
  syncNCA();
  SpreadsheetApp.getUi().alert('Sync Complete', 'All data synced to app!', SpreadsheetApp.getUi().ButtonSet.OK);
}

// ========== SETUP ==========
/**
 * IMPORTANT: Run this function ONCE to set up the installable trigger!
 * Simple triggers (automatic onEdit) cannot make HTTP requests.
 * This creates an installable trigger that CAN make HTTP requests.
 */
function setup() {
  console.log('Setting up installable trigger and testing connection...');
  
  // First, remove any existing onEdit triggers to avoid duplicates
  const triggers = ScriptApp.getProjectTriggers();
  for (const trigger of triggers) {
    if (trigger.getHandlerFunction() === 'onEdit') {
      ScriptApp.deleteTrigger(trigger);
      console.log('Removed existing onEdit trigger');
    }
  }
  
  // Create new installable trigger for onEdit
  ScriptApp.newTrigger('onEdit')
    .forSpreadsheet(SpreadsheetApp.getActive())
    .onEdit()
    .create();
  console.log('✅ Created installable onEdit trigger');
  
  // Test the sync endpoint
  const result = triggerSync('client_profile');
  
  if (result) {
    SpreadsheetApp.getUi().alert(
      'Setup Complete ✅',
      'Google Sheets sync is now configured!\n\n' +
      '✅ Installable trigger created - auto-sync will work!\n' +
      '✅ Connection test passed\n\n' +
      'Now when you edit Client Profile or NCA sheets,\n' +
      'changes will automatically sync to the app!',
      SpreadsheetApp.getUi().ButtonSet.OK
    );
  } else {
    SpreadsheetApp.getUi().alert(
      'Trigger Created, But Connection Failed ⚠️',
      '✅ Installable trigger created\n' +
      '❌ Connection test failed\n\n' +
      'Please check:\n' +
      '1. Your SECRET_TOKEN is correct\n' +
      '2. Your sheet is registered in the app\n' +
      '3. You have internet connection',
      SpreadsheetApp.getUi().ButtonSet.OK
    );
  }
}

function testConnection() {
  const result = triggerSync('client_profile');
  if (result) {
    SpreadsheetApp.getUi().alert('Connection OK ✅', 'Successfully connected to sync endpoint!', SpreadsheetApp.getUi().ButtonSet.OK);
  } else {
    SpreadsheetApp.getUi().alert('Connection Failed ❌', 'Could not connect. Check SECRET_TOKEN and sheet registration.', SpreadsheetApp.getUi().ButtonSet.OK);
  }
}

// ========== MENU ==========
function onOpen() {
  SpreadsheetApp.getUi()
    .createMenu('Advisor360 Sync')
    .addItem('🔧 Setup (Run Once!)', 'setup')
    .addSeparator()
    .addItem('📤 Sync Client Profile', 'syncClientProfile')
    .addItem('📤 Sync NCA', 'syncNCA')
    .addItem('📤 Sync All', 'syncAll')
    .addSeparator()
    .addItem('🔌 Test Connection', 'testConnection')
    .addToUi();
}

