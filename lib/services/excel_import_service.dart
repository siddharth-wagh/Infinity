import 'dart:typed_data';
import 'package:excel/excel.dart' as xls;
import 'package:spreadsheet_decoder/spreadsheet_decoder.dart';
import 'package:csv/csv.dart';
import '../data/models.dart';
import 'package:intl/intl.dart'; // Added for DateFormat

class ExcelImportResult {
  final List<Client> clients;
  final List<String> errors;

  ExcelImportResult({required this.clients, required this.errors});
}

class ExcelImportService {
  Future<ExcelImportResult> parseClients(Uint8List bytes, String fileExtension) async {
    try {
      final ext = fileExtension.toLowerCase().trim();
      
      print('🔍 File extension received: "$ext" (length: ${ext.length})');
      
      // Check if it's a .xls file (old Excel format)
      if (ext == '.xls' || ext == 'xls' || ext == 'xls'.toLowerCase()) {
        print('📁 Detected .xls file, routing to _parseXls');
        return _parseXls(bytes);
      }
      
      if (ext == '.csv' || ext == 'csv' || ext == 'csv'.toLowerCase()) {
        print('📁 Detected .csv file, routing to _parseCsv');
        return _parseCsv(bytes);
      }
      
      if (ext == '.xlsx' || ext == 'xlsx' || ext == 'xlsx'.toLowerCase()) {
        print('📁 Detected .xlsx file, routing to _parseXlsx');
        return _parseXlsx(bytes);
      }
      
      // If no extension match, try to detect from first bytes (magic number)
      // .xls files start with D0 CF 11 E0 A1 B1 1A E1
      if (bytes.length >= 8 && 
          bytes[0] == 0xD0 && bytes[1] == 0xCF && 
          bytes[2] == 0x11 && bytes[3] == 0xE0) {
        print('📁 Detected .xls file by magic number');
        return _parseXls(bytes);
      }
      
      print('❌ Unknown extension, defaulting to _parseXlsx');
      return _parseXlsx(bytes);
    } catch (e, stackTrace) {
      print('💥 Error in parseClients: $e');
      print('Stack: $stackTrace');
      return ExcelImportResult(clients: [], errors: ['Failed to parse file: $e']);
    }
  }

  ExcelImportResult _parseXlsx(Uint8List bytes) {
    try {
      print('🔧 Starting Excel file parsing with ${bytes.length} bytes');
      print('🔍 First 50 bytes: ${bytes.take(50).map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ')}');
      
      try {
        final workbook = xls.Excel.decodeBytes(bytes);
        print('✅ Workbook decoded successfully');
        
        if (workbook.tables.isEmpty) {
          print('❌ No tables found');
          return ExcelImportResult(clients: [], errors: ['No sheets found in Excel file']);
        }
        
        print('📊 Found ${workbook.tables.length} table(s)');
        final table = workbook.tables.values.first;
        final List<Client> imported = [];
        final List<String> errors = [];

        if (table.maxRows == 0) {
          print('❌ Table is empty');
          return ExcelImportResult(clients: [], errors: ['Sheet is empty']);
        }

        final headers = _normalizeHeaders(table.row(0));
        
        // Debug: Print what headers we found
        print('Original Excel headers: ${table.row(0).map((cell) => cell?.value?.toString() ?? '').toList()}');
        print('Normalized Excel headers: $headers');
        print('Headers that will be processed: ${headers.where((h) => h.isNotEmpty).toList()}');
        
        for (int r = 1; r < table.maxRows; r++) {
          final rowList = table.row(r);
          final row = _rowToMap(headers, rowList);
          try {
            final client = _clientFromMap(row);
            if (client != null) {
              imported.add(client);
              print('✅ Parsed client: ${client.name}');
            }
          } catch (e) {
            errors.add('Row ${r + 1}: $e');
            print('❌ Error parsing row ${r + 1}: $e');
          }
        }
        
        print('🎉 Excel parsing complete: ${imported.length} clients, ${errors.length} errors');
        return ExcelImportResult(clients: imported, errors: errors);
      } catch (e) {
        print('⚠️ Excel package failed: $e');
        // Try using spreadsheet_decoder as fallback for .xls files
        print('🔄 Attempting fallback with spreadsheet_decoder...');
        return _parseXls(bytes);
      }
    } catch (e, stackTrace) {
      print('💥 Error in _parseXlsx: $e');
      print('Stack: $stackTrace');
      return ExcelImportResult(clients: [], errors: ['Failed to parse Excel file: $e']);
    }
  }

  ExcelImportResult _parseXls(Uint8List bytes) {
    try {
      print('🔧 Starting .xls file parsing with ${bytes.length} bytes');
      print('🔍 File signature: ${bytes.take(8).map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ')}');
      
      // Use spreadsheet_decoder as per task specification
      try {
        print('🔄 Using SpreadsheetDecoder.decodeBytes()...');
        final decoder = SpreadsheetDecoder.decodeBytes(bytes);
        print('✅ Spreadsheet decoder initialized');
        
        print('📊 Found ${decoder.tables.length} sheet(s): ${decoder.tables.keys.toList()}');
        
        final List<Client> imported = [];
        final List<String> errors = [];

        // Process the first sheet
        final table = decoder.tables.values.first;
        
        // Get headers from first row
        var rows = table.rows.toList();
        print('📏 Row count: ${rows.length}');
        
        if (rows.isEmpty || rows.length < 2) {
          print('❌ Sheet is empty or has no data rows');
          return ExcelImportResult(clients: [], errors: ['Sheet is empty']);
        }

        // Get headers from first row
        final headerRow = rows[0].map((cell) => cell?.toString()).toList();
        final headers = headerRow.map((cell) => _normalizeHeader(cell ?? '')).toList();
        
        // Debug: Print what headers we found
        print('Original .xls headers: $headerRow');
        print('Normalized .xls headers: $headers');
        print('Headers that will be processed: ${headers.where((h) => h.isNotEmpty).toList()}');

        // Process each row (skip header row)
        for (int r = 1; r < rows.length; r++) {
          final rowCells = rows[r].map((cell) => cell?.toString()).toList();
          final row = _rowToMapFromList(headers, rowCells);
          try {
            final client = _clientFromMap(row);
            if (client != null) {
              imported.add(client);
              print('✅ Parsed client: ${client.name}');
            }
          } catch (e) {
            errors.add('Row ${r + 1}: $e');
            print('❌ Error parsing row ${r + 1}: $e');
          }
        }
        
        print('🎉 .xls parsing complete: ${imported.length} clients, ${errors.length} errors');
        return ExcelImportResult(clients: imported, errors: errors);
      } catch (e) {
        print('⚠️ spreadsheet_decoder failed: $e');
        print('Error type: ${e.runtimeType}');
        // Return specific error based on type
        if (e.toString().contains('Spreadsheet format unsupported')) {
          return ExcelImportResult(
            clients: [], 
            errors: ['Unable to parse this Excel file. The file format is not supported. Please convert it to .xlsx format by opening it in Microsoft Excel and saving as .xlsx format.']
          );
        }
        return ExcelImportResult(
          clients: [], 
          errors: ['Failed to parse .xls file: $e']
        );
      }
    } catch (e, stackTrace) {
      print('💥 Error parsing .xls file: $e');
      print('Stack trace: $stackTrace');
      return ExcelImportResult(
        clients: [], 
        errors: ['Unable to parse this Excel file format. Please convert your file to .xlsx format by opening it in Excel and saving as .xlsx.']
      );
    }
  }

  ExcelImportResult _parseCsv(Uint8List bytes) {
    final csvString = String.fromCharCodes(bytes);
    final rows = const CsvToListConverter(eol: '\n').convert(csvString);
    if (rows.isEmpty) {
      return ExcelImportResult(clients: [], errors: ['CSV is empty']);
    }

    final headerRow = rows.first.map((e) => (e ?? '').toString()).toList();
    final headers = headerRow.map(_normalizeHeader).toList();

    // Debug: Print what headers we found
    print('Original CSV headers: $headerRow');
    print('Normalized headers: $headers');
    print('Headers that will be processed: ${headers.where((h) => h.isNotEmpty).toList()}');

    final List<Client> imported = [];
    final List<String> errors = [];

    for (int i = 1; i < rows.length; i++) {
      final cells = rows[i].map((e) => (e ?? '').toString()).toList();
      final Map<String, String> row = {};

      // Map each cell to its corresponding header
      for (int c = 0; c < headers.length && c < cells.length; c++) {
        if (headers[c].isNotEmpty) {
          row[headers[c]] = cells[c];
        }
      }

      try {
        final client = _clientFromMap(row);
        if (client != null) {
          imported.add(client);
          print('Successfully parsed client: ${client.name}');
        } else {
          errors.add('Row ${i + 1}: Missing required fields (name is required)');
        }
      } catch (e) {
        errors.add('Row ${i + 1}: $e');
      }
    }

    print('CSV parsing complete. Found ${imported.length} clients, ${errors.length} errors');
    return ExcelImportResult(clients: imported, errors: errors);
  }

  List<String> _normalizeHeaders(List<xls.Data?> headerCells) {
    return headerCells.map((cell) => _normalizeHeader(cell?.value?.toString() ?? '')).toList();
  }

  String _normalizeHeader(String input) {
    final s = input.trim().toLowerCase();
    switch (s) {
      // User's CSV headers
      case 'investors':
      case 'investor':
      case 'client name':
      case 'full name':
      case 'name':
      case 'clientname':
      case 'fullname':
        return 'name';
      case 'age':
        return 'age';
      case 'risk profile':
      case 'riskprofile':
      case 'risk_profile':
      case 'risk':
        return 'riskProfile';
      case 'dependant contact no e mail':
      case 'dependantcontactnoemail':
      case 'email':
      case 'email address':
      case 'emailaddress':
        return 'email';
      case 'phone':
      case 'mobile':
      case 'contact':
      case 'phone number':
      case 'phonenumber':
      case 'mobile number':
      case 'mobilenumber':
      case 'contact no.':
        return 'phone';
      case 'address':
        return 'address';
      case 'aadhaar':
      case 'aadhaar number':
      case 'aadhaarnumber':
      case 'aadhar':
      case 'aadhar number':
      case 'aadharnumber':
        return 'aadhaarNumber';
      case 'pan':
      case 'pan number':
      case 'pannumber':
        return 'panNumber';
      // SIP Amount variations
      case 'mf net sip live sip amount(₹)':
      case 'mf net sip live sip amount':
      case 'mf net sip live sip amount(rs)':
      case 'mf net sip live sip amount(rs.)':
      case 'live sip amount':
      case 'live sip amount(₹)':
      case 'live sip amount(rs)':
      case 'live sip amount(rs.)':
      case 'sip':
      case 'sip amount':
      case 'sipamount':
      case 'monthly sip':
      case 'monthlysip':
        return 'sipAmount';
      // AUM variations
      case 'equity aum(₹)':
      case 'equity aum':
      case 'equity aum(rs)':
      case 'equity aum(rs.)':
      case 'aum':
      case 'assets under management':
      case 'assetsundermanagement':
        return 'aum';
      case 'birthdate':
      case 'dob':
      case 'date of birth':
      case 'dateofbirth':
      case 'birth date':
      case 'birthdate':
        return 'dateOfBirth';
      case 'area':
      case 'location':
        return 'area';
      case 'source':
      case 'lead source':
      case 'leadsource':
        return 'source';
      case 'sourced by':
      case 'sourcedby':
      case 'referred by':
      case 'referredby':
      case 'referral':
        return 'sourcedBy';
      // Additional fields from user's CSV
      case 'gender':
        return 'gender';
      case 'marital status':
      case 'maritalstatus':
      case 'marital':
        return 'maritalStatus';
      case 'occupation':
        return 'occupation';
      case 'income group':
      case 'incomegroup':
      case 'income':
        return 'incomeGroup';
      case 'notes':
        return 'notes';
      case 'dependants':
      case 'dependant':
      case 'dependents':
      case 'dependent':
        return 'dependants';
      case 'investment age':
      case 'investmentage':
      case 'investing age':
      case 'investingage':
        return 'investmentAge';
      case 'touchpoints':
        return 'touchpoints';
      case 'sr.no.':
      case 'srno':
      case 'serial number':
      case 'serialnumber':
        return ''; // Skip this column
      default:
        // If it's empty or doesn't match, return empty string to skip it
        return s.isEmpty ? '' : s;
    }
  }

  Map<String, String> _rowToMap(List<String> headers, List<xls.Data?> row) {
    final map = <String, String>{};
    for (int i = 0; i < headers.length && i < row.length; i++) {
      final value = row[i]?.value?.toString() ?? '';
      map[headers[i]] = value;
    }
    return map;
  }

  Map<String, String> _rowToMapFromList(List<String> headers, List<String?> cells) {
    final map = <String, String>{};
    for (int i = 0; i < headers.length && i < cells.length; i++) {
      final value = (cells[i]?.toString() ?? '').trim();
      map[headers[i]] = value;
    }
    return map;
  }

  Client? _clientFromMap(Map<String, String> row) {
    final name = row['name']?.trim();
    if (name == null || name.isEmpty) {
      return null; // skip rows without a name
    }

    // Calculate age from birthdate if available
    int age = 30; // Default age
    DateTime? dob;
    final dobStr = row['dateOfBirth']?.trim();
    if (dobStr != null && dobStr.isNotEmpty) {
      dob = _tryParseDate(dobStr);
      if (dob != null) {
        final now = DateTime.now();
        age = now.year - dob.year;
        if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
          age--;
        }
        print('Calculated age $age from birthdate $dobStr for client "$name"');
      } else {
        print('Warning: Could not parse birthdate "$dobStr" for client "$name"');
      }
    }

    // Check if age is explicitly provided
    final ageStr = row['age']?.trim();
    if (ageStr != null && ageStr.isNotEmpty) {
      final parsed = int.tryParse(ageStr);
      if (parsed != null && parsed > 0 && parsed <= 120) {
        age = parsed;
        print('Using explicit age $age for client "$name"');
      } else {
        print('Warning: Invalid age "$ageStr" for client "$name", using calculated age $age');
      }
    }

    // Set default risk profile since it's not in the CSV
    String riskProfile = 'moderate';
    final riskStr = row['riskProfile']?.trim();
    if (riskStr != null && riskStr.isNotEmpty) {
      final normalizedRisk = riskStr.toLowerCase();
      if (normalizedRisk == 'conservative' || normalizedRisk == 'moderately conservative' || 
          normalizedRisk == 'moderate' || normalizedRisk == 'moderately aggressive' || 
          normalizedRisk == 'aggressive') {
        riskProfile = normalizedRisk;
      } else {
        print('Warning: Invalid risk profile "$riskStr" for client "$name", using default "moderate"');
      }
    }

    // Extract email and phone from the combined field
    String? email;
    String? phone;
    final contactField = row['email']?.trim(); // This field may contain both email and phone
    if (contactField != null && contactField.isNotEmpty) {
      // 1) Email
      final emailMatch = RegExp(r'[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}').firstMatch(contactField);
      if (emailMatch != null) {
        email = emailMatch.group(0);
        print('Extracted email: $email from field: $contactField for client "$name"');
      }

      // 2) Phone (10–15 digits, allow separators). Choose a number that is NOT inside the email match.
      final phoneMatches = RegExp(r'[\d\s\-\(\)\+]{10,15}').allMatches(contactField);
      for (final m in phoneMatches) {
        final raw = m.group(0);
        final cleaned = raw?.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
        if (cleaned == null) continue;
        if (cleaned.length < 10 || cleaned.length > 15) continue;

        final emailText = emailMatch?.group(0) ?? '';
        final numberInsideEmail = emailText.contains(cleaned);

        if (!numberInsideEmail) {
          phone = cleaned;
          print('Extracted phone: $phone from field: $contactField for client "$name"');
          break;
        }
      }

      if (email == null && phone == null) {
        print('Warning: No valid email or phone found in field "$contactField" for client "$name"');
      }
    }

    // Also check if phone is provided separately
    if (phone == null) {
      phone = _nullIfEmpty(row['phone']);
    }

    final address = _nullIfEmpty(row['address']);
    final aadhaar = _nullIfEmpty(row['aadhaarNumber']);
    final pan = _nullIfEmpty(row['panNumber']);
    final area = _nullIfEmpty(row['area']);
    final source = _nullIfEmpty(row['source']);
    final sourcedBy = _nullIfEmpty(row['sourcedBy']);

    // Parse new fields
    final notes = _nullIfEmpty(row['notes']);
    final gender = _nullIfEmpty(row['gender']);
    final maritalStatus = _nullIfEmpty(row['maritalStatus']);
    final occupation = _nullIfEmpty(row['occupation']);
    final incomeGroup = _nullIfEmpty(row['incomeGroup']);
    
    // Debug: Print what values we found for new fields
    print('  Parsing new fields for client "$name":');
    print('    Notes: "${row['notes']?.trim()}" -> $notes');
    print('    Gender: "${row['gender']?.trim()}" -> $gender');
    print('    Marital Status: "${row['maritalStatus']?.trim()}" -> $maritalStatus');
    print('    Occupation: "${row['occupation']?.trim()}" -> $occupation');
    print('    Income Group: "${row['incomeGroup']?.trim()}" -> $incomeGroup');
    
    // Parse numeric fields
    int? dependants;
    final dependantsStr = row['dependants']?.trim();
    if (dependantsStr != null && dependantsStr.isNotEmpty) {
      dependants = int.tryParse(dependantsStr);
      if (dependants == null) {
        print('Warning: Invalid dependants value "$dependantsStr" for client "$name"');
      }
    }
    
    int? investmentAge;
    final investmentAgeStr = row['investmentAge']?.trim();
    if (investmentAgeStr != null && investmentAgeStr.isNotEmpty) {
      investmentAge = int.tryParse(investmentAgeStr);
      if (investmentAge == null) {
        print('Warning: Invalid investment age value "$investmentAgeStr" for client "$name"');
      }
    }
    
    print('    Dependants: "${row['dependants']?.trim()}" -> $dependants');
    print('    Investment Age: "${row['investmentAge']?.trim()}" -> $investmentAge');

    // --- Touchpoints parsing (kept as strings here) ---
    // We parse the CSV into a list of strings. Mapping to List<Touchpoint> depends on your model.
    List<String>? touchpointsStrings;
    final touchpointsStr = row['touchpoints']?.trim();
    if (touchpointsStr != null && touchpointsStr.isNotEmpty) {
      touchpointsStrings = touchpointsStr
          .split(RegExp(r'[,;]'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      print('Parsed touchpoints (strings): $touchpointsStrings for client "$name"');
    }

    // If your Touchpoint model allows simple construction like:
    //   Touchpoint({required String title})
    // you can map as below. Otherwise, keep `client.touchpoints: null` and wire it up later.
    List<Touchpoint>? touchpointsList;
    // TODO: Replace this block with the correct constructor for your Touchpoint model.
    // Example (uncomment and adapt):
    // if (touchpointsStrings != null) {
    //   touchpointsList = touchpointsStrings.map((t) => Touchpoint(title: t)).toList();
    // }

    // Set default values for financial fields
    double? sipAmount;
    final sipStr = row['sipAmount']
        ?.replaceAll(',', '')
        .replaceAll('₹', '')
        .replaceAll('rs', '')
        .replaceAll('rs.', '')
        .trim();
    if (sipStr != null && sipStr.isNotEmpty) {
      sipAmount = double.tryParse(sipStr);
      if (sipAmount == null) {
        print('Warning: Invalid SIP amount "$sipStr" for client "$name"');
      } else {
        print('Parsed SIP amount: ₹$sipAmount for client "$name"');
      }
    }

    double? aum;
    final aumStr = row['aum']
        ?.replaceAll(',', '')
        .replaceAll('₹', '')
        .replaceAll('rs', '')
        .replaceAll('rs.', '')
        .trim();
    if (aumStr != null && aumStr.isNotEmpty) {
      aum = double.tryParse(aumStr);
      if (aum == null) {
        print('Warning: Invalid AUM "$aumStr" for client "$name"');
      } else {
        print('Parsed AUM: ₹$aum for client "$name"');
      }
    }

    print('Creating client: $name (age: $age, risk: $riskProfile, SIP: $sipAmount, AUM: $aum, DOB: $dob)');
    print('  Contact: Email=$email, Phone=$phone');
    print('  Location: Area=$area, Address=$address');
    print('  Business: Source=$source, SourcedBy=$sourcedBy');
    print('  Additional: Touchpoints(strings)=$touchpointsStrings, Notes=${row['notes']?.trim()}');
    print('  Demographics: Gender=${row['gender']?.trim()}, MaritalStatus=${row['maritalStatus']?.trim()}, Occupation=${row['occupation']?.trim()}, IncomeGroup=${row['incomeGroup']?.trim()}');
    print('  Family: Dependants=$dependants, InvestmentAge=$investmentAge');

    return Client(
      id: '',
      name: name,
      age: age,
      riskProfile: riskProfile,
      area: area,
      source: source,
      sourcedBy: sourcedBy,
      hlv: null,
      mediclaimNeed: null,
      aadhaarNumber: aadhaar,
      panNumber: pan,
      dematAccountNumber: null,
      sipAmount: sipAmount,
      aum: aum,
      insurances: null,
      email: email,
      phone: phone,
      address: address,
      dateOfBirth: dob,
      goals: null,
      // IMPORTANT: Pass a List<Touchpoint>? here if you wire up the mapping above.
      touchpoints: touchpointsList, // currently null to satisfy type
      goalIdentificationTools: null,
      newsletterOptIn: true,
      netWorthHistory: const [],
      events: const [],
      tasks: const [],
      // New fields
      notes: notes,
      gender: gender,
      maritalStatus: maritalStatus,
      occupation: occupation,
      incomeGroup: incomeGroup,
      dependants: dependants,
      investmentAge: investmentAge,
    );
  }

  String? _nullIfEmpty(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();

  DateTime? _tryParseDate(String input) {
    try {
      // Try standard parse first
      final parsed = DateTime.tryParse(input);
      if (parsed != null) return parsed;

      // Try common date formats
      final formats = [
        'dd/MM/yyyy',
        'MM/dd/yyyy',
        'yyyy-MM-dd',
        'dd-MM-yyyy',
        'MM-dd-yyyy',
        'dd.MM.yyyy',
        'MM.dd.yyyy',
        'yyyy/MM/dd',
        'dd/MM/yy',
        'MM/dd/yy',
        'yy-MM-dd',
        'dd-MM-yy',
        'MM-dd-yy',
      ];

      for (final format in formats) {
        try {
          final parsed = DateFormat(format).parse(input);
          if (parsed != null) return parsed;
        } catch (_) {
          // Continue to next format
        }
      }

      // If all else fails, try to extract year, month, day manually
      final parts = input.split(RegExp(r'[\/\-\.\s]'));
      if (parts.length >= 3) {
        int? year, month, day;

        // Identify year
        for (int i = 0; i < parts.length; i++) {
          final part = parts[i].trim();
          if (part.length == 4 && int.tryParse(part) != null) {
            year = int.parse(part);
            break;
          } else if (part.length == 2 && int.tryParse(part) != null) {
            final num = int.parse(part);
            if (num > 50) {
              year = 1900 + num;
            } else {
              year = 2000 + num;
            }
            break;
          }
        }

        // Identify month and day
        for (int i = 0; i < parts.length; i++) {
          final part = parts[i].trim();
          if (part.length <= 2 && int.tryParse(part) != null) {
            final num = int.parse(part);
            if (month == null && num >= 1 && num <= 12) {
              month = num;
            } else if (day == null && num >= 1 && num <= 31) {
              day = num;
            }
          }
        }

        if (year != null && month != null && day != null) {
          return DateTime(year, month, day);
        }
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  /// Generate a sample Excel template for client import
  Future<Uint8List> generateTemplate() async {
    final excel = xls.Excel.createExcel();
    final sheet = excel['Clients'];

    // Headers matching user's CSV format with all requested fields
    final headers = [
      'Sr.No.',
      'Investor',
      'Notes',
      'Birthdate',
      'Gender',
      'Marital Status',
      'Occupation',
      'Income Group',
      'Dependants',
      'Contact No.',
      'Email',
      'PAN',
      'Aadhar',
      'Area',
      'Investment Age',
      'MF Net SIP Live SIP Amount(₹)',
      'Equity AUM(₹)',
    ];

    // Add headers
    for (int i = 0; i < headers.length; i++) {
      sheet.cell(xls.CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
        ..value = xls.TextCellValue(headers[i])
        ..cellStyle = _getHeaderStyle();
    }

    // Add sample data row
    final sampleData = [
      '1',
      'John Doe',
      'Sample note about client',
      '1988-05-15',
      'Male',
      'Married',
      'Software Engineer',
      'High',
      '2',
      '9876543210',
      'john.doe@email.com',
      'ABCDE1234F',
      '123456789012',
      'Mumbai',
      '5',
      '5000',
      '500000',
    ];

    for (int i = 0; i < sampleData.length; i++) {
      sheet.cell(xls.CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 1))
        ..value = xls.TextCellValue(sampleData[i])
        ..cellStyle = _getSampleDataStyle();
    }

    // Add instructions
    final instructions = [
      'INSTRUCTIONS:',
      '',
      '1. Replace the sample data with your actual client information',
      '2. Keep the header row as is',
      '3. Birthdate format: YYYY-MM-DD (e.g., 1990-12-25)',
      '4. Gender: Male, Female, or Other',
      '5. Marital Status: Single, Married, Divorced, Widowed',
      '6. Occupation: Client\'s profession or job title',
      '7. Income Group: Low, Medium, High',
      '8. Dependants: Number of dependants (numbers only)',
      '9. Contact No.: Phone number (10-15 digits)',
      '10. Email: Valid email address',
      '11. PAN: 10 characters (5 letters + 4 digits + 1 letter)',
      '12. Aadhar: 12-digit Aadhaar number',
      '13. Area: Client location/area',
      '14. Investment Age: Years of investment experience (numbers only)',
      '15. MF Net SIP Live SIP Amount(₹): Monthly SIP amount in rupees (numbers only)',
      '16. Equity AUM(₹): Assets under management in rupees (numbers only)',
      '',
      'REQUIRED FIELDS:',
      '- Investor (client name) - required',
      '- Birthdate - required for age calculation',
      '',
      'OPTIONAL FIELDS:',
      '- Notes, Gender, Marital Status, Occupation, Income Group, Dependants, Contact No., Email, PAN, Aadhar, Area, Investment Age, MF Net SIP Live SIP Amount(₹), Equity AUM(₹)',
      '',
      'NOTE: Age will be automatically calculated from birthdate. Risk Profile will default to "Moderate".',
      'Financial amounts should be numbers only (no currency symbols or commas).',
      'Contact information can be provided separately in Contact No. and Email fields.',
    ];

    for (int i = 0; i < instructions.length; i++) {
      sheet.cell(xls.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 3 + i))
        ..value = xls.TextCellValue(instructions[i])
        ..cellStyle = _getInstructionStyle();
    }

    // Auto-size columns
    for (int i = 0; i < headers.length; i++) {
      sheet.setColumnWidth(i, 20);
    }

    // Convert to bytes
    final bytes = excel.encode();
    if (bytes != null) {
      return Uint8List.fromList(bytes);
    }
    throw Exception('Failed to generate template');
  }

  xls.CellStyle _getHeaderStyle() {
    return xls.CellStyle(
      bold: true,
      horizontalAlign: xls.HorizontalAlign.Center,
    );
  }

  xls.CellStyle _getSampleDataStyle() {
    return xls.CellStyle();
  }

  xls.CellStyle _getInstructionStyle() {
    return xls.CellStyle(
      italic: true,
    );
  }
}
