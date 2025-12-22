import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/fund_models.dart';
import '../../services/fund_service.dart';
import 'fund_detail_screen.dart';

/// Fund Search and Filter Screen
class FundSearchScreen extends ConsumerStatefulWidget {
  final String? initialCategory;
  
  const FundSearchScreen({super.key, this.initialCategory});

  @override
  ConsumerState<FundSearchScreen> createState() => _FundSearchScreenState();
}

class _FundSearchScreenState extends ConsumerState<FundSearchScreen> {
  final _searchController = TextEditingController();
  final _fundService = FundService();
  final ScrollController _scrollController = ScrollController();
  
  String _selectedTab = 'Equity'; // Default tab
  String? _selectedSubCategory;
  bool _isLoading = false;
  List<FundMaster> _funds = [];
  Map<String, List<FundMaster>> _groupedFunds = {};
  Map<String, FundPerformance?> _fundPerformanceMap = {}; // Cache performance data
  Map<String, NavHistory?> _fundNavMap = {}; // Cache NAV data
  Set<String> _loggedMissingFunds = {}; // Track logged missing funds
  String _sortBy = '1Y'; // Default sort by 1Y returns

  // Dark Bloomberg theme colors
  Color get _bg => const Color(0xFF050712);
  Color get _cardDark => const Color(0xFF0C1020);
  Color get _cardMid => const Color(0xFF12172B);
  Color get _accentBlue => const Color(0xFF00D4FF);
  Color get _accentGreen => const Color(0xFF00E676);
  Color get _accentRed => const Color(0xFFFF4C4C);
  Color get _accentAmber => const Color(0xFFF5B93A);
  
  // Category tabs matching the image
  final List<String> _categoryTabs = [
    'Equity',
    'Equity-Focused',
    'Debt Long Term',
    'Debt Short Term',
    'Hybrid',
    'Tax-saving',
  ];
  
  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null) {
      _selectedTab = _mapCategoryToTab(widget.initialCategory!);
    }
    _loadFunds();
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
  
  String _mapCategoryToTab(String category) {
    if (category.contains('Equity') || category.contains('Large') || category.contains('Mid') || category.contains('Small')) {
      return 'Equity';
    } else if (category.contains('Debt')) {
      return 'Debt Long Term';
    } else if (category.contains('Hybrid')) {
      return 'Hybrid';
    } else if (category.contains('ELSS') || category.contains('Tax')) {
      return 'Tax-saving';
    }
    return 'Equity';
  }
  
  Future<void> _loadFunds() async {
    setState(() => _isLoading = true);
    // Clear previous cache
    _fundPerformanceMap.clear();
    _fundNavMap.clear();
    _loggedMissingFunds.clear();
    
    try {
      // Map tab to fund type and category
      String? fundType;
      String? category;
      
      switch (_selectedTab) {
        case 'Equity':
          fundType = 'Equity';
          break;
        case 'Equity-Focused':
          fundType = 'Equity';
          category = 'Sectoral/Thematic';
          break;
        case 'Debt Long Term':
          fundType = 'Debt';
          break;
        case 'Debt Short Term':
          fundType = 'Debt';
          break;
        case 'Hybrid':
          fundType = 'Hybrid';
          break;
        case 'Tax-saving':
          fundType = 'Equity';
          category = 'ELSS';
          break;
      }
      
      final funds = await _fundService.getFunds(
        category: category,
        fundType: fundType,
        searchQuery: _searchController.text.isEmpty ? null : _searchController.text,
        limit: 500,
      );
      
      // Group funds by sub-category
      final grouped = <String, List<FundMaster>>{};
      for (final fund in funds) {
        final subCat = fund.subCategory ?? fund.category ?? 'Other';
        if (!grouped.containsKey(subCat)) {
          grouped[subCat] = [];
        }
        grouped[subCat]!.add(fund);
      }
      
      // Load performance data in bulk for all funds
      await _loadBulkPerformanceData(funds);
      
      // Sort funds within each group by 1Y returns
      for (final key in grouped.keys) {
        grouped[key]!.sort((a, b) {
          final aPerf = _fundPerformanceMap[a.schemeCode];
          final bPerf = _fundPerformanceMap[b.schemeCode];
          final aReturn = aPerf?.return1y ?? 0;
          final bReturn = bPerf?.return1y ?? 0;
          return bReturn.compareTo(aReturn);
        });
      }
      
      setState(() {
        _funds = funds;
        _groupedFunds = grouped;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading funds: $e')),
        );
      }
    }
  }
  
  Future<void> _recalculateAllPerformance() async {
    try {
      // Get all funds and recalculate performance
      final allFunds = await _fundService.getFunds(limit: 1000);
      print('🔄 Recalculating performance for ${allFunds.length} funds...');
      
      const batchSize = 10;
      for (int i = 0; i < allFunds.length; i += batchSize) {
        final batch = allFunds.skip(i).take(batchSize).toList();
        await Future.wait(
          batch.map((fund) => _fundService.calculatePerformance(fund.schemeCode)),
        );
        print('✅ Recalculated batch ${i ~/ batchSize + 1}/${(allFunds.length / batchSize).ceil()}');
      }
    } catch (e) {
      print('❌ Error recalculating performance: $e');
    }
  }
  
  Future<void> _loadBulkPerformanceData(List<FundMaster> funds) async {
    if (funds.isEmpty) return;
    
    try {
      final schemeCodes = funds.map((f) => f.schemeCode).toList();
      print('📊 Loading performance data for ${schemeCodes.length} funds...');
      
      // Load performance data in bulk using the service
      final perfMap = await _fundService.getBulkPerformanceData(schemeCodes);
      
      // Store in map
      int loadedCount = 0;
      int withDataCount = 0;
      for (final fund in funds) {
        final perf = perfMap[fund.schemeCode];
        _fundPerformanceMap[fund.schemeCode] = perf;
        if (perf != null) {
          loadedCount++;
          if (perf.return1y != null) withDataCount++;
        }
      }
      
      print('✅ Loaded performance data for $loadedCount/${schemeCodes.length} funds (${withDataCount} with 1Y data)');
      
      // Load latest NAV for each fund in bulk
      final navMap = await _fundService.getBulkNavData(schemeCodes);
      
      for (final fund in funds) {
        _fundNavMap[fund.schemeCode] = navMap[fund.schemeCode];
      }
    } catch (e) {
      print('❌ Error loading bulk performance data: $e');
    }
  }
  
  Future<void> _sortFunds(String sortBy) async {
    setState(() {
      _sortBy = sortBy;
    });
    
    // Re-group and sort using cached performance data
    final grouped = <String, List<FundMaster>>{};
    
    for (final fund in _funds) {
      final subCat = fund.subCategory ?? fund.category ?? 'Other';
      if (!grouped.containsKey(subCat)) {
        grouped[subCat] = [];
      }
      grouped[subCat]!.add(fund);
    }
    
    // Sort each group using cached data
    for (final key in grouped.keys) {
      grouped[key]!.sort((a, b) {
        if (sortBy == 'rank') {
          // Sort by CRISIL rating (higher rating first)
          final aRating = _calculateCrisilRating(_fundPerformanceMap[a.schemeCode]);
          final bRating = _calculateCrisilRating(_fundPerformanceMap[b.schemeCode]);
          if (aRating != bRating) {
            return bRating.compareTo(aRating); // Higher rating first
          }
          // If same rating, sort by 1Y return
          final aPerf = _fundPerformanceMap[a.schemeCode];
          final bPerf = _fundPerformanceMap[b.schemeCode];
          final aReturn = aPerf?.return1y ?? 0;
          final bReturn = bPerf?.return1y ?? 0;
          return bReturn.compareTo(aReturn);
        }
        
        final aPerf = _fundPerformanceMap[a.schemeCode];
        final bPerf = _fundPerformanceMap[b.schemeCode];
        double aValue = 0;
        double bValue = 0;
        
        switch (sortBy) {
          case '1M':
            aValue = aPerf?.return1m ?? 0;
            bValue = bPerf?.return1m ?? 0;
            break;
          case '6M':
            aValue = aPerf?.return6m ?? 0;
            bValue = bPerf?.return6m ?? 0;
            break;
          case '1Y':
            aValue = aPerf?.return1y ?? 0;
            bValue = bPerf?.return1y ?? 0;
            break;
          case '3Y':
            aValue = aPerf?.return3y ?? 0;
            bValue = bPerf?.return3y ?? 0;
            break;
          case '5Y':
            aValue = aPerf?.return5y ?? 0;
            bValue = bPerf?.return5y ?? 0;
            break;
        }
        
        return bValue.compareTo(aValue);
      });
    }
    
    setState(() {
      _groupedFunds = grouped;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          color: Colors.grey[300],
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/fund-bank');
            }
          },
          tooltip: 'Back',
        ),
        title: Row(
          children: [
            const Icon(Icons.search, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            const Text(
              'Fund Search',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.refresh, size: 20),
            color: _accentBlue,
            onPressed: _isLoading ? null : () async {
              setState(() => _isLoading = true);
              await _recalculateAllPerformance();
              await _loadFunds();
            },
            tooltip: 'Recalculate Performance Data',
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search by fund name or AMC...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey[300]),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        color: Colors.grey[400],
                        onPressed: () {
                          _searchController.clear();
                          _loadFunds();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: _accentBlue, width: 2),
                ),
                filled: true,
                fillColor: _cardDark,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (value) {
                setState(() {});
                _loadFunds();
              },
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Category Tabs
          _buildCategoryTabs(),
          
          // Info Banner
          _buildInfoBanner(),
          
          // Results Table
          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: _accentBlue,
                    ),
                  )
                : _funds.isEmpty
                    ? _buildEmptyState()
                    : _buildFundTable(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCategoryTabs() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: _cardDark,
        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.08), width: 1)),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categoryTabs.length,
        itemBuilder: (context, index) {
          final tab = _categoryTabs[index];
          final isSelected = _selectedTab == tab;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedTab = tab;
                _selectedSubCategory = null;
              });
              _loadFunds();
            },
            child: Container(
              margin: const EdgeInsets.only(right: 24),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected ? _accentBlue : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  tab,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? _accentBlue : Colors.grey[400],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildInfoBanner() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: _accentBlue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'This table displays funds with 4-star or 5-star ratings. Top performing funds sorted by 1Y returns.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[300],
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[500]),
          const SizedBox(height: 16),
          Text(
            'No funds found',
            style: TextStyle(fontSize: 18, color: Colors.grey[300]),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              setState(() {
                _selectedTab = 'Equity';
                _searchController.clear();
              });
              _loadFunds();
            },
            child: Text(
              'Clear Filters',
              style: TextStyle(color: _accentBlue),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFundTable() {
    if (_groupedFunds.isEmpty) {
      return _buildEmptyState();
    }
    
    final totalFunds = _funds.length;
    
    return Column(
      children: [
        // Fund Count and Table Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox.shrink(),
              Text(
                '$totalFunds funds',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[400],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        // Table Header
        _buildTableHeader(),
        
        // Table Content
        Expanded(
          child: SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _groupedFunds.entries.map((entry) {
                return _buildSubCategorySection(entry.key, entry.value);
              }).toList(),
            ),
          ),
        ),
        
        // Footer Links
        _buildFooterLinks(),
      ],
    );
  }
  
  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _cardDark,
        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.08), width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: _buildSortableHeader('Fund Name', 'name'),
          ),
          Expanded(
            flex: 1,
            child: _buildSortableHeader('Crisil Rank', 'rank'),
          ),
          Expanded(
            flex: 1,
            child: _buildSortableHeader('AUM (Cr)', 'aum'),
          ),
          Expanded(
            flex: 1,
            child: _buildSortableHeader('1M', '1M', onTap: () => _sortFunds('1M')),
          ),
          Expanded(
            flex: 1,
            child: _buildSortableHeader('6M', '6M', onTap: () => _sortFunds('6M')),
          ),
          Expanded(
            flex: 1,
            child: _buildSortableHeader('1Y', '1Y', onTap: () => _sortFunds('1Y'), isSelected: _sortBy == '1Y'),
          ),
          Expanded(
            flex: 1,
            child: _buildSortableHeader('3Y', '3Y', onTap: () => _sortFunds('3Y')),
          ),
          Expanded(
            flex: 1,
            child: _buildSortableHeader('5Y', '5Y', onTap: () => _sortFunds('5Y')),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSortableHeader(String label, String sortKey, {VoidCallback? onTap, bool isSelected = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isSelected ? _accentBlue : Colors.grey[300],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.swap_vert,
              size: 14,
              color: isSelected ? _accentBlue : Colors.grey[500],
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildSubCategorySection(String subCategory, List<FundMaster> funds) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sub-category Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: _cardMid,
            border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.08), width: 1)),
          ),
          child: Row(
            children: [
              Text(
                '$subCategory »',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Text(
                '${funds.length} funds',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[400],
                ),
              ),
            ],
          ),
        ),
        // Fund Rows
        ...funds.map((fund) => _buildFundTableRow(fund)),
      ],
    );
  }
  
  Widget _buildFundTableRow(FundMaster fund) {
    // Use cached performance data instead of FutureBuilder
    final performance = _fundPerformanceMap[fund.schemeCode];
    final crisilRating = _calculateCrisilRating(performance);
    
    // Debug: Log if performance is missing
    if (performance == null && mounted) {
      // Only log once per fund to avoid spam
      if (!_loggedMissingFunds.contains(fund.schemeCode)) {
        _loggedMissingFunds.add(fund.schemeCode);
        print('⚠️ No performance data for ${fund.schemeName} (${fund.schemeCode})');
      }
    }
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push('/fund-bank/${fund.schemeCode}'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: _cardDark,
            border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05), width: 1)),
          ),
          child: Row(
            children: [
              // Fund Name
              Expanded(
                flex: 3,
                child: Text(
                  fund.schemeName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // CRISIL Rank
              Expanded(
                flex: 1,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$crisilRating',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(Icons.star, size: 12, color: _accentAmber),
                  ],
                ),
              ),
              // AUM (placeholder - would need to fetch from fund metrics)
              Expanded(
                flex: 1,
                child: Text(
                  '—',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[400],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              // 1M Return
              Expanded(
                flex: 1,
                child: _buildReturnCell(performance?.return1m),
              ),
              // 6M Return
              Expanded(
                flex: 1,
                child: _buildReturnCell(performance?.return6m),
              ),
              // 1Y Return
              Expanded(
                flex: 1,
                child: _buildReturnCell(performance?.return1y, isHighlighted: true),
              ),
              // 3Y Return
              Expanded(
                flex: 1,
                child: _buildReturnCell(performance?.return3y),
              ),
              // 5Y Return
              Expanded(
                flex: 1,
                child: _buildReturnCell(performance?.return5y),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildReturnCell(double? returnValue, {bool isHighlighted = false}) {
    if (returnValue == null || returnValue == 0) {
      return Text(
        '—',
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[500],
        ),
        textAlign: TextAlign.center,
      );
    }
    
    final isPositive = returnValue > 0;
    final color = isPositive ? _accentGreen : _accentRed;
    return Text(
      '${isPositive ? '+' : ''}${returnValue.toStringAsFixed(2)}%',
      style: TextStyle(
        fontSize: 12,
        fontWeight: isHighlighted ? FontWeight.w600 : FontWeight.w500,
        color: color,
      ),
      textAlign: TextAlign.center,
    );
  }
  
  int _calculateCrisilRating(FundPerformance? performance) {
    if (performance?.return1y == null) return 4;
    final return1y = performance!.return1y!;
    // Simple logic: > 20% = 5 stars, > 10% = 4 stars
    if (return1y > 20) return 5;
    if (return1y > 10) return 4;
    return 3;
  }
  
  Widget _buildFooterLinks() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _cardDark,
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => _sortFunds('1Y'),
            child: Text(
              'Top Performing Funds',
              style: TextStyle(
                fontSize: 12,
                color: _accentBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 16),
          TextButton(
            onPressed: () => _sortFunds('rank'),
            child: Text(
              'Top Ranked Funds',
              style: TextStyle(
                fontSize: 12,
                color: _accentBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildProfessionalFundCard(FundMaster fund) {
    return FutureBuilder<FundDetail?>(
      future: _fundService.getFundDetail(fund.schemeCode),
      builder: (context, snapshot) {
        final detail = snapshot.data;
        final latestNav = detail?.latestNav;
        final performance = detail?.performance;
        
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push('/fund-bank/${fund.schemeCode}'),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[200]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fund Icon/Logo
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          _getCategoryColor(fund.category ?? '').withOpacity(0.8),
                          _getCategoryColor(fund.category ?? '').withOpacity(0.6),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: _getCategoryColor(fund.category ?? '').withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        fund.schemeName[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Fund Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Fund Name
                        Text(
                          fund.schemeName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A1A),
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        
                        // AMC and Category
                        Row(
                          children: [
                            Icon(Icons.business, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                fund.amcName ?? 'Unknown AMC',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getCategoryColor(fund.category ?? '').withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                fund.category ?? 'N/A',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _getCategoryColor(fund.category ?? ''),
                                ),
                              ),
                            ),
                            if (fund.fundType != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  fund.fundType!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // NAV and Returns
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (latestNav != null) ...[
                        Text(
                          '₹${latestNav.navValue.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                      if (performance?.return1y != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: (performance!.return1y! > 0 ? Colors.green : Colors.red).shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: (performance.return1y! > 0 ? Colors.green : Colors.red).shade200,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                performance.return1y! > 0 ? Icons.trending_up : Icons.trending_down,
                                size: 14,
                                color: (performance.return1y! > 0 ? Colors.green : Colors.red).shade700,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${performance.return1y! > 0 ? '+' : ''}${performance.return1y!.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: (performance.return1y! > 0 ? Colors.green : Colors.red).shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '1Y Return',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[500],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ] else if (latestNav == null) ...[
                        Text(
                          'N/A',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[400],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  
  Color _getCategoryColor(String category) {
    if (category.contains('Equity') || category.contains('Large') || category.contains('Mid') || category.contains('Small')) {
      return Colors.green;
    } else if (category.contains('Debt') || category.contains('Liquid') || category.contains('Duration')) {
      return Colors.blue;
    } else if (category.contains('Hybrid')) {
      return Colors.orange;
    }
    return Colors.purple;
  }
}

