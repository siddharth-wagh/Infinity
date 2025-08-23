import 'dart:typed_data';
import 'package:excel/excel.dart' as xls;
import 'package:csv/csv.dart';
import '../data/models.dart';

class ExcelImportResult {
  final List<Client> clients;
  final List<String> errors;

  ExcelImportResult({required this.clients, required this.errors});
}

class ExcelImportService {
  Future<ExcelImportResult> parseClients(Uint8List bytes, String fileExtension) async {
    try {
      if (fileExtension.toLowerCase().endsWith('.csv')) {
        return _parseCsv(bytes);
      }
      return _parseXlsx(bytes);
    } catch (e) {
      return ExcelImportResult(clients: [], errors: ['Failed to parse file: $e']);
    }
  }

  ExcelImportResult _parseXlsx(Uint8List bytes) {
    final workbook = xls.Excel.decodeBytes(bytes);
    if (workbook.tables.isEmpty) {
      return ExcelImportResult(clients: [], errors: ['No sheets found in Excel file']);
    }
    final table = workbook.tables.values.first;
    final List<Client> imported = [];
    final List<String> errors = [];

    if (table.maxRows == 0) {
      return ExcelImportResult(clients: [], errors: ['Sheet is empty']);
    }

    final headers = _normalizeHeaders(table.row(0));
    for (int r = 1; r < table.maxRows; r++) {
      final rowList = table.row(r);
      final row = _rowToMap(headers, rowList);
      try {
        final client = _clientFromMap(row);
        if (client != null) imported.add(client);
      } catch (e) {
        errors.add('Row ${r + 1}: $e');
      }
    }
    return ExcelImportResult(clients: imported, errors: errors);
  }

  ExcelImportResult _parseCsv(Uint8List bytes) {
    final csvString = String.fromCharCodes(bytes);
    final rows = const CsvToListConverter(eol: '\n').convert(csvString);
    if (rows.isEmpty) {
      return ExcelImportResult(clients: [], errors: ['CSV is empty']);
    }
    final headerRow = rows.first.map((e) => (e ?? '').toString()).toList();
    final headers = headerRow.map(_normalizeHeader).toList();

    final List<Client> imported = [];
    final List<String> errors = [];
    for (int i = 1; i < rows.length; i++) {
      final cells = rows[i].map((e) => (e ?? '').toString()).toList();
      final Map<String, String> row = {};
      for (int c = 0; c < headers.length && c < cells.length; c++) {
        row[headers[c]] = cells[c];
      }
      try {
        final client = _clientFromMap(row);
        if (client != null) imported.add(client);
      } catch (e) {
        errors.add('Row ${i + 1}: $e');
      }
    }
    return ExcelImportResult(clients: imported, errors: errors);
  }

  List<String> _normalizeHeaders(List<xls.Data?> headerCells) {
    return headerCells.map((cell) => _normalizeHeader(cell?.value?.toString() ?? '')).toList();
  }

  String _normalizeHeader(String input) {
    final s = input.trim().toLowerCase();
    switch (s) {
      case 'client name':
      case 'full name':
      case 'name':
        return 'name';
      case 'age':
        return 'age';
      case 'risk profile':
      case 'riskprofile':
        return 'riskProfile';
      case 'email':
        return 'email';
      case 'phone':
      case 'mobile':
      case 'contact':
        return 'phone';
      case 'address':
        return 'address';
      case 'aadhaar':
      case 'aadhaar number':
        return 'aadhaarNumber';
      case 'pan':
      case 'pan number':
        return 'panNumber';
      case 'sip':
      case 'sip amount':
        return 'sipAmount';
      case 'aum':
        return 'aum';
      case 'dob':
      case 'date of birth':
        return 'dateOfBirth';
      case 'area':
        return 'area';
      case 'source':
        return 'source';
      case 'sourced by':
      case 'sourcedby':
        return 'sourcedBy';
      default:
        return s; // keep as-is for unknowns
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

  Client? _clientFromMap(Map<String, String> row) {
    final name = row['name']?.trim();
    if (name == null || name.isEmpty) {
      return null; // skip rows without a name
    }

    int age = 30;
    final ageStr = row['age']?.trim();
    if (ageStr != null && ageStr.isNotEmpty) {
      final parsed = int.tryParse(ageStr);
      if (parsed != null) age = parsed;
    }

    String riskProfile = row['riskProfile']?.trim().isNotEmpty == true ? row['riskProfile']!.trim() : 'Moderate';
    final email = _nullIfEmpty(row['email']);
    final phone = _nullIfEmpty(row['phone']);
    final address = _nullIfEmpty(row['address']);
    final aadhaar = _nullIfEmpty(row['aadhaarNumber']);
    final pan = _nullIfEmpty(row['panNumber']);
    final area = _nullIfEmpty(row['area']);
    final source = _nullIfEmpty(row['source']);
    final sourcedBy = _nullIfEmpty(row['sourcedBy']);

    double? sipAmount;
    final sipStr = row['sipAmount']?.replaceAll(',', '').trim();
    if (sipStr != null && sipStr.isNotEmpty) {
      sipAmount = double.tryParse(sipStr);
    }

    double? aum;
    final aumStr = row['aum']?.replaceAll(',', '').trim();
    if (aumStr != null && aumStr.isNotEmpty) {
      aum = double.tryParse(aumStr);
    }

    DateTime? dob;
    final dobStr = row['dateOfBirth']?.trim();
    if (dobStr != null && dobStr.isNotEmpty) {
      dob = _tryParseDate(dobStr);
    }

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
      touchpoints: null,
      usedTools: null,
      newsletterOptIn: true,
      netWorthHistory: const [],
      events: const [],
      tasks: const [],
    );
  }

  String? _nullIfEmpty(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();

  DateTime? _tryParseDate(String input) {
    try {
      // Try standard parse
      return DateTime.tryParse(input);
    } catch (_) {
      return null;
    }
  }
}









