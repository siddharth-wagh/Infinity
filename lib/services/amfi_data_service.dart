import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../data/fund_models.dart';

/// Service to fetch and parse AMFI NAV data
class AmfiDataService {
  static const String _amfiNavUrl = 'https://www.amfiindia.com/spages/NAVAll.txt';
  
  /// Fetch and parse AMFI NAV data
  Future<List<Map<String, dynamic>>> fetchAmfiNavData() async {
    try {
      print('📥 Fetching AMFI NAV data from: $_amfiNavUrl');
      
      final response = await http.get(Uri.parse(_amfiNavUrl));
      
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch AMFI data: ${response.statusCode}');
      }
      
      final data = response.body;
      final parsedData = _parseAmfiData(data);
      
      print('✅ Parsed ${parsedData.length} fund NAV records');
      return parsedData;
    } catch (e) {
      print('❌ Error fetching AMFI data: $e');
      rethrow;
    }
  }
  
  /// Parse AMFI text data into structured format
  List<Map<String, dynamic>> _parseAmfiData(String data) {
    final lines = data.split('\n');
    final funds = <Map<String, dynamic>>[];
    String? currentAmc;
    
    // Header keywords to skip
    final headerKeywords = ['scheme code', 'date', 'nav', 'scheme name', 'amc'];
    
    for (final line in lines) {
      final trimmed = line.trim();
      
      if (trimmed.isEmpty) continue;
      
      // Skip header rows
      final lowerTrimmed = trimmed.toLowerCase();
      if (headerKeywords.any((keyword) => lowerTrimmed.contains(keyword) && !trimmed.contains(';'))) {
        continue;
      }
      
      // AMC name (no semicolon)
      if (!trimmed.contains(';')) {
        currentAmc = trimmed;
        continue;
      }
      
      // Fund data (contains semicolon)
      final parts = trimmed.split(';');
      if (parts.length < 6) continue;
      
      try {
        final schemeCode = parts[0].trim();
        final isinDivPayout = parts[1].trim();
        final isinDivReinvestment = parts[2].trim();
        final schemeName = parts[3].trim();
        final navStr = parts[4].trim();
        final navDateStr = parts[5].trim();
        
        // Skip if scheme code is a header or invalid
        if (schemeCode.isEmpty || 
            schemeName.isEmpty || 
            schemeCode.toLowerCase() == 'scheme code' ||
            navDateStr.toLowerCase() == 'date') {
          continue;
        }
        
        // Truncate scheme code to 50 characters (will update DB schema)
        final truncatedSchemeCode = schemeCode.length > 50 ? schemeCode.substring(0, 50) : schemeCode;
        
        final nav = navStr.isNotEmpty ? double.tryParse(navStr) : null;
        DateTime? navDate;
        
        if (navDateStr.isNotEmpty && navDateStr.toLowerCase() != 'date') {
          try {
            // Parse date format: DD-MMM-YYYY (e.g., 28-Jan-2025)
            navDate = DateFormat('dd-MMM-yyyy').parse(navDateStr);
          } catch (e) {
            // Silently skip invalid dates
            continue;
          }
        }
        
        funds.add({
          'scheme_code': truncatedSchemeCode,
          'isin_div_payout': isinDivPayout,
          'isin_div_reinvestment': isinDivReinvestment,
          'scheme_name': schemeName,
          'nav': nav,
          'nav_date': navDate?.toIso8601String(),
          'amc_name': currentAmc ?? 'Unknown',
        });
      } catch (e) {
        print('⚠️ Error parsing line: $trimmed - $e');
        continue;
      }
    }
    
    return funds;
  }
  
  /// Categorize fund based on scheme name
  Map<String, String?> categorizeFund(String schemeName) {
    final lower = schemeName.toLowerCase();
    
    // Equity Categories
    if (lower.contains('large cap') || lower.contains('bluechip')) {
      return {'fund_type': 'Equity', 'category': 'Large Cap'};
    } else if (lower.contains('mid cap') && !lower.contains('large')) {
      return {'fund_type': 'Equity', 'category': 'Mid Cap'};
    } else if (lower.contains('small cap')) {
      return {'fund_type': 'Equity', 'category': 'Small Cap'};
    } else if (lower.contains('multi cap') || lower.contains('multicap')) {
      return {'fund_type': 'Equity', 'category': 'Multi Cap'};
    } else if (lower.contains('flexi cap') || lower.contains('flexicap')) {
      return {'fund_type': 'Equity', 'category': 'Flexi Cap'};
    } else if (lower.contains('large & mid cap') || lower.contains('large and mid cap')) {
      return {'fund_type': 'Equity', 'category': 'Large & Mid Cap'};
    } else if (lower.contains('elss') || lower.contains('tax saver') || lower.contains('tax saving')) {
      return {'fund_type': 'Equity', 'category': 'ELSS'};
    } else if (_isSectoralFund(lower)) {
      return {'fund_type': 'Equity', 'category': 'Sectoral/Thematic'};
    } else if (lower.contains('dividend') && lower.contains('yield')) {
      return {'fund_type': 'Equity', 'category': 'Dividend Yield'};
    } else if (lower.contains('value') || lower.contains('contra')) {
      return {'fund_type': 'Equity', 'category': 'Value/Contra'};
    }
    
    // Debt Categories
    else if (lower.contains('liquid')) {
      return {'fund_type': 'Debt', 'category': 'Liquid'};
    } else if (lower.contains('ultra short')) {
      return {'fund_type': 'Debt', 'category': 'Ultra Short Duration'};
    } else if (lower.contains('low duration')) {
      return {'fund_type': 'Debt', 'category': 'Low Duration'};
    } else if (lower.contains('money market')) {
      return {'fund_type': 'Debt', 'category': 'Money Market'};
    } else if (lower.contains('short duration') || lower.contains('short term')) {
      return {'fund_type': 'Debt', 'category': 'Short Duration'};
    } else if (lower.contains('medium duration') || lower.contains('medium term')) {
      return {'fund_type': 'Debt', 'category': 'Medium Duration'};
    } else if (lower.contains('long duration') || lower.contains('long term')) {
      return {'fund_type': 'Debt', 'category': 'Long Duration'};
    } else if (lower.contains('dynamic bond') || lower.contains('income')) {
      return {'fund_type': 'Debt', 'category': 'Dynamic Bond'};
    } else if (lower.contains('corporate bond')) {
      return {'fund_type': 'Debt', 'category': 'Corporate Bond'};
    } else if (lower.contains('credit risk') || lower.contains('credit opportunities')) {
      return {'fund_type': 'Debt', 'category': 'Credit Risk'};
    } else if (lower.contains('banking and psu') || lower.contains('banking & psu')) {
      return {'fund_type': 'Debt', 'category': 'Banking & PSU'};
    } else if (lower.contains('gilt') || lower.contains('government securities')) {
      return {'fund_type': 'Debt', 'category': 'Gilt'};
    } else if (lower.contains('floater')) {
      return {'fund_type': 'Debt', 'category': 'Floater'};
    }
    
    // Hybrid Categories
    else if (lower.contains('conservative hybrid') || (lower.contains('conservative') && !lower.contains('aggressive'))) {
      return {'fund_type': 'Hybrid', 'category': 'Conservative Hybrid'};
    } else if (lower.contains('balanced hybrid') || (lower.contains('balanced') && !lower.contains('advantage'))) {
      return {'fund_type': 'Hybrid', 'category': 'Balanced Hybrid'};
    } else if (lower.contains('aggressive hybrid') || lower.contains('aggressive')) {
      return {'fund_type': 'Hybrid', 'category': 'Aggressive Hybrid'};
    } else if (lower.contains('multi asset') || lower.contains('multi-asset')) {
      return {'fund_type': 'Hybrid', 'category': 'Multi-Asset'};
    } else if (lower.contains('arbitrage')) {
      return {'fund_type': 'Hybrid', 'category': 'Arbitrage'};
    } else if (lower.contains('equity savings')) {
      return {'fund_type': 'Hybrid', 'category': 'Equity Savings'};
    }
    
    // Other Categories
    else if (lower.contains('index') && lower.contains('fund')) {
      return {'fund_type': 'Other', 'category': 'Index Fund'};
    } else if (lower.contains('etf')) {
      return {'fund_type': 'Other', 'category': 'ETF'};
    } else if (lower.contains('fund of fund') || lower.contains('fof')) {
      return {'fund_type': 'Other', 'category': 'Fund of Funds'};
    }
    
    // Default to 'Other' if we can't categorize (to satisfy DB constraint)
    return {'fund_type': 'Other', 'category': 'Other'};
  }
  
  bool _isSectoralFund(String lower) {
    final sectors = [
      'banking', 'pharma', 'technology', 'infrastructure', 'auto',
      'fmcg', 'energy', 'consumption', 'it', 'healthcare', 'financial',
      'real estate', 'telecom', 'media', 'retail', 'agriculture'
    ];
    return sectors.any((sector) => lower.contains(sector));
  }
}

