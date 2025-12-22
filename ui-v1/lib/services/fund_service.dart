import 'dart:math' as math;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/fund_models.dart';
import 'amfi_data_service.dart';

/// Service for managing fund data operations
class FundService {
  final _supabase = Supabase.instance.client;
  final _amfiService = AmfiDataService();
  
  /// Sync AMFI data to database
  Future<void> syncAmfiData() async {
    try {
      // Verify user is authenticated
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated. Please log in to sync fund data.');
      }
      
      print('🔄 Starting AMFI data sync for user: ${user.id}...');
      
      final amfiData = await _amfiService.fetchAmfiNavData();
      print('📊 Fetched ${amfiData.length} funds from AMFI');
      
      // Process in batches
      const batchSize = 100;
      int successCount = 0;
      int errorCount = 0;
      
      for (int i = 0; i < amfiData.length; i += batchSize) {
        final batch = amfiData.skip(i).take(batchSize).toList();
        try {
          await _processBatch(batch);
          successCount += batch.length;
          print('✅ Processed batch ${i ~/ batchSize + 1}/${(amfiData.length / batchSize).ceil()} (${successCount} successful)');
        } catch (e) {
          errorCount += batch.length;
          print('⚠️ Error processing batch ${i ~/ batchSize + 1}: $e');
          // Continue with next batch even if this one fails
        }
      }
      
      print('✅ AMFI data sync completed: $successCount successful, $errorCount errors');
      
      if (errorCount > 0 && successCount == 0) {
        throw Exception('All fund syncs failed due to RLS policies. Please run migration: 20250131_fix_fund_bank_rls_policies.sql in Supabase SQL Editor');
      }
    } catch (e) {
      print('❌ Error syncing AMFI data: $e');
      rethrow;
    }
  }
  
  Future<void> _processBatch(List<Map<String, dynamic>> batch) async {
    for (final fundData in batch) {
      try {
        // Upsert fund master
        final category = _amfiService.categorizeFund(fundData['scheme_name'] as String);
        
        // Ensure scheme_code is not too long (truncate to 50 chars)
        final schemeCode = (fundData['scheme_code'] as String? ?? '').length > 50 
            ? (fundData['scheme_code'] as String).substring(0, 50)
            : (fundData['scheme_code'] as String? ?? '');
        
        if (schemeCode.isEmpty) {
          continue; // Skip if no valid scheme code
        }
        
        await _supabase.from('fund_master').upsert({
          'scheme_code': schemeCode,
          'scheme_name': fundData['scheme_name'],
          'amc_name': fundData['amc_name'],
          'category': category['category'],
          'sub_category': category['category'],
          'fund_type': category['fund_type'],
          'isin': fundData['isin_div_payout'] ?? fundData['isin_div_reinvestment'],
          'is_active': true,
          'updated_at': DateTime.now().toIso8601String(),
        });
        
        // Insert NAV if available (upsert to avoid duplicates)
        if (fundData['nav'] != null && fundData['nav_date'] != null) {
          await _supabase.from('nav_history').upsert({
            'scheme_code': schemeCode,
            'nav_date': fundData['nav_date'],
            'nav_value': fundData['nav'],
          }, onConflict: 'scheme_code,nav_date');
        }
      } catch (e) {
        print('⚠️ Error processing fund ${fundData['scheme_code']}: $e');
        continue;
      }
    }
  }
  
  /// Get all funds with optional filters
  Future<List<FundMaster>> getFunds({
    String? category,
    String? fundType,
    String? amcName,
    bool? isActive,
    String? searchQuery,
    int? limit,
    int? offset,
  }) async {
    try {
      dynamic query = _supabase.from('fund_master').select();
      
      if (category != null) {
        query = query.eq('category', category);
      }
      if (fundType != null) {
        query = query.eq('fund_type', fundType);
      }
      if (amcName != null) {
        query = query.eq('amc_name', amcName);
      }
      if (isActive != null) {
        query = query.eq('is_active', isActive);
      }
      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.or('scheme_name.ilike.%$searchQuery%,amc_name.ilike.%$searchQuery%');
      }
      
      query = query.order('scheme_name');
      
      if (limit != null) {
        query = query.limit(limit);
      }
      if (offset != null) {
        final end = offset + (limit ?? 50) - 1;
        query = query.range(offset, end);
      }
      
      final response = await query;
      return (response as List).map((json) => FundMaster.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      print('❌ Error fetching funds: $e');
      rethrow;
    }
  }
  
  /// Get fund detail with all related data
  Future<FundDetail?> getFundDetail(String schemeCode) async {
    try {
      // Get fund master
      final fundResponse = await _supabase
          .from('fund_master')
          .select()
          .eq('scheme_code', schemeCode)
          .maybeSingle();
      
      if (fundResponse == null) return null;
      
      final fund = FundMaster.fromJson(fundResponse as Map<String, dynamic>);
      
      // Get latest NAV and previous NAV for change calculation
      final navHistory = await getNavHistory(schemeCode, limit: 2);
      NavHistory? latestNav;
      
      if (navHistory.isNotEmpty) {
        latestNav = navHistory[0];
      }
      
      // Get latest performance
      final perfResponse = await _supabase
          .from('fund_performance')
          .select()
          .eq('scheme_code', schemeCode)
          .order('as_of_date', ascending: false)
          .limit(1)
          .maybeSingle();
      
      FundPerformance? performance;
      if (perfResponse != null) {
        performance = FundPerformance.fromJson(perfResponse);
      } else {
        // Calculate performance if not available
        performance = await calculatePerformance(schemeCode);
      }
      
      // Get latest metrics
      final metricsResponse = await _supabase
          .from('fund_metrics')
          .select()
          .eq('scheme_code', schemeCode)
          .order('as_of_date', ascending: false)
          .limit(1)
          .maybeSingle();
      
      FundMetrics? metrics;
      if (metricsResponse != null) {
        metrics = FundMetrics.fromJson(metricsResponse);
      }
      
      // Get risk profile
      final riskResponse = await _supabase
          .from('fund_risk_profile')
          .select()
          .eq('scheme_code', schemeCode)
          .order('as_of_date', ascending: false)
          .limit(1)
          .maybeSingle();
      
      RiskProfile? riskProfile;
      if (riskResponse != null) {
        riskProfile = RiskProfile.fromJson(riskResponse);
      }
      
      // Get top holdings
      final holdingsResponse = await _supabase
          .from('portfolio_holdings')
          .select()
          .eq('scheme_code', schemeCode)
          .order('as_of_date', ascending: false)
          .limit(50);
      
      List<PortfolioHolding>? topHoldings;
      final holdingsList = holdingsResponse as List?;
      if (holdingsList != null && holdingsList.isNotEmpty) {
        final latestDate = (holdingsList[0] as Map<String, dynamic>)['as_of_date'];
        final latestHoldings = holdingsList
            .where((h) => (h as Map<String, dynamic>)['as_of_date'] == latestDate)
            .toList();
        topHoldings = latestHoldings
            .map((h) => PortfolioHolding.fromJson(h as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => b.percentage.compareTo(a.percentage));
        topHoldings = topHoldings.take(10).toList();
      }
      
      // Get asset allocation
      final assetAllocResponse = await _supabase
          .from('asset_allocation')
          .select()
          .eq('scheme_code', schemeCode)
          .order('as_of_date', ascending: false)
          .limit(20);
      
      List<AssetAllocation>? assetAllocation;
      if (assetAllocResponse != null && (assetAllocResponse as List).isNotEmpty) {
        final latestDate = ((assetAllocResponse as List)[0] as Map<String, dynamic>)['as_of_date'];
        final latestAssets = (assetAllocResponse as List)
            .where((a) => (a as Map<String, dynamic>)['as_of_date'] == latestDate)
            .toList();
        assetAllocation = latestAssets
            .map((a) => AssetAllocation.fromJson(a as Map<String, dynamic>))
            .toList();
      }
      
      // Get sector allocation
      final sectorAllocResponse = await _supabase
          .from('sector_allocation')
          .select()
          .eq('scheme_code', schemeCode)
          .order('as_of_date', ascending: false)
          .limit(30);
      
      List<SectorAllocation>? sectorAllocation;
      if (sectorAllocResponse != null && (sectorAllocResponse as List).isNotEmpty) {
        final latestDate = ((sectorAllocResponse as List)[0] as Map<String, dynamic>)['as_of_date'];
        final latestSectors = (sectorAllocResponse as List)
            .where((s) => (s as Map<String, dynamic>)['as_of_date'] == latestDate)
            .toList();
        sectorAllocation = latestSectors
            .map((s) => SectorAllocation.fromJson(s as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => b.percentage.compareTo(a.percentage));
      }
      
      // Get fund managers
      final managersResponse = await _supabase
          .from('scheme_managers')
          .select('*, fund_managers(*)')
          .eq('scheme_code', schemeCode)
          .order('start_date', ascending: false);
      
      List<FundManager>? managers;
      if (managersResponse != null && (managersResponse as List).isNotEmpty) {
        // Extract unique managers
        final managerIds = <String>{};
        final managerList = <FundManager>[];
        for (final sm in managersResponse as List) {
          final smData = sm as Map<String, dynamic>;
          final fmData = smData['fund_managers'] as Map<String, dynamic>?;
          if (fmData != null) {
            final managerId = fmData['manager_id'] as String?;
            if (managerId != null && !managerIds.contains(managerId)) {
              managerIds.add(managerId);
              managerList.add(FundManager.fromJson(fmData));
            }
          }
        }
        managers = managerList;
      }
      
      // Get primary benchmark
      final benchmarkResponse = await _supabase
          .from('scheme_benchmarks')
          .select('*, benchmarks(*)')
          .eq('scheme_code', schemeCode)
          .eq('is_primary', true)
          .limit(1)
          .maybeSingle();
      
      Benchmark? primaryBenchmark;
      if (benchmarkResponse != null) {
        final bmData = (benchmarkResponse as Map<String, dynamic>)['benchmarks'] as Map<String, dynamic>?;
        if (bmData != null) {
          primaryBenchmark = Benchmark.fromJson(bmData);
        }
      }
      
      return FundDetail(
        fund: fund,
        performance: performance,
        metrics: metrics,
        riskProfile: riskProfile,
        topHoldings: topHoldings,
        assetAllocation: assetAllocation,
        sectorAllocation: sectorAllocation,
        managers: managers,
        primaryBenchmark: primaryBenchmark,
        latestNav: latestNav,
      );
    } catch (e) {
      print('❌ Error fetching fund detail: $e');
      return null;
    }
  }
  
  /// Get NAV history for a fund
  Future<List<NavHistory>> getNavHistory(
    String schemeCode, {
    DateTime? fromDate,
    DateTime? toDate,
    int? limit,
  }) async {
    try {
      dynamic query = _supabase
          .from('nav_history')
          .select()
          .eq('scheme_code', schemeCode);
      
      if (fromDate != null) {
        query = query.gte('nav_date', fromDate.toIso8601String().split('T')[0]);
      }
      if (toDate != null) {
        query = query.lte('nav_date', toDate.toIso8601String().split('T')[0]);
      }
      
      // Order by nav_date DESC to get latest first
      query = query.order('nav_date', ascending: false);
      
      if (limit != null) {
        query = query.limit(limit);
      }
      
      final response = await query;
      final navList = (response as List)
          .map((json) => NavHistory.fromJson(json as Map<String, dynamic>))
          .toList();
      
      // Log the latest NAV date for debugging
      if (navList.isNotEmpty) {
        print('📊 Latest NAV date for $schemeCode: ${navList[0].navDate}');
      } else {
        print('⚠️ No NAV history found for $schemeCode');
      }
      
      return navList;
    } catch (e) {
      print('❌ Error fetching NAV history: $e');
      rethrow;
    }
  }
  
  /// Calculate returns for various periods
  Future<FundPerformance?> calculatePerformance(String schemeCode) async {
    try {
      final navHistory = await getNavHistory(schemeCode, limit: 2000);
      if (navHistory.isEmpty) {
        print('⚠️ No NAV history for $schemeCode');
        return null;
      }
      
      navHistory.sort((a, b) => a.navDate.compareTo(b.navDate));
      final latestNav = navHistory.last;
      final latestDate = latestNav.navDate;
      
      print('📊 Calculating performance for $schemeCode: ${navHistory.length} NAV records, latest: ${latestNav.navValue} on $latestDate');
      
      final periods = {
        '1m': 30,
        '3m': 90,
        '6m': 180,
        '1y': 365,
        '3y': 1095,
        '5y': 1825,
        '10y': 3650,
      };
      
      final performance = <String, double?>{};
      
      for (final entry in periods.entries) {
        final targetDate = latestDate.subtract(Duration(days: entry.value));
        final pastNav = navHistory
            .where((n) => n.navDate.isBefore(targetDate) || n.navDate.isAtSameMomentAs(targetDate))
            .lastOrNull;
        
        if (pastNav != null) {
          try {
            if (entry.value <= 365) {
              // Absolute return
              final ret = ((latestNav.navValue / pastNav.navValue) - 1) * 100;
              performance['return_${entry.key}'] = ret;
              print('  ✓ ${entry.key}: ${ret.toStringAsFixed(2)}% (from ${pastNav.navValue} to ${latestNav.navValue})');
            } else {
              // CAGR
              final years = entry.value / 365.25;
              final ratio = latestNav.navValue / pastNav.navValue;
              final ret = (math.pow(ratio, 1 / years).toDouble() - 1) * 100;
              performance['return_${entry.key}'] = ret;
              print('  ✓ ${entry.key}: ${ret.toStringAsFixed(2)}% CAGR');
            }
          } catch (e) {
            print('  ✗ Error calculating ${entry.key}: $e');
          }
        } else {
          print('  ✗ No NAV data for ${entry.key} period');
        }
      }
      
      // Calculate since inception if launch date is available
      final fundResponse = await _supabase
          .from('fund_master')
          .select('launch_date')
          .eq('scheme_code', schemeCode)
          .maybeSingle();
      
      if (fundResponse != null) {
        final launchDateStr = (fundResponse as Map<String, dynamic>)['launch_date'] as String?;
        if (launchDateStr != null) {
          final launchDate = DateTime.parse(launchDateStr);
          final firstNav = navHistory.firstWhere(
            (n) => n.navDate.isAfter(launchDate.subtract(const Duration(days: 30))),
            orElse: () => navHistory.first,
          );
          if (firstNav.navDate.isBefore(latestNav.navDate)) {
            final years = latestNav.navDate.difference(firstNav.navDate).inDays / 365.25;
            if (years > 0) {
              final ratio = latestNav.navValue / firstNav.navValue;
              final ret = (math.pow(ratio, 1 / years).toDouble() - 1) * 100;
              performance['return_since_inception'] = ret;
            }
          }
        }
      }
      
      if (performance.isEmpty) {
        print('⚠️ No performance data calculated for $schemeCode');
        return null;
      }
      
      // Upsert performance
      final upsertData = {
        'scheme_code': schemeCode,
        'as_of_date': latestDate.toIso8601String().split('T')[0],
        ...performance,
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      print('💾 Upserting performance data: ${upsertData.keys}');
      
      await _supabase.from('fund_performance').upsert(upsertData);
      
      final perfResponse = await _supabase
          .from('fund_performance')
          .select()
          .eq('scheme_code', schemeCode)
          .eq('as_of_date', latestDate.toIso8601String().split('T')[0])
          .maybeSingle();
      
      if (perfResponse != null) {
        final perf = FundPerformance.fromJson(perfResponse);
        print('✅ Performance saved: 1M=${perf.return1m}, 6M=${perf.return6m}, 1Y=${perf.return1y}');
        return perf;
      }
      return null;
    } catch (e) {
      print('❌ Error calculating performance: $e');
      return null;
    }
  }
  
  /// Get bulk performance data for multiple funds
  Future<Map<String, FundPerformance?>> getBulkPerformanceData(List<String> schemeCodes) async {
    if (schemeCodes.isEmpty) return {};
    
    try {
      // Load performance data in bulk
      final perfResponse = await _supabase
          .from('fund_performance')
          .select()
          .inFilter('scheme_code', schemeCodes)
          .order('as_of_date', ascending: false);
      
      // Group by scheme_code and get latest for each
      final perfMap = <String, FundPerformance>{};
      for (final perf in (perfResponse as List)) {
        final perfData = perf as Map<String, dynamic>;
        final code = perfData['scheme_code'] as String;
        if (!perfMap.containsKey(code)) {
          try {
            final perfObj = FundPerformance.fromJson(perfData);
            perfMap[code] = perfObj;
            print('📈 Loaded performance for $code: 1Y=${perfObj.return1y}%');
          } catch (e) {
            print('⚠️ Error parsing performance for $code: $e');
          }
        }
      }
      
      print('📊 Found existing performance data for ${perfMap.length}/${schemeCodes.length} funds');
      
      // Calculate performance for funds that don't have it (calculate for all missing funds)
      final missingCodes = schemeCodes.where((code) => !perfMap.containsKey(code)).toList();
      print('📊 Calculating performance for ${missingCodes.length} funds without existing data...');
      
      // Process in batches to avoid overwhelming the system
      const batchSize = 20;
      for (int i = 0; i < missingCodes.length; i += batchSize) {
        final batch = missingCodes.skip(i).take(batchSize).toList();
        await Future.wait(
          batch.map((code) async {
            try {
              final calculated = await calculatePerformance(code);
              if (calculated != null) {
                perfMap[code] = calculated;
              }
            } catch (e) {
              print('⚠️ Failed to calculate performance for $code: $e');
              // Skip if calculation fails
            }
          }),
        );
        print('✅ Calculated performance for batch ${i ~/ batchSize + 1}/${(missingCodes.length / batchSize).ceil()}');
      }
      
      // Return map with all codes (null for missing)
      final result = <String, FundPerformance?>{};
      for (final code in schemeCodes) {
        result[code] = perfMap[code];
      }
      
      return result;
    } catch (e) {
      print('❌ Error loading bulk performance: $e');
      return {};
    }
  }
  
  /// Get bulk NAV data for multiple funds
  Future<Map<String, NavHistory?>> getBulkNavData(List<String> schemeCodes) async {
    if (schemeCodes.isEmpty) return {};
    
    try {
      // Load latest NAV for each fund in bulk
      final navResponse = await _supabase
          .from('nav_history')
          .select()
          .inFilter('scheme_code', schemeCodes)
          .order('nav_date', ascending: false);
      
      final navMap = <String, NavHistory>{};
      for (final nav in (navResponse as List)) {
        final navData = nav as Map<String, dynamic>;
        final code = navData['scheme_code'] as String;
        if (!navMap.containsKey(code)) {
          navMap[code] = NavHistory.fromJson(navData);
        }
      }
      
      // Return map with all codes (null for missing)
      final result = <String, NavHistory?>{};
      for (final code in schemeCodes) {
        result[code] = navMap[code];
      }
      
      return result;
    } catch (e) {
      print('❌ Error loading bulk NAV: $e');
      return {};
    }
  }
  
  /// Add fund to watchlist
  Future<void> addToWatchlist(String schemeCode) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');
      
      final mfdResponse = await _supabase
          .from('mfds')
          .select('id')
          .eq('user_id', user.id)
          .single();
      
      final mfdData = mfdResponse as Map<String, dynamic>;
      if (mfdData['id'] == null) throw Exception('MFD profile not found');
      
      await _supabase.from('fund_watchlist').upsert({
        'mfd_id': mfdData['id'],
        'scheme_code': schemeCode,
      });
    } catch (e) {
      print('❌ Error adding to watchlist: $e');
      rethrow;
    }
  }
  
  /// Remove fund from watchlist
  Future<void> removeFromWatchlist(String schemeCode) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');
      
      final mfdResponse = await _supabase
          .from('mfds')
          .select('id')
          .eq('user_id', user.id)
          .single();
      
      final mfdData = mfdResponse as Map<String, dynamic>;
      if (mfdData['id'] == null) throw Exception('MFD profile not found');
      
      await _supabase
          .from('fund_watchlist')
          .delete()
          .eq('mfd_id', mfdData['id'])
          .eq('scheme_code', schemeCode);
    } catch (e) {
      print('❌ Error removing from watchlist: $e');
      rethrow;
    }
  }
  
  /// Get watchlist funds
  Future<List<FundMaster>> getWatchlist() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');
      
      final mfdResponse = await _supabase
          .from('mfds')
          .select('id')
          .eq('user_id', user.id)
          .single();
      
      final mfdData = mfdResponse as Map<String, dynamic>;
      if (mfdData['id'] == null) throw Exception('MFD profile not found');
      
      final watchlistResponse = await _supabase
          .from('fund_watchlist')
          .select('scheme_code')
          .eq('mfd_id', mfdData['id']);
      
      final watchlistList = watchlistResponse as List;
      if (watchlistList.isEmpty) return [];
      
      final schemeCodes = watchlistList
          .map((w) => (w as Map<String, dynamic>)['scheme_code'] as String)
          .toList();
      
      final fundsResponse = await _supabase
          .from('fund_master')
          .select()
          .inFilter('scheme_code', schemeCodes);
      
      return (fundsResponse as List)
          .map((json) => FundMaster.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error fetching watchlist: $e');
      rethrow;
    }
  }
  
  /// Get NAV change (for display)
  Future<Map<String, double?>> getNavChange(String schemeCode) async {
    try {
      final navHistory = await getNavHistory(schemeCode, limit: 2);
      if (navHistory.length < 2) {
        return {'change': null, 'changePercent': null};
      }
      
      final latest = navHistory[0];
      final previous = navHistory[1];
      final change = latest.navValue - previous.navValue;
      final changePercent = (change / previous.navValue) * 100;
      
      return {'change': change, 'changePercent': changePercent};
    } catch (e) {
      return {'change': null, 'changePercent': null};
    }
  }
  
  /// Get similar funds (same category/type, excluding current fund)
  Future<List<FundMaster>> getSimilarFunds(String schemeCode, {int limit = 10}) async {
    try {
      // Get current fund details
      final currentFund = await _supabase
          .from('fund_master')
          .select()
          .eq('scheme_code', schemeCode)
          .maybeSingle();
      
      if (currentFund == null) return [];
      
      final fund = FundMaster.fromJson(currentFund as Map<String, dynamic>);
      
      // Find similar funds (same category and fund type)
      dynamic query = _supabase
          .from('fund_master')
          .select()
          .eq('is_active', true)
          .neq('scheme_code', schemeCode);
      
      if (fund.category != null) {
        query = query.eq('category', fund.category);
      }
      if (fund.fundType != null) {
        query = query.eq('fund_type', fund.fundType);
      }
      
      query = query.order('scheme_name').limit(limit);
      
      final response = await query;
      return (response as List)
          .map((json) => FundMaster.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error fetching similar funds: $e');
      return [];
    }
  }
}
