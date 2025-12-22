import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/fund_models.dart';
import '../../services/fund_service.dart';
import 'fund_search_screen.dart';

/// Fund Comparison Screen - Compare up to 4 funds side-by-side
class FundComparisonScreen extends ConsumerStatefulWidget {
  final List<String> initialSchemeCodes;
  
  const FundComparisonScreen({
    super.key,
    this.initialSchemeCodes = const [],
  });

  @override
  ConsumerState<FundComparisonScreen> createState() => _FundComparisonScreenState();
}

class _FundComparisonScreenState extends ConsumerState<FundComparisonScreen> {
  final _fundService = FundService();
  final List<String> _schemeCodes = [];
  final Map<String, FundDetail> _fundDetails = {};
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    _schemeCodes.addAll(widget.initialSchemeCodes);
    if (_schemeCodes.isNotEmpty) {
      _loadFundDetails();
    }
  }
  
  Future<void> _loadFundDetails() async {
    setState(() => _isLoading = true);
    try {
      for (final code in _schemeCodes) {
        final detail = await _fundService.getFundDetail(code);
        if (detail != null) {
          _fundDetails[code] = detail;
        }
      }
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading fund details: $e')),
        );
      }
    }
  }
  
  Future<void> _addFund() async {
    if (_schemeCodes.length >= 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum 4 funds can be compared')),
      );
      return;
    }
    
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FundSearchScreen(),
      ),
    );
    
    if (result != null && result is String) {
      if (!_schemeCodes.contains(result)) {
        setState(() => _schemeCodes.add(result));
        _loadFundDetails();
      }
    }
  }
  
  void _removeFund(String schemeCode) {
    setState(() {
      _schemeCodes.remove(schemeCode);
      _fundDetails.remove(schemeCode);
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Funds'),
        actions: [
          if (_schemeCodes.length < 4)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _addFund,
              tooltip: 'Add Fund',
            ),
        ],
      ),
      body: _schemeCodes.isEmpty
          ? _buildEmptyState()
          : _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _buildComparison(),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.compare_arrows, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'No funds selected',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Add funds to compare'),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _addFund,
            icon: const Icon(Icons.add),
            label: const Text('Add First Fund'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildComparison() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fund Headers
          _buildFundHeaders(),
          const SizedBox(height: 24),
          
          // Basic Info
          _buildSection('Basic Information', _buildBasicInfoTable()),
          const SizedBox(height: 24),
          
          // Returns
          _buildSection('Returns', _buildReturnsTable()),
          const SizedBox(height: 24),
          
          // Risk Metrics
          _buildSection('Risk Metrics', _buildRiskMetricsTable()),
          const SizedBox(height: 24),
          
          // Portfolio Overlap (if 2 funds)
          if (_schemeCodes.length == 2)
            _buildSection('Portfolio Overlap', _buildOverlapSection()),
        ],
      ),
    );
  }
  
  Widget _buildFundHeaders() {
    return Row(
      children: [
        const SizedBox(width: 120), // Space for labels
        ..._schemeCodes.map((code) {
          final detail = _fundDetails[code];
          return Expanded(
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            detail?.fund.schemeName ?? code,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 16),
                          onPressed: () => _removeFund(code),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    if (detail != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        detail.fund.category ?? 'N/A',
                        style: const TextStyle(fontSize: 10),
                      ),
                      if (detail.latestNav != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '₹${detail.latestNav!.navValue.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ],
    );
  }
  
  Widget _buildSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        content,
      ],
    );
  }
  
  Widget _buildBasicInfoTable() {
    return Card(
      child: Table(
        columnWidths: {
          0: const FixedColumnWidth(120),
          for (int i = 1; i <= _schemeCodes.length; i++)
            i: const FlexColumnWidth(1),
        },
        children: [
          _buildTableRow('AMC', (detail) => detail?.fund.amcName ?? 'N/A'),
          _buildTableRow('Category', (detail) => detail?.fund.category ?? 'N/A'),
          _buildTableRow('Fund Type', (detail) => detail?.fund.fundType ?? 'N/A'),
          _buildTableRow('AUM (Cr)', (detail) => detail?.metrics?.aum != null 
              ? '₹${detail!.metrics!.aum!.toStringAsFixed(2)}' 
              : 'N/A'),
          _buildTableRow('Expense Ratio', (detail) => detail?.metrics?.expenseRatio != null
              ? '${detail!.metrics!.expenseRatio}%'
              : 'N/A'),
          _buildTableRow('Min Investment', (detail) => detail?.metrics?.minimumInvestment != null
              ? '₹${detail!.metrics!.minimumInvestment!.toStringAsFixed(0)}'
              : 'N/A'),
        ],
      ),
    );
  }
  
  Widget _buildReturnsTable() {
    return Card(
      child: Table(
        columnWidths: {
          0: const FixedColumnWidth(120),
          for (int i = 1; i <= _schemeCodes.length; i++)
            i: const FlexColumnWidth(1),
        },
        children: [
          _buildTableRow('1 Year', (detail) {
            final ret = detail?.performance?.return1y;
            return ret != null ? _formatReturn(ret) : 'N/A';
          }),
          _buildTableRow('3 Years', (detail) {
            final ret = detail?.performance?.return3y;
            return ret != null ? _formatReturn(ret) : 'N/A';
          }),
          _buildTableRow('5 Years', (detail) {
            final ret = detail?.performance?.return5y;
            return ret != null ? _formatReturn(ret) : 'N/A';
          }),
        ],
      ),
    );
  }
  
  Widget _buildRiskMetricsTable() {
    return Card(
      child: Table(
        columnWidths: {
          0: const FixedColumnWidth(120),
          for (int i = 1; i <= _schemeCodes.length; i++)
            i: const FlexColumnWidth(1),
        },
        children: [
          _buildTableRow('Risk-o-meter', (detail) => detail?.riskProfile?.riskOMeter ?? 'N/A'),
          _buildTableRow('Sharpe Ratio', (detail) => detail?.metrics?.sharpeRatio != null
              ? detail!.metrics!.sharpeRatio!.toStringAsFixed(2)
              : 'N/A'),
          _buildTableRow('Std Deviation', (detail) => detail?.metrics?.standardDeviation != null
              ? '${detail!.metrics!.standardDeviation!.toStringAsFixed(2)}%'
              : 'N/A'),
          _buildTableRow('Beta', (detail) => detail?.metrics?.beta != null
              ? detail!.metrics!.beta!.toStringAsFixed(2)
              : 'N/A'),
        ],
      ),
    );
  }
  
  Widget _buildOverlapSection() {
    return FutureBuilder<PortfolioOverlap?>(
      future: _calculateOverlap(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (!snapshot.hasData) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Portfolio overlap data not available'),
            ),
          );
        }
        
        final overlap = snapshot.data!;
        
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  '${overlap.overlapPercentage.toStringAsFixed(2)}%',
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('Portfolio Overlap'),
                const SizedBox(height: 16),
                Text('${overlap.commonSecurities} common securities'),
                if (overlap.commonHoldings.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Common Holdings:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...overlap.commonHoldings.take(5).map((holding) => 
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(holding),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
  
  Future<PortfolioOverlap?> _calculateOverlap() async {
    if (_schemeCodes.length != 2) return null;
    
    try {
      final fund1 = _fundDetails[_schemeCodes[0]];
      final fund2 = _fundDetails[_schemeCodes[1]];
      
      if (fund1?.topHoldings == null || fund2?.topHoldings == null) {
        return null;
      }
      
      final holdings1 = fund1!.topHoldings!;
      final holdings2 = fund2!.topHoldings!;
      
      final commonHoldings = <String>[];
      double totalOverlap = 0;
      
      for (final h1 in holdings1) {
        final h2 = holdings2.firstWhere(
          (h) => h.isin == h1.isin || h.securityName == h1.securityName,
          orElse: () => PortfolioHolding(
            id: 0,
            schemeCode: '',
            asOfDate: DateTime.now(),
            securityName: '',
            percentage: 0,
          ),
        );
        
        if (h2.id != 0) {
          commonHoldings.add(h1.securityName);
          totalOverlap += h1.percentage < h2.percentage ? h1.percentage : h2.percentage;
        }
      }
      
      return PortfolioOverlap(
        overlapPercentage: totalOverlap,
        commonSecurities: commonHoldings.length,
        commonHoldings: commonHoldings,
        details: [],
      );
    } catch (e) {
      print('Error calculating overlap: $e');
      return null;
    }
  }
  
  TableRow _buildTableRow(String label, String Function(FundDetail?) getValue) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        ..._schemeCodes.map((code) {
          final detail = _fundDetails[code];
          return Padding(
            padding: const EdgeInsets.all(8),
            child: Text(getValue(detail), textAlign: TextAlign.center),
          );
        }).toList(),
      ],
    );
  }
  
  String _formatReturn(double? returnValue) {
    if (returnValue == null) return 'N/A';
    return '${returnValue >= 0 ? '+' : ''}${returnValue.toStringAsFixed(2)}%';
  }
}

